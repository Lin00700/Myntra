import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/views/connection/concord_connection.dart';
import 'package:fl_clash/views/connection/concord_session_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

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
  test('preserves colons in Concord and v2rayN SOCKS passwords', () async {
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final links = await core.decodeShareLinks([
      'socks5://fixture:example%3Aonly@127.0.0.1:1080#Local',
      'socks5://Zml4dHVyZTpleGFtcGxl@127.0.0.1:1080#Legacy',
      'socks://${base64.encode(utf8.encode('fixture:example:only')).replaceAll('=', '')}@127.0.0.1:1080#v2rayN',
    ]);
    expect(links[0].single['password'], 'example:only');
    expect(links[1].single['password'], 'example');
    expect(links[2].single['password'], 'example:only');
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
  test('imports profiles for one session without writing app data', () async {
    final home = await Directory.systemTemp.createTemp('profiles-');
    addTearDown(() => home.delete(recursive: true));
    final release = File(p.join(home.path, 'Myntra', 'share-links.yaml'));
    await release.create(recursive: true);
    await release.writeAsString('release data');
    final developer = Directory(
      p.join(home.path, 'io.github.link2theworld.myntra.concord.developer'),
    );
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final links = ConcordSessionLinks(core);
    final imported = File(p.join(home.path, 'selected.yaml'));
    const yaml = '''
proxies:
  - {name: File, type: socks5, server: 127.0.0.1, port: 1080}
''';
    await imported.writeAsString(yaml);
    final snapshot = await ConcordFile.read(imported.path);
    final moved = await imported.rename(p.join(home.path, 'moved.yaml'));
    final replacement = yaml.replaceFirst('name: File', 'name: Replacement');
    await imported.writeAsString(replacement);
    final fileProfile = await core.loadContent(snapshot.content);
    expect(fileProfile.nodes, ['File']);
    await fileProfile.close();
    expect(await links.addLinks('socks5://127.0.0.1:1080#Local'), 'Local');
    await expectLater(
      links.addLinks('socks5://127.0.0.1:65536#Invalid'),
      throwsFormatException,
    );
    await expectLater(links.addLinks('socks5://broken'), throwsFormatException);
    await links.addLinks('socks5://127.0.0.1:1081#Local');
    await links.addLinks(
      'http://127.0.0.1:8080#HTTP\nhttps://127.0.0.1:8443#HTTPS',
    );
    final https = (await core.decodeShareLinks([
      'https://127.0.0.1:8443#HTTPS',
    ])).single.single;
    expect(https['tls'], isTrue);
    expect(https['skip-cert-verify'], isFalse);
    final profile = await links.connect();
    addTearDown(profile.close);
    expect(profile.nodes, ['Local', 'Local-01', 'HTTP', 'HTTPS']);
    expect(profile.selected, 'Local');
    await expectLater(
      ConcordSessionLinks(core).connect(),
      throwsFormatException,
    );
    expect(await developer.exists(), isFalse);
    expect(await release.readAsString(), 'release data');
    expect(await moved.readAsString(), yaml);
    expect(await imported.readAsString(), replacement);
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
