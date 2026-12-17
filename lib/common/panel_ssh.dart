import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:dio/dio.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

typedef SshSocketOpener =
    Future<SSHSocket> Function(String host, int port, Duration timeout);

typedef SshChannelOpener =
    Future<SSHSocket> Function(String remoteHost, int remotePort);

@visibleForTesting
abstract interface class PanelSshClientHandle {
  Future<void> get authenticated;

  Future<void> get done;

  bool get isClosed;

  Future<SSHSocket> forwardLocal(String remoteHost, int remotePort);

  Future<void> close();

  Future<void> disconnect();
}

@visibleForTesting
typedef PanelSshClientConnector =
    Future<PanelSshClientHandle> Function({
      required String host,
      required int port,
      required String user,
      required PinnedHostKey pinned,
      required OpenSSHEd25519KeyPair keyPair,
      required Duration connectTimeout,
    });

class _DartSshClientHandle implements PanelSshClientHandle {
  _DartSshClientHandle(this._client);

  final SSHClient _client;

  @override
  Future<void> get authenticated => _client.authenticated;

  @override
  Future<void> get done => _client.done;

  @override
  bool get isClosed => _client.isClosed;

  @override
  Future<SSHSocket> forwardLocal(String remoteHost, int remotePort) =>
      _client.forwardLocal(remoteHost, remotePort);

  @override
  Future<void> close() => _client.close();

  @override
  Future<void> disconnect() => _client.disconnect();
}

OpenSSHEd25519KeyPair parsePanelSshPrivateKey(String pem) {
  final trimmed = pem.trim();
  if (!trimmed.startsWith('-----BEGIN OPENSSH PRIVATE KEY-----')) {
    throw const PanelSshException(PanelSshIssue.invalidKey);
  }
  try {
    if (SSHKeyPair.isEncryptedPem(trimmed)) {
      throw const PanelSshException(PanelSshIssue.invalidKey);
    }
    final keys = SSHKeyPair.fromPem(trimmed);
    if (keys.length != 1) {
      throw const PanelSshException(PanelSshIssue.invalidKey);
    }
    final key = keys.single;
    if (key is! OpenSSHEd25519KeyPair) {
      throw const PanelSshException(PanelSshIssue.invalidKey);
    }
    return key;
  } on PanelSshException {
    rethrow;
  } catch (_) {
    throw const PanelSshException(PanelSshIssue.invalidKey);
  }
}

List<SSHHostkeyType> sshHostkeyAlgorithmsFor(String keyType) =>
    switch (keyType) {
      'ssh-ed25519' => const [SSHHostkeyType.ed25519],
      'ecdsa-sha2-nistp256' => const [SSHHostkeyType.ecdsa256],
      'ecdsa-sha2-nistp384' => const [SSHHostkeyType.ecdsa384],
      'ecdsa-sha2-nistp521' => const [SSHHostkeyType.ecdsa521],
      'ssh-rsa' => const [SSHHostkeyType.rsaSha512, SSHHostkeyType.rsaSha256],
      _ => throw const PanelSshException(PanelSshIssue.invalidKey),
    };

typedef _ParsedProxy = ({String host, int port, String? userInfo});

_ParsedProxy? _resolveProxySpec(String spec) {
  final entries = spec
      .split(';')
      .map((raw) => raw.trim())
      .where((entry) => entry.isNotEmpty);
  if (entries.isEmpty) {
    return null;
  }
  final entry = entries.first;
  final upper = entry.toUpperCase();
  if (upper == 'DIRECT') {
    return null;
  }
  if (!upper.startsWith('PROXY ')) {
    throw const PanelSshException(PanelSshIssue.connection);
  }
  var rest = entry.substring(6).trim();
  String? userInfo;
  final at = rest.lastIndexOf('@');
  if (at != -1) {
    userInfo = rest.substring(0, at);
    rest = rest.substring(at + 1);
  }
  final address = PanelAddress.tryParse(rest);
  if (address == null) {
    throw const PanelSshException(PanelSshIssue.connection);
  }
  return (host: address.host, port: address.port, userInfo: userInfo);
}

Future<SSHSocket> connectSshSocket(
  String host,
  int port, {
  required PanelProxyResolver findProxy,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final proxySpec = findProxy(Uri(scheme: 'ssh', host: host, port: port));
  final proxy = _resolveProxySpec(proxySpec);
  if (proxy == null) {
    return SSHSocket.connect(host, port, timeout: timeout);
  }
  return _connectViaHttpProxy(
    proxyHost: proxy.host,
    proxyPort: proxy.port,
    userInfo: proxy.userInfo,
    targetHost: host,
    targetPort: port,
    timeout: timeout,
  );
}

Future<SSHSocket> _connectViaHttpProxy({
  required String proxyHost,
  required int proxyPort,
  required String? userInfo,
  required String targetHost,
  required int targetPort,
  required Duration timeout,
}) async {
  final wrapper = _BufferedTcpSshSocket(
    await Socket.connect(proxyHost, proxyPort, timeout: timeout),
  );
  try {
    final authority = targetHost.contains(':')
        ? '[$targetHost]:$targetPort'
        : '$targetHost:$targetPort';
    final request = StringBuffer()
      ..write('CONNECT $authority HTTP/1.1\r\n')
      ..write('Host: $authority\r\n');
    if (userInfo != null && userInfo.isNotEmpty) {
      final token = base64.encode(utf8.encode(userInfo));
      request.write('Proxy-Authorization: Basic $token\r\n');
    }
    request.write('\r\n');
    wrapper.sink.add(utf8.encode(request.toString()));
    await wrapper.flush().timeout(timeout);
    await wrapper.consumeConnectResponse(timeout);
    return wrapper;
  } catch (error) {
    wrapper.destroy();
    if (error is PanelSshException) {
      rethrow;
    }
    throw const PanelSshException(PanelSshIssue.connection);
  }
}

/// Keeps one socket subscription across the HTTP CONNECT handshake so bytes
/// coalesced after `\r\n\r\n` (such as the peer's SSH banner) are not lost.
class _BufferedTcpSshSocket implements SSHSocket {
  _BufferedTcpSshSocket(this._socket) {
    _subscription = _socket.listen(
      _onData,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: true,
    );
  }

  static const _maxHeaderBytes = 16 * 1024;

  final Socket _socket;
  final _controller = StreamController<Uint8List>();
  final _handshakeBuffer = BytesBuilder(copy: false);
  final _handshakeDone = Completer<void>();
  StreamSubscription<Uint8List>? _subscription;
  var _inHandshake = true;
  var _closed = false;

  Future<void> consumeConnectResponse(Duration timeout) =>
      _handshakeDone.future.timeout(timeout);

  void _onData(Uint8List chunk) {
    if (!_inHandshake) {
      if (!_controller.isClosed) {
        _controller.add(chunk);
      }
      return;
    }
    _handshakeBuffer.add(chunk);
    if (_handshakeBuffer.length > _maxHeaderBytes) {
      _failHandshake(const PanelSshException(PanelSshIssue.connection));
      return;
    }
    final data = _handshakeBuffer.toBytes();
    final end = _indexOfHeaderEnd(data);
    if (end == -1) {
      return;
    }
    final headerText = latin1.decode(data.sublist(0, end));
    final firstLine = headerText.split('\r\n').first;
    final parts = firstLine.split(' ');
    final status = parts.length >= 2 ? int.tryParse(parts[1]) : null;
    if (status == null || status < 200 || status >= 300) {
      _failHandshake(const PanelSshException(PanelSshIssue.connection));
      return;
    }
    _inHandshake = false;
    _handshakeBuffer.clear();
    if (end + 4 < data.length && !_controller.isClosed) {
      _controller.add(Uint8List.sublistView(data, end + 4));
    }
    if (!_handshakeDone.isCompleted) {
      _handshakeDone.complete();
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (_inHandshake) {
      _failHandshake(error, stackTrace);
      return;
    }
    if (!_controller.isClosed) {
      _controller.addError(error, stackTrace);
    }
    unawaited(_closeController());
  }

  void _onDone() {
    if (_inHandshake) {
      _failHandshake(const PanelSshException(PanelSshIssue.connection));
      return;
    }
    unawaited(_closeController());
  }

  void _failHandshake(Object error, [StackTrace? stackTrace]) {
    if (!_handshakeDone.isCompleted) {
      _handshakeDone.completeError(error, stackTrace);
    }
    destroy();
  }

  Future<void> _closeController() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  static int _indexOfHeaderEnd(Uint8List bytes) {
    for (var i = 0; i + 3 < bytes.length; i++) {
      if (bytes[i] == 13 &&
          bytes[i + 1] == 10 &&
          bytes[i + 2] == 13 &&
          bytes[i + 3] == 10) {
        return i;
      }
    }
    return -1;
  }

  @override
  Stream<Uint8List> get stream => _controller.stream;

  @override
  StreamSink<List<int>> get sink => _socket;

  @override
  Future<void> get done => _socket.done;

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _subscription?.cancel();
    _subscription = null;
    await _closeController();
    await _socket.close();
  }

  @override
  void destroy() {
    if (_closed) {
      return;
    }
    _closed = true;
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(_closeController());
    _socket.destroy();
  }

  @override
  Future<void> flush() => _socket.flush();
}

final _browserForwards = <_BrowserForward>{};

Future<void> closeAllPanelBrowserForwards() async {
  final forwards = List<_BrowserForward>.of(_browserForwards);
  _browserForwards.clear();
  await Future.wait([for (final forward in forwards) forward.close()]);
}

/// Manages one reused SSH connection to a Mintyx server with pinned host key,
/// idle timeout, single reconnect on stale transport, and optional temporary
/// 127.0.0.1 browser forward.
class PanelSshSession {
  PanelSshSession({
    required this.host,
    required this.port,
    required this.user,
    required String hostKey,
    required String privateKey,
    required PanelProxyResolver findProxy,
    this.connectTimeout = const Duration(seconds: 10),
    this.idleTimeout = const Duration(seconds: 60),
    this.browserIdleTimeout = const Duration(minutes: 15),
    SshSocketOpener? socketOpener,
    @visibleForTesting PanelSshClientConnector? clientConnector,
  }) : _pinned =
           PinnedHostKey.tryParse(hostKey) ??
           (throw const PanelSshException(PanelSshIssue.invalidKey)),
       _keyPair = parsePanelSshPrivateKey(privateKey),
       _socketOpener =
           socketOpener ??
           ((h, p, timeout) =>
               connectSshSocket(h, p, findProxy: findProxy, timeout: timeout)),
       _clientConnector = clientConnector;

  final String host;
  final int port;
  final String user;
  final Duration connectTimeout;
  final Duration idleTimeout;
  final Duration browserIdleTimeout;
  final PinnedHostKey _pinned;
  final OpenSSHEd25519KeyPair _keyPair;
  final SshSocketOpener _socketOpener;
  final PanelSshClientConnector? _clientConnector;

  PanelSshClientHandle? _client;
  Future<PanelSshClientHandle>? _connecting;
  Timer? _idleTimer;
  var _activeChannels = 0;
  var _closed = false;
  final _browserForwards = <String, _BrowserForward>{};

  bool get isConnected => _client != null && !_client!.isClosed;

  Future<T> withChannel<T>(
    String remoteHost,
    int remotePort,
    Future<T> Function(SSHSocket channel, bool reused) run,
  ) async {
    if (_closed) {
      throw const PanelSshException(PanelSshIssue.connection);
    }
    final hadClient = isConnected;
    try {
      return await _runOnce(remoteHost, remotePort, hadClient, run);
    } on _StaleSshException {
      if (!hadClient || _closed) {
        throw const PanelSshException(PanelSshIssue.connection);
      }
      _dropClient();
      return _runOnce(remoteHost, remotePort, false, run);
    }
  }

  Future<T> _runOnce<T>(
    String remoteHost,
    int remotePort,
    bool reused,
    Future<T> Function(SSHSocket channel, bool reused) run,
  ) async {
    _idleTimer?.cancel();
    _idleTimer = null;
    final client = await _ensureConnected();
    _activeChannels++;
    SSHSocket? channel;
    try {
      try {
        channel = await client
            .forwardLocal(remoteHost, remotePort)
            .timeout(connectTimeout);
      } catch (error) {
        final mapped = _classifyError(error);
        if (reused && mapped.issue == PanelSshIssue.connection) {
          throw const _StaleSshException();
        }
        throw mapped;
      }
      return await run(channel, reused);
    } finally {
      if (channel != null) {
        unawaited(channel.close().catchError((Object _) {}));
      }
      _activeChannels--;
      if (_activeChannels == 0 && !_closed && _browserForwards.isEmpty) {
        _scheduleIdleClose();
      }
    }
  }

  Future<PanelSshClientHandle> _ensureConnected() async {
    if (_closed) {
      throw const PanelSshException(PanelSshIssue.connection);
    }
    final existing = _client;
    if (existing != null && !existing.isClosed) {
      return existing;
    }
    final pending = _connecting;
    if (pending != null) {
      return pending;
    }
    final future = _connect();
    _connecting = future;
    try {
      return await future;
    } finally {
      if (identical(_connecting, future)) {
        _connecting = null;
      }
    }
  }

  Future<PanelSshClientHandle> _connect() async {
    var hostKeyRejected = false;
    final PanelSshClientHandle client;
    if (_clientConnector case final connector?) {
      try {
        client = await connector(
          host: host,
          port: port,
          user: user,
          pinned: _pinned,
          keyPair: _keyPair,
          connectTimeout: connectTimeout,
        );
      } catch (error) {
        throw _classifyError(error);
      }
    } else {
      final SSHSocket socket;
      try {
        socket = await _socketOpener(host, port, connectTimeout);
      } catch (error) {
        throw _classifyError(error);
      }
      client = _DartSshClientHandle(
        SSHClient(
          socket,
          username: user,
          identities: [_keyPair],
          algorithms: SSHAlgorithms(
            hostkey: sshHostkeyAlgorithmsFor(_pinned.type),
          ),
          onVerifyHostKey: (type, fingerprint) {
            final ok = _pinned.verifyFingerprint(type, fingerprint);
            if (!ok) {
              hostKeyRejected = true;
            }
            return ok;
          },
          keepAliveInterval: const Duration(seconds: 20),
          handshakeTimeout: connectTimeout,
          authTimeout: connectTimeout,
        ),
      );
    }
    unawaited(
      client.done.then(
        (_) => _dropIfCurrent(client),
        onError: (Object _) => _dropIfCurrent(client),
      ),
    );
    try {
      await client.authenticated;
    } catch (error) {
      unawaited(client.close().catchError((Object _) {}));
      throw _classifyError(error, hostKeyRejected: hostKeyRejected);
    }
    if (_closed) {
      unawaited(client.disconnect().catchError((Object _) {}));
      throw const PanelSshException(PanelSshIssue.connection);
    }
    _client = client;
    return client;
  }

  void _dropIfCurrent(PanelSshClientHandle client) {
    if (identical(_client, client)) {
      _client = null;
      _idleTimer?.cancel();
      _idleTimer = null;
    }
  }

  void _dropClient() {
    final client = _client;
    _client = null;
    _idleTimer?.cancel();
    _idleTimer = null;
    if (client != null) {
      unawaited(client.close().catchError((Object _) {}));
    }
  }

  void _scheduleIdleClose() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      if (_activeChannels == 0 && _browserForwards.isEmpty) {
        final client = _client;
        _client = null;
        if (client != null) {
          unawaited(client.disconnect().catchError((Object _) {}));
        }
      }
    });
  }

  Future<Uri> openBrowserForward(PanelAddress address) async {
    await _ensureConnected();
    final key = '${address.host}:${address.port}';
    final existing = _browserForwards[key];
    if (existing != null && !existing.isClosed) {
      existing.touch();
      return existing.uri;
    }
    late final _BrowserForward forward;
    forward = await _BrowserForward.start(
      openChannel: () => _openRawChannel(address.host, address.port),
      idleTimeout: browserIdleTimeout,
      onClosed: () {
        if (identical(_browserForwards[key], forward)) {
          _browserForwards.remove(key);
          if (_activeChannels == 0 && !_closed) {
            _scheduleIdleClose();
          }
        }
      },
    );
    if (_closed) {
      await forward.close();
      throw const PanelSshException(PanelSshIssue.connection);
    }
    _idleTimer?.cancel();
    _idleTimer = null;
    _browserForwards[key] = forward;
    return forward.uri;
  }

  Future<SSHSocket> _openRawChannel(String remoteHost, int remotePort) async {
    final hadClient = isConnected;
    try {
      final client = await _ensureConnected();
      return await client
          .forwardLocal(remoteHost, remotePort)
          .timeout(connectTimeout);
    } catch (error) {
      final mapped = _classifyError(error);
      if (!hadClient || mapped.issue != PanelSshIssue.connection || _closed) {
        throw mapped;
      }
      _dropClient();
      final client = await _ensureConnected();
      return client
          .forwardLocal(remoteHost, remotePort)
          .timeout(connectTimeout);
    }
  }

  void close() {
    if (_closed) {
      return;
    }
    _closed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
    final forwards = _browserForwards.values.toList();
    _browserForwards.clear();
    for (final forward in forwards) {
      unawaited(forward.close());
    }
    final client = _client;
    _client = null;
    if (client != null) {
      unawaited(client.disconnect().catchError((Object _) {}));
    }
  }
}

PanelSshException _classifyError(Object error, {bool hostKeyRejected = false}) {
  if (error is PanelSshException) {
    return error;
  }
  if (hostKeyRejected || error is SSHHostkeyError) {
    return const PanelSshException(PanelSshIssue.hostKeyMismatch);
  }
  if (error is SSHAuthFailError) {
    return const PanelSshException(PanelSshIssue.authFailed);
  }
  if (error is SSHAuthAbortError) {
    if (error.reason is SSHHostkeyError) {
      return const PanelSshException(PanelSshIssue.hostKeyMismatch);
    }
    return const PanelSshException(PanelSshIssue.connection);
  }
  if (error is SSHChannelOpenError) {
    return const PanelSshException(PanelSshIssue.channelFailed);
  }
  if (error is SSHInternalError &&
      error.error.toString().contains('No matching host key algorithm')) {
    return const PanelSshException(PanelSshIssue.hostKeyMismatch);
  }
  return const PanelSshException(PanelSshIssue.connection);
}

class _StaleSshException implements Exception {
  const _StaleSshException();
}

class _BrowserForward {
  _BrowserForward._(
    this._server,
    this._openChannel,
    this._idleTimeout,
    this._onClosed,
  ) {
    _browserForwards.add(this);
    _server.listen(_handleSocket, onError: (Object _) {}, onDone: close);
    touch();
  }

  final ServerSocket _server;
  final Future<SSHSocket> Function() _openChannel;
  final Duration _idleTimeout;
  final void Function() _onClosed;
  final _sockets = <Socket>{};
  Timer? _idleTimer;
  var _closed = false;

  bool get isClosed => _closed;

  Uri get uri => Uri.parse('http://127.0.0.1:${_server.port}/');

  static Future<_BrowserForward> start({
    required Future<SSHSocket> Function() openChannel,
    required Duration idleTimeout,
    required void Function() onClosed,
  }) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    return _BrowserForward._(server, openChannel, idleTimeout, onClosed);
  }

  void touch() {
    _idleTimer?.cancel();
    if (_closed || _sockets.isNotEmpty) {
      return;
    }
    _idleTimer = Timer(_idleTimeout, () => unawaited(close()));
  }

  Future<void> _handleSocket(Socket client) async {
    if (_closed) {
      client.destroy();
      return;
    }
    _sockets.add(client);
    _idleTimer?.cancel();
    SSHSocket? channel;
    StreamSubscription<Uint8List>? fromClient;
    StreamSubscription<Uint8List>? fromChannel;
    void finish() {
      unawaited(fromClient?.cancel());
      unawaited(fromChannel?.cancel());
      client.destroy();
      channel?.destroy();
      if (_sockets.remove(client) && _sockets.isEmpty && !_closed) {
        touch();
      }
    }

    try {
      channel = await _openChannel();
      fromClient = client.listen(
        (data) => channel!.sink.add(data),
        onError: (Object _) => finish(),
        onDone: () =>
            unawaited(channel!.sink.close().catchError((Object _) {})),
        cancelOnError: true,
      );
      fromChannel = channel.stream.listen(
        client.add,
        onError: (Object _) => finish(),
        onDone: finish,
        cancelOnError: true,
      );
    } catch (_) {
      finish();
    }
  }

  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
    _browserForwards.remove(this);
    for (final socket in List<Socket>.of(_sockets)) {
      socket.destroy();
    }
    _sockets.clear();
    try {
      await _server.close();
    } catch (_) {}
    _onClosed();
  }
}

/// Speaks HTTP/1.1 directly over SSH `direct-tcpip` channels without binding a
/// local port.
class SshHttpClientAdapter implements HttpClientAdapter {
  SshHttpClientAdapter({
    required this.panelAddress,
    this.serverHost,
    PanelSshSession? session,
    SshChannelOpener? channelOpener,
  }) : assert(session != null || channelOpener != null),
       _session = session,
       _channelOpener = channelOpener;

  static const _maxHeaderBytes = 64 * 1024;
  static const _hopByHop = {
    'host',
    'connection',
    'content-length',
    'transfer-encoding',
    'accept-encoding',
  };

  final PanelAddress panelAddress;

  /// Sent as the Host: a panel with no public host set builds share links
  /// from it, and those must name the server rather than its loopback.
  final String? serverHost;
  final PanelSshSession? _session;
  final SshChannelOpener? _channelOpener;

  String get _hostHeader => switch (serverHost) {
    final host? =>
      '${host.contains(':') ? '[$host]' : host}:${panelAddress.port}',
    null => panelAddress.hostHeader,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bodyBytes = await _collectRequestBody(requestStream);
    final payload = encodeHttp11Request(
      options,
      hostHeader: _hostHeader,
      body: bodyBytes,
    );
    final receiveTimeout =
        options.receiveTimeout ?? const Duration(seconds: 20);
    if (_session case final session?) {
      return session.withChannel(
        panelAddress.host,
        panelAddress.port,
        (channel, reused) => _exchange(
          channel,
          options.method,
          payload,
          receiveTimeout: receiveTimeout,
          cancelFuture: cancelFuture,
          reused: reused,
        ),
      );
    }
    final channel = await _channelOpener!(panelAddress.host, panelAddress.port);
    try {
      return await _exchange(
        channel,
        options.method,
        payload,
        receiveTimeout: receiveTimeout,
        cancelFuture: cancelFuture,
        reused: false,
      );
    } finally {
      unawaited(channel.close().catchError((Object _) {}));
    }
  }

  Future<ResponseBody> _exchange(
    SSHSocket channel,
    String method,
    Uint8List payload, {
    required Duration receiveTimeout,
    required Future<void>? cancelFuture,
    required bool reused,
  }) async {
    var cancelled = false;
    unawaited(
      cancelFuture?.then((_) {
        cancelled = true;
        channel.destroy();
      }),
    );
    try {
      channel.sink.add(payload);
    } catch (_) {
      if (reused && !cancelled) {
        throw const _StaleSshException();
      }
      throw const PanelSshException(PanelSshIssue.connection);
    }
    final reader = _ByteStreamReader(channel.stream);
    try {
      return await _readHttp11Response(
        reader,
        method: method,
        maxHeaderBytes: _maxHeaderBytes,
      ).timeout(receiveTimeout);
    } on _PrematureCloseException {
      if (reused && !cancelled && _isIdempotent(method)) {
        throw const _StaleSshException();
      }
      throw const HttpException('Connection closed before HTTP response');
    } finally {
      await reader.cancel();
    }
  }

  static bool _isIdempotent(String method) => switch (method.toUpperCase()) {
    'GET' || 'HEAD' || 'OPTIONS' => true,
    _ => false,
  };

  static Future<Uint8List> _collectRequestBody(
    Stream<Uint8List>? stream,
  ) async {
    if (stream == null) {
      return Uint8List(0);
    }
    final builder = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      builder.add(chunk);
    }
    return builder.takeBytes();
  }

  @override
  void close({bool force = false}) {
    _session?.close();
  }
}

Uint8List encodeHttp11Request(
  RequestOptions options, {
  required String hostHeader,
  required Uint8List body,
}) {
  final uri = options.uri;
  final path = uri.path.isEmpty ? '/' : uri.path;
  final target = uri.hasQuery ? '$path?${uri.query}' : path;
  final buffer = StringBuffer()
    ..write('${options.method} $target HTTP/1.1\r\n')
    ..write('Host: $hostHeader\r\n')
    ..write('Connection: close\r\n')
    ..write('Accept-Encoding: identity\r\n');
  final hasBody =
      body.isNotEmpty ||
      switch (options.method.toUpperCase()) {
        'POST' || 'PUT' || 'PATCH' => true,
        _ => false,
      };
  if (hasBody) {
    buffer.write('Content-Length: ${body.length}\r\n');
  }
  options.headers.forEach((rawName, rawValue) {
    if (rawValue == null) {
      return;
    }
    final name = rawName.trim();
    if (name.isEmpty ||
        SshHttpClientAdapter._hopByHop.contains(name.toLowerCase())) {
      return;
    }
    _rejectHeaderLineBreak(name);
    final values = rawValue is Iterable ? rawValue : [rawValue];
    for (final item in values) {
      if (item == null) {
        continue;
      }
      final value = '$item';
      _rejectHeaderLineBreak(value);
      buffer.write('$name: $value\r\n');
    }
  });
  buffer.write('\r\n');
  final headerBytes = utf8.encode(buffer.toString());
  if (body.isEmpty) {
    return Uint8List.fromList(headerBytes);
  }
  final result = Uint8List(headerBytes.length + body.length)
    ..setRange(0, headerBytes.length, headerBytes)
    ..setRange(headerBytes.length, headerBytes.length + body.length, body);
  return result;
}

void _rejectHeaderLineBreak(String value) {
  if (value.contains('\r') || value.contains('\n')) {
    throw const FormatException('HTTP header contains line break');
  }
}

Future<ResponseBody> _readHttp11Response(
  _ByteStreamReader reader, {
  required String method,
  required int maxHeaderBytes,
}) async {
  late int statusCode;
  late String reasonPhrase;
  late Map<String, List<String>> headers;
  while (true) {
    final statusLine = await reader.readLine(maxHeaderBytes);
    if (statusLine == null) {
      throw const _PrematureCloseException();
    }
    final parsedStatus = _parseStatusLine(latin1.decode(statusLine));
    statusCode = parsedStatus.code;
    reasonPhrase = parsedStatus.reason;
    headers = await _readHeaders(reader, maxHeaderBytes);
    if (statusCode < 100 || statusCode >= 200 || statusCode == 101) {
      break;
    }
  }
  final Uint8List body;
  if (_isBodyless(statusCode, method)) {
    body = Uint8List(0);
  } else if (_isChunked(headers)) {
    body = await _readChunkedBody(reader, maxHeaderBytes);
  } else if (_contentLength(headers) case final length?) {
    body = length == 0 ? Uint8List(0) : await reader.readExact(length);
  } else {
    body = await reader.readToEnd();
  }
  return ResponseBody.fromBytes(
    body,
    statusCode,
    headers: headers,
    statusMessage: reasonPhrase,
  );
}

({int code, String reason}) _parseStatusLine(String line) {
  if (!line.startsWith('HTTP/1.1 ') && !line.startsWith('HTTP/1.0 ')) {
    throw HttpException('Malformed HTTP status line: $line');
  }
  final rest = line.substring(9);
  final space = rest.indexOf(' ');
  final codeStr = space == -1 ? rest : rest.substring(0, space);
  final code = int.tryParse(codeStr);
  if (code == null || codeStr.length != 3) {
    throw HttpException('Invalid HTTP status code: $codeStr');
  }
  final reason = space == -1 ? '' : rest.substring(space + 1);
  return (code: code, reason: reason);
}

Future<Map<String, List<String>>> _readHeaders(
  _ByteStreamReader reader,
  int maxBytes,
) async {
  final headers = <String, List<String>>{};
  var total = 0;
  while (true) {
    final lineBytes = await reader.readLine(maxBytes - total);
    if (lineBytes == null) {
      throw const HttpException('Connection closed while reading HTTP headers');
    }
    total += lineBytes.length + 2;
    if (lineBytes.isEmpty) {
      return headers;
    }
    final line = latin1.decode(lineBytes);
    final colon = line.indexOf(':');
    if (colon <= 0) {
      throw HttpException('Malformed HTTP header: $line');
    }
    final name = line.substring(0, colon).trim().toLowerCase();
    final value = line.substring(colon + 1).trim();
    (headers[name] ??= []).add(value);
  }
}

bool _isBodyless(int statusCode, String method) =>
    method.toUpperCase() == 'HEAD' ||
    statusCode == 204 ||
    statusCode == 304 ||
    (statusCode >= 100 && statusCode < 200);

bool _isChunked(Map<String, List<String>> headers) {
  final values = headers['transfer-encoding'];
  if (values == null) {
    return false;
  }
  return values.join(',').toLowerCase().contains('chunked');
}

int? _contentLength(Map<String, List<String>> headers) {
  final values = headers['content-length'];
  if (values == null || values.isEmpty) {
    return null;
  }
  final parsed = int.tryParse(values.last.trim());
  if (parsed == null || parsed < 0) {
    throw const HttpException('Invalid Content-Length header');
  }
  return parsed;
}

Future<Uint8List> _readChunkedBody(
  _ByteStreamReader reader,
  int maxHeaderBytes,
) async {
  final builder = BytesBuilder(copy: false);
  while (true) {
    final sizeLineBytes = await reader.readLine(4096);
    if (sizeLineBytes == null) {
      throw const HttpException('Unexpected EOF in chunked body');
    }
    final sizeText = latin1.decode(sizeLineBytes).trim();
    final semi = sizeText.indexOf(';');
    final hex = (semi == -1 ? sizeText : sizeText.substring(0, semi)).trim();
    final size = int.tryParse(hex, radix: 16);
    if (size == null || size < 0) {
      throw HttpException('Invalid chunk size: $hex');
    }
    if (size == 0) {
      await _readHeaders(reader, maxHeaderBytes);
      return builder.takeBytes();
    }
    builder.add(await reader.readExact(size));
    final trailing = await reader.readLine(16);
    if (trailing == null || trailing.isNotEmpty) {
      throw const HttpException('Missing CRLF after chunk data');
    }
  }
}

class _PrematureCloseException implements Exception {
  const _PrematureCloseException();
}

class _ByteStreamReader {
  _ByteStreamReader(Stream<Uint8List> stream)
    : _iterator = StreamIterator<Uint8List>(stream);

  final StreamIterator<Uint8List> _iterator;
  Uint8List _buffer = Uint8List(0);
  var _offset = 0;

  int get _available => _buffer.length - _offset;

  Future<bool> _fill() async {
    while (_available == 0) {
      if (!await _iterator.moveNext()) {
        return false;
      }
      _buffer = _iterator.current;
      _offset = 0;
    }
    return true;
  }

  Future<Uint8List?> readLine(int maxLength) async {
    final line = BytesBuilder(copy: false);
    var sawAny = false;
    while (true) {
      if (!await _fill()) {
        if (!sawAny) {
          return null;
        }
        throw const HttpException('Unexpected EOF before newline');
      }
      sawAny = true;
      final nl = _buffer.indexOf(10, _offset);
      if (nl != -1) {
        final chunk = Uint8List.sublistView(_buffer, _offset, nl);
        _offset = nl + 1;
        line.add(chunk);
        final bytes = line.takeBytes();
        if (bytes.length > maxLength) {
          throw const HttpException('HTTP line exceeds limit');
        }
        if (bytes.isNotEmpty && bytes.last == 13) {
          return Uint8List.sublistView(bytes, 0, bytes.length - 1);
        }
        return bytes;
      }
      final rest = Uint8List.sublistView(_buffer, _offset);
      _offset = _buffer.length;
      if (line.length + rest.length > maxLength) {
        throw const HttpException('HTTP line exceeds limit');
      }
      line.add(rest);
    }
  }

  Future<Uint8List> readExact(int count) async {
    final result = Uint8List(count);
    var written = 0;
    while (written < count) {
      if (!await _fill()) {
        throw const HttpException('Unexpected EOF before Content-Length');
      }
      final take = _available < (count - written)
          ? _available
          : (count - written);
      result.setRange(written, written + take, _buffer, _offset);
      _offset += take;
      written += take;
    }
    return result;
  }

  Future<Uint8List> readToEnd() async {
    final builder = BytesBuilder(copy: false);
    if (_available > 0) {
      builder.add(Uint8List.sublistView(_buffer, _offset));
      _offset = _buffer.length;
    }
    while (await _iterator.moveNext()) {
      builder.add(_iterator.current);
    }
    return builder.takeBytes();
  }

  Future<void> cancel() => _iterator.cancel();
}
