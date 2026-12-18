import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// A loopback HTTP address whose every connection is carried by a WebSocket
/// [connect] opens, such as the panel's app tunnel.
class PanelTunnelForward {
  PanelTunnelForward._(
    this._server,
    this._connect,
    this._idleTimeout,
    this._onClosed,
  ) {
    _server.listen(_handleSocket, onError: (Object _) {}, onDone: close);
    touch();
  }

  /// What the panel's close says when the app does not answer on its port.
  static const appUnreachableCloseCode = 1013;

  final ServerSocket _server;
  final Future<WebSocket> Function() _connect;
  final Duration _idleTimeout;
  final void Function() _onClosed;
  final _sockets = <Socket>{};
  Timer? _idleTimer;
  var _closed = false;

  bool get isClosed => _closed;

  Uri get uri => Uri.parse('http://127.0.0.1:${_server.port}/');

  static Future<PanelTunnelForward> start({
    required Future<WebSocket> Function() connect,
    required void Function() onClosed,
    Duration idleTimeout = const Duration(minutes: 15),
  }) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    return PanelTunnelForward._(server, connect, idleTimeout, onClosed);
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
    WebSocket? tunnel;
    StreamSubscription<List<int>>? fromClient;
    StreamSubscription<Object?>? fromTunnel;
    var answered = false;
    var finished = false;
    void finish({List<int>? last}) {
      if (finished) {
        return;
      }
      finished = true;
      unawaited(fromClient?.cancel());
      unawaited(fromTunnel?.cancel());
      unawaited(tunnel?.close());
      if (last == null) {
        client.destroy();
      } else {
        client.add(last);
        unawaited(
          client.flush().whenComplete(client.destroy).catchError((Object _) {}),
        );
      }
      if (_sockets.remove(client) && _sockets.isEmpty && !_closed) {
        touch();
      }
    }

    try {
      tunnel = await _connect();
      if (finished || _closed) {
        finish();
        return;
      }
      fromClient = client.listen(
        tunnel.add,
        onError: (Object _) => finish(),
        onDone: finish,
        cancelOnError: true,
      );
      fromTunnel = tunnel.listen(
        (frame) {
          if (frame is List<int>) {
            answered = true;
            client.add(frame);
          }
        },
        onError: (Object _) => finish(),
        onDone: () => finish(
          last: !answered && tunnel?.closeCode == appUnreachableCloseCode
              ? _badGateway(tunnel?.closeReason ?? '')
              : null,
        ),
        cancelOnError: true,
      );
    } catch (_) {
      finish();
    }
  }

  static List<int> _badGateway(String reason) {
    final body = utf8.encode('$reason\n');
    return [
      ...utf8.encode(
        'HTTP/1.1 502 Bad Gateway\r\n'
        'Content-Type: text/plain; charset=utf-8\r\n'
        'Content-Length: ${body.length}\r\n'
        'Connection: close\r\n\r\n',
      ),
      ...body,
    ];
  }

  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _idleTimer?.cancel();
    _idleTimer = null;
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
