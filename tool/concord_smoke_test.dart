import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/views/connection/concord_profiles.dart';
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
  test('imports local share links and keeps release data untouched', () async {
    final home = await Directory.systemTemp.createTemp('profiles-');
    addTearDown(() => home.delete(recursive: true));
    final release = File(p.join(home.path, 'Myntra', 'share-links.yaml'));
    await release.create(recursive: true);
    await release.writeAsString('release data');
    final directory = concordDeveloperDirectory(
      operatingSystem: Platform.isWindows ? 'windows' : 'linux',
      environment: {'LOCALAPPDATA': home.path, 'XDG_DATA_HOME': home.path},
    );
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final profiles = ConcordProfiles(directory, core);
    expect(await profiles.restore(), isNull);
    final imported = File(p.join(home.path, 'selected.yaml'));
    await imported.writeAsString('proxies: []');
    final copy = await profiles.importFile(imported.path);
    expect(p.dirname(copy), directory.path);
    if (!Platform.isWindows) {
      expect((await directory.stat()).mode & 0x1ff, 0x1c0);
    }
    expect(await File(copy).readAsString(), 'proxies: []');
    final path = await profiles.addLinks('socks5://127.0.0.1:1080#Local');
    final saved = await File(path).readAsString();
    await expectLater(
      profiles.addLinks('socks5://127.0.0.1:65536#Invalid'),
      throwsFormatException,
    );
    expect(await File(path).readAsString(), saved);
    await expectLater(
      profiles.addLinks('socks5://broken'),
      throwsFormatException,
    );
    await profiles.addLinks('socks5://127.0.0.1:1081#Local');
    await profiles.addLinks(
      'http://127.0.0.1:8080#HTTP\nhttps://127.0.0.1:8443#HTTPS',
    );
    final entries =
        (jsonDecode(await File(path).readAsString()) as Map)['proxies'] as List;
    final https = entries.singleWhere((node) => node['name'] == 'HTTPS') as Map;
    expect(https['tls'], isTrue);
    expect(https['skip-cert-verify'], isFalse);
    expect(await ConcordProfiles(directory, core).restore(), path);
    final profile = await core.load(path);
    addTearDown(profile.close);
    expect(profile.nodes, ['Local', 'Local-01', 'HTTP', 'HTTPS']);
    expect(profile.selected, 'Local');
    expect(await release.readAsString(), 'release data');
    expect(await imported.readAsString(), 'proxies: []');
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
