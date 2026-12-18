import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/concord_home.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_links.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory home;
  late File profile;

  setUp(() async {
    home = await Directory.systemTemp.createTemp('profile-');
    profile = await File(
      '${home.path}/test.yaml',
    ).writeAsString('mode: rule\n');
  });

  tearDown(() => home.delete(recursive: true));

  group('normalizing Concord share links', () {
    const socks = {'type': 'socks5', 'username': 'fixture', 'password': ''};

    test('restores a colon in supported SOCKS userinfo formats', () {
      final encoded = base64.encode(utf8.encode('fixture:local:only'));
      final links = [
        'socks5://fixture:local%3Aonly@127.0.0.1:1080',
        'socks://${encoded.replaceAll('=', '')}@127.0.0.1:1080',
      ];
      final nodes = normalizeConcordLinks(links, [
        [socks],
        [socks],
      ]);
      expect(nodes.map((line) => line.single['password']), [
        'local:only',
        'local:only',
      ]);
      expect(socks['password'], isEmpty);
    });

    test('preserves the decoder result when it cannot recover a colon', () {
      final links = [
        'http://127.0.0.1:1080',
        'socks5://127.0.0.1:1080',
        'socks5://other:local%3Aonly@127.0.0.1:1080',
        'socks5://fixture:local@127.0.0.1:1080',
        'socks5://ZmFrZQ==@127.0.0.1:1080',
        'socks5://ZmFrZQ%3D%3D@127.0.0.1:1080',
        'socks5://!@127.0.0.1:1080',
      ];
      final nodes = normalizeConcordLinks(links, [
        for (final _ in links) [socks],
      ]);
      expect(nodes.map((line) => line.single), everyElement(same(socks)));
    });

    test(
      'requires TLS certificate verification without changing plain HTTP',
      () {
        const http = {'type': 'http', 'tls': false};
        const https = {'type': 'http', 'tls': true, 'skip-cert-verify': true};
        final nodes = normalizeConcordLinks(
          ['http://127.0.0.1:8080', 'https://127.0.0.1:8443'],
          [
            [http],
            [https],
          ],
        );
        expect(nodes.first.single, same(http));
        expect(nodes.last.single['skip-cert-verify'], isFalse);
        expect(https['skip-cert-verify'], isTrue);
      },
    );

    test('rejects a result count that does not match the input', () {
      expect(
        () => normalizeConcordLinks(['socks5://127.0.0.1:1080'], []),
        throwsFormatException,
      );
    });
  });

  test(
    'Concord runs PowerShell from the absolute Windows system directory',
    () {
      const fallback =
          r'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe';
      for (final root in [null, '', 'Windows', r'\Windows', 'D:Windows']) {
        expect(concordPowerShellPath(root), fallback);
      }
      expect(
        concordPowerShellPath(r'D:\System Folder'),
        r'D:\System Folder\System32\WindowsPowerShell\v1.0\powershell.exe',
      );
    },
  );

  test('launch failure is not a successful validation', () async {
    final validator = ConcordDesktop('${home.path}/missing');
    await expectLater(
      validator.validate(profile.path),
      throwsA(isA<ProcessException>()),
    );
  });

  test(
    'invalid inline profiles are rejected before starting a process',
    () async {
      final core = ConcordDesktop('${home.path}/missing');
      for (final source in [
        'proxies: [',
        'proxies: []',
        'proxies: [null]',
        'proxies: [{name: A, type: http}]',
        'proxies: [{name: A, server: 127.0.0.1}]',
        'proxies: [{name: A, type: DIRECT, server: 127.0.0.1}]',
        'proxies: [{name: DIRECT, type: http, server: 127.0.0.1}]',
        'proxies: [&a {name: A, type: http, server: 127.0.0.1}, *a]',
      ]) {
        await profile.writeAsString(source);
        await expectLater(
          core.load(profile.path),
          throwsFormatException,
          reason: source,
        );
      }
    },
  );

  test(
    'missing Concord never starts an alternative core or edits the profile',
    () async {
      final core = ConcordDesktop('${home.path}/missing');
      const source =
          'proxies: [{name: A, type: http, server: 127.0.0.1, port: 8080}]';
      await profile.writeAsString(source);
      await expectLater(
        core.load(profile.path),
        throwsA(isA<ProcessException>()),
      );
      expect(await profile.readAsString(), source);
      await expectLater(
        ConcordCheck(core).run(),
        throwsA(isA<ProcessException>()),
      );
    },
  );
}
