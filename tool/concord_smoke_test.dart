import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  if (const String.fromEnvironment('CONCORD_CORE').isEmpty) {
    throw StateError('Run make concord-test');
  }
  test(
    'switches A → B, fails closed, recovers only on explicit selection',
    _selection,
  );
  test('local HTTP goes through Concord and fails closed after exit', () async {
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    expect(await const ConcordCheck(core).run(), isPositive);
  });
  test('desktop service validates with real Concord and no Go RPC', () async {
    const service = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final home = await Directory.systemTemp.createTemp('profile-');
    addTearDown(() => home.delete(recursive: true));
    final profile = File('${home.path}/test.yaml');
    const valid = 'rules:\n  - MATCH,DIRECT\n';
    await profile.writeAsString(valid);
    expect(await service.validate(profile.path), isNull);
    expect(await profile.readAsString(), valid);
    const broken = 'rules: [';
    await profile.writeAsString(broken);
    expect(await service.validate(profile.path), isNotEmpty);
    expect(await profile.readAsString(), broken);
  });
}

Future<void> _selection() async {
  final home = await Directory.systemTemp.createTemp('selector-');
  addTearDown(() => home.delete(recursive: true));
  final hits = <String>[];
  final target = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => target.close(force: true));
  target.listen((request) async {
    hits.add('direct');
    request.response.write('direct');
    await request.response.close();
  });

  Future<ServerSocket> endpoint(String name) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) async {
      hits.add(name);
      var connected = false;
      await for (final line in const LineSplitter().bind(
        utf8.decoder.bind(socket),
      )) {
        if (line.startsWith('CONNECT ')) {
          expect(line, startsWith('CONNECT 127.0.0.1:${target.port} '));
        }
        if (line.isNotEmpty) continue;
        if (!connected) {
          socket.write('HTTP/1.1 200 Connection Established\r\n\r\n');
          connected = true;
          await socket.flush();
        } else {
          socket.write(
            'HTTP/1.1 200 OK\r\nContent-Length: 1\r\nConnection: close\r\n\r\n$name',
          );
          await socket.flush();
          await socket.close();
          break;
        }
      }
    });
    return server;
  }

  final a = await endpoint('A');
  final b = await endpoint('B');
  final file = await File('${home.path}/nodes.yaml').writeAsString('''
proxies:
  - {name: A, type: http, server: 127.0.0.1, port: ${a.port}}
  - {name: B, type: http, server: 127.0.0.1, port: ${b.port}}
rules: ['MATCH,DIRECT']
''');
  const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
  final profile = await core.load(file.path);
  addTearDown(profile.close);
  Future<String> request() async {
    final client = HttpClient()
      ..findProxy = (_) => 'PROXY 127.0.0.1:${profile.port}';
    try {
      final req = await client.get('127.0.0.1', target.port, '/local');
      final response = await req.close().timeout(const Duration(seconds: 5));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}; hits=$hits');
      }
      return await utf8.decoder.bind(response).join();
    } finally {
      client.close(force: true);
    }
  }

  expect(profile.nodes, ['A', 'B']);
  expect(profile.selected, 'A');
  expect(await request(), 'A');
  await profile.select('B');
  expect(profile.selected, 'B');
  expect(await request(), 'B');
  await expectLater(profile.select('missing'), throwsStateError);
  expect(profile.selected, 'B');
  await b.close();
  try {
    await request();
    fail('Unavailable proxy returned a successful response');
  } on IOException {
    // Concord may close the connection before sending a response.
  }
  expect(profile.selected, 'B');
  expect(hits, ['A', 'B']);
  await profile.select('A');
  expect(await request(), 'A');
  await profile.close();
  await expectLater(request(), throwsA(isA<SocketException>()));
  expect(hits, ['A', 'B', 'A']);
}
