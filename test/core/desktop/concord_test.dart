import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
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
