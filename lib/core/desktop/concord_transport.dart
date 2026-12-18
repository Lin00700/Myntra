import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';

import 'helper_client.dart';
import 'ipc_auth.dart';
import 'launcher.dart';
import 'model.dart';
import 'process_probe.dart';
import 'transport.dart';

const concordTimeout = Duration(seconds: 10);
const concordMaxRequest = 64 << 20;
const concordMaxReply = 16 << 20;

final class ConcordTransport implements DesktopCoreTransport {
  final _events = StreamController<DesktopTransportEvent>.broadcast(sync: true);
  final _frames = StreamController<Uint8List>.broadcast(sync: true);
  ServerSocket? _server;
  Socket? _peer;
  String? _token;
  int _generation = 0;
  bool _closed = false;

  @override
  TransportConnected? connection;

  @override
  String get address => '${_server!.port}';

  @override
  DesktopTransportState get state => _closed
      ? DesktopTransportState.closed
      : connection != null
      ? DesktopTransportState.connected
      : _server != null
      ? DesktopTransportState.ready
      : DesktopTransportState.idle;

  @override
  Stream<DesktopTransportEvent> get events => _events.stream;

  @override
  Stream<Uint8List> get frames => _frames.stream;

  @override
  Future<void> open() async {
    if (_closed) throw StateError('Concord transport is closed');
    if (_server != null) return;
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    if (_closed || _server != null) {
      await server.close();
      return;
    }
    _server = server;
    server.listen(
      (socket) => unawaited(_accept(socket)),
      onError: (Object error, StackTrace stack) {
        if (_server == server) _events.add(TransportFailed(error, stack));
      },
    );
    _events.add(const TransportReady());
  }

  void arm(String token) {
    _peer?.destroy();
    _token = token;
  }

  Future<void> _accept(Socket socket) async {
    final token = _token;
    if (token == null || _peer != null || _closed) {
      socket.destroy();
      return;
    }
    _peer = socket;
    final reader = ChunkedStreamReader<int>(socket);
    TransportConnected? connected;
    Object? failure;
    try {
      final auth = IpcHandshake(token);
      final nonce = await _readFrame(reader, 16).timeout(concordTimeout);
      socket.add(_frame(auth.receive(nonce!)!));
      await socket.flush().timeout(concordTimeout);
      final proof = await _readFrame(reader, 32).timeout(concordTimeout);
      auth.receive(proof!);
      if (_peer != socket || _token != token) return;
      _token = null;
      connected = TransportConnected(pid: null, generation: ++_generation);
      connection = connected;
      _events.add(connected);
      while (_peer == socket) {
        final frame = await _readFrame(reader, concordMaxReply);
        if (frame == null || _peer != socket) break;
        _frames.add(frame);
      }
    } catch (error) {
      failure = error;
    } finally {
      socket.destroy();
      await reader.cancel();
      if (_peer == socket) {
        _peer = null;
        connection = null;
        if (connected != null) {
          _events.add(
            TransportDisconnected(connected.generation, error: failure),
          );
        }
      }
    }
  }

  void dropPeer() {
    _token = null;
    final connected = connection;
    connection = null;
    _peer?.destroy();
    _peer = null;
    if (connected != null) {
      _events.add(TransportDisconnected(connected.generation));
    }
  }

  @override
  Future<void> reset() async {
    dropPeer();
    final server = _server;
    _server = null;
    await server?.close();
  }

  @override
  Future<TransportConnected> waitUntilConnected(Duration timeout) async {
    final connected = connection;
    if (connected != null) return connected;
    final waiter = Completer<TransportConnected>();
    final subscription = events.listen((event) {
      if (waiter.isCompleted) return;
      if (event is TransportConnected) waiter.complete(event);
      if (event is TransportFailed) {
        waiter.completeError(event.error, event.stackTrace);
      }
    });
    try {
      return await waiter.future.timeout(timeout);
    } finally {
      await subscription.cancel();
    }
  }

  @override
  void send(List<int> frame) {
    if (connection == null) throw StateError('Concord is not connected');
    _peer!.add(_frame(frame));
  }

  @override
  Future<void> close() async {
    _closed = true;
    await reset();
    await _frames.close();
    await _events.close();
  }
}

final class ConcordLauncher
    implements CoreProcessLauncher, DesktopCoreLauncherResolver {
  final String executable;
  final ConcordTransport transport;
  final HelperClient? helper;

  const ConcordLauncher(this.executable, this.transport, {this.helper});

  @override
  Future<CoreProcessLauncher> resolve() async {
    final helper = this.helper;
    if (helper == null || await helper.readiness() != HelperReadiness.ready) {
      return this;
    }
    return FallbackCoreLauncher(
      primary: ConcordHelperLauncher(HelperLauncher(helper), transport),
      fallback: this,
    );
  }

  @override
  Future<CoreProcessLease> start({
    required String sessionId,
    required String address,
  }) async {
    transport.arm(sessionId);
    final process = await Process.start(executable, [address]);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    process.stdin.writeln(sessionId);
    process.stdin.close().ignore();
    return ConcordProcessLease._(
      transport,
      process,
      DirectCoreLease(sessionId: sessionId, process: process),
    );
  }
}

final class ConcordProcessLease implements CoreProcessLease {
  final ConcordTransport _transport;
  final Process _process;
  final CoreProcessLease _lease;

  const ConcordProcessLease._(this._transport, this._process, this._lease);

  Future<int> get exitCode => _process.exitCode;

  @override
  String get sessionId => _lease.sessionId;

  @override
  int get pid => _lease.pid;

  @override
  CoreProcessOwner get owner => _lease.owner;

  @override
  Future<CoreProcessStopResult> stop(Duration timeout) async {
    _transport.dropPeer();
    try {
      await _process.exitCode.timeout(const Duration(seconds: 1));
      return const CoreProcessStopResult(stopped: true, exitConfirmed: true);
    } on TimeoutException {
      return _lease.stop(timeout);
    }
  }
}

/// The Helper's copy of the Core runs as root, which its TUN takes.
final class ConcordHelperLauncher implements CoreProcessLauncher {
  final CoreProcessLauncher _helper;
  final ConcordTransport _transport;

  const ConcordHelperLauncher(this._helper, this._transport);

  @override
  Future<CoreProcessLease> start({
    required String sessionId,
    required String address,
  }) async {
    _transport.arm(sessionId);
    return ConcordHelperLease(
      await _helper.start(sessionId: sessionId, address: address),
      _transport.dropPeer,
    );
  }
}

/// The Core takes its routes and DNS back once its app hangs up; the Helper
/// would only kill it.
final class ConcordHelperLease implements CoreProcessLease {
  final CoreProcessLease _lease;
  final void Function() _hangUp;
  final ProcessLivenessProbe _isAlive;

  const ConcordHelperLease(
    this._lease,
    this._hangUp, {
    ProcessLivenessProbe isAlive = isProcessAlive,
  }) : _isAlive = isAlive;

  @override
  String get sessionId => _lease.sessionId;

  @override
  int get pid => _lease.pid;

  @override
  CoreProcessOwner get owner => _lease.owner;

  @override
  Future<CoreProcessStopResult> stop(Duration timeout) async {
    _hangUp();
    final waited = Stopwatch()..start();
    while (waited.elapsed < const Duration(seconds: 1) && await _isAlive(pid)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    return _lease.stop(timeout);
  }
}

Uint8List _frame(List<int> body) {
  final frame = Uint8List(4 + body.length);
  ByteData.sublistView(frame).setUint32(0, body.length, Endian.little);
  frame.setRange(4, frame.length, body);
  return frame;
}

Future<Uint8List?> _readFrame(ChunkedStreamReader<int> input, int limit) async {
  final header = await input.readBytes(4);
  if (header.isEmpty) return null;
  if (header.length != 4) {
    throw const FormatException('Truncated Concord frame header');
  }
  final length = ByteData.sublistView(header).getUint32(0, Endian.little);
  if (length == 0 || length > limit) {
    throw const FormatException('Invalid Concord frame length');
  }
  final body = await input.readBytes(length);
  if (body.length != length) {
    throw const FormatException('Truncated Concord frame');
  }
  return body;
}
