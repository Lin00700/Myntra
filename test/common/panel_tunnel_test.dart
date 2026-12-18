import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_tunnel.dart';
import 'package:flutter_test/flutter_test.dart';

const _token = 'mtx_Q2hhbmdlTWVJbkNsZWFyVGV4dE5ldmVyX0V2ZXI';

/// A panel whose app tunnel for `nginx` answers every HTTP request with the
/// request line it got, or closes as an app that does not answer.
Future<({PanelApi api, List<String> tunnels})> _tunnelPanel({
  bool appAnswers = true,
}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final tunnels = <String>[];
  server.listen((request) async {
    if (request.uri.path != '/api/apps/nginx/tunnel' ||
        !WebSocketTransformer.isUpgradeRequest(request)) {
      request.response
        ..statusCode = 404
        ..headers.contentType = ContentType.json
        ..write(
          json.encode({
            'error': {'code': 'not_found', 'message': 'not found'},
          }),
        );
      await request.response.close();
      return;
    }
    tunnels.add(request.headers.value(HttpHeaders.authorizationHeader) ?? '');
    if (!appAnswers) {
      await _closeAsUnreachable(request, 'the app does not answer on port 80');
      return;
    }
    final socket = await WebSocketTransformer.upgrade(request);
    final received = <int>[];
    socket.listen((frame) {
      received.addAll(frame as List<int>);
      final text = utf8.decode(received, allowMalformed: true);
      if (text.contains('\r\n\r\n')) {
        final line = text.split('\r\n').first;
        socket.add(
          utf8.encode(
            'HTTP/1.1 200 OK\r\nContent-Length: ${line.length}\r\n'
            'Connection: close\r\n\r\n$line',
          ),
        );
        unawaited(socket.close());
      }
    });
  });
  final api = PanelApi(
    url: 'http://127.0.0.1:${server.port}',
    token: _token,
    findProxy: (_) => 'DIRECT',
  );
  addTearDown(api.close);
  return (api: api, tunnels: tunnels);
}

/// Takes the upgrade and closes with 1013 as Mintyx does, which dart:io will
/// not send itself.
Future<void> _closeAsUnreachable(HttpRequest request, String reason) async {
  final key = request.headers.value('sec-websocket-key')!;
  final accept = base64.encode(
    sha1
        .convert(utf8.encode('${key}258EAFA5-E914-47DA-95CA-C5AB0DC85B11'))
        .bytes,
  );
  request.response
    ..statusCode = HttpStatus.switchingProtocols
    ..headers.set(HttpHeaders.connectionHeader, 'Upgrade')
    ..headers.set(HttpHeaders.upgradeHeader, 'websocket')
    ..headers.set('Sec-WebSocket-Accept', accept);
  final socket = await request.response.detachSocket(writeHeaders: true);
  final payload = [
    PanelTunnelForward.appUnreachableCloseCode >> 8,
    PanelTunnelForward.appUnreachableCloseCode & 0xff,
    ...utf8.encode(reason),
  ];
  socket.add([0x88, payload.length, ...payload]);
  await socket.flush();
  await socket.close();
}

Future<(int, String)> _get(Uri uri) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(uri.resolve('/index.html'));
    final response = await request.close();
    return (response.statusCode, await utf8.decodeStream(response));
  } finally {
    client.close(force: true);
  }
}

void main() {
  // A widget test that ran earlier in the same isolate leaves the binding's
  // mock HttpClient behind, which answers every socket 400.
  setUp(() {
    final bindingOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = bindingOverrides);
  });

  test('serves an app through its tunnel, one tunnel a connection', () async {
    final panel = await _tunnelPanel();

    final uri = await panel.api.openApp('nginx');
    expect(uri.host, '127.0.0.1');
    expect(await _get(uri), (200, 'GET /index.html HTTP/1.1'));
    expect(await _get(uri), (200, 'GET /index.html HTTP/1.1'));
    expect(await panel.api.openApp('nginx'), uri);

    // The probe, then one tunnel for each connection.
    expect(panel.tunnels, List.filled(3, 'Bearer $_token'));
  });

  test('says in the page when the app does not answer', () async {
    final panel = await _tunnelPanel(appAnswers: false);

    final uri = await panel.api.openApp('nginx');
    expect(await _get(uri), (502, 'the app does not answer on port 80\n'));
  });

  test('says a refused tunnel before opening the browser', () async {
    final panel = await _tunnelPanel();

    await expectLater(
      panel.api.openApp('caddy'),
      throwsA(
        isA<PanelException>().having((error) => error.status, 'status', 404),
      ),
    );
  });

  test('closing the client closes its app addresses', () async {
    final panel = await _tunnelPanel();
    final uri = await panel.api.openApp('nginx');

    panel.api.close();
    await Future<void>.delayed(Duration.zero);

    await expectLater(_get(uri), throwsA(isA<SocketException>()));
  });
}
