import 'dart:io';

import 'package:fl_clash/common/system_identity.dart';
import 'package:flutter_test/flutter_test.dart';

ProcessResult _ok([String stdout = '']) => ProcessResult(1, 0, stdout, '');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a language tag splits into its language, script and region', () {
    expect(splitLanguageTag('zh-Hant-TW'), (
      language: 'zh',
      script: 'Hant',
      region: 'TW',
    ));
    expect(splitLanguageTag('en_kr@calendar=buddhist').region, 'KR');
    expect(splitLanguageTag('fr'), (
      language: 'fr',
      script: null,
      region: null,
    ));
  });

  group('macOS', () {
    late Directory home;
    late Link localTime;
    final commands = <List<String>>[];
    final answers = <String, String>{};

    Future<ProcessResult> run(String executable, List<String> arguments) async {
      commands.add([executable, ...arguments]);
      final answer = answers[arguments.last];
      return arguments.first == 'read' && answer == null
          ? ProcessResult(1, 1, '', 'does not exist')
          : _ok(answer ?? '');
    }

    setUp(() async {
      commands.clear();
      answers.clear();
      home = await Directory.systemTemp.createTemp('identity');
      localTime = Link('${home.path}/localtime');
      await localTime.create('/var/db/timezone/zoneinfo/Asia/Seoul');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MacOSIdentityHost.channel,
            (call) async => switch (call.method) {
              'read' => {
                'browsers': [
                  {'id': 'com.apple.Safari', 'name': 'Safari'},
                  {'id': 'com.google.Chrome', 'name': 'Chrome'},
                ],
                'current': 'com.google.Chrome',
              },
              'set' => call.arguments == 'com.apple.Safari',
              _ => null,
            },
          );
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MacOSIdentityHost.channel, null);
      await home.delete(recursive: true);
    });

    test('reads what the system tells every app', () async {
      answers.addAll({
        'Active': '1\n',
        'AppleLanguages': '(\n    "en-KR",\n    "zh-Hans-KR"\n)\n',
        'AppleLocale': 'en_KR@calendar=gregorian\n',
      });

      final identity = await MacOSIdentityHost(
        run: run,
        localTime: localTime.path,
      ).read();

      expect(identity.timeZone, 'Asia/Seoul');
      expect(identity.automaticTimeZone, isTrue);
      expect(identity.languages, ['en-KR', 'zh-Hans-KR']);
      expect(identity.region, 'en-KR');
      expect(identity.browser?.name, 'Chrome');
      expect(identity.browsers, hasLength(2));
    });

    test('the country it was made for ends its model number', () {
      String? of(String region) => MacOSIdentityHost.parseSalesCountry(
        '    "model" = <"Mac17,2">\n    "region-info" = <$region>\n',
      );

      expect(of('43482f4100000000'), 'CN');
      expect(of('"KH/A"'), 'KR');
      expect(of('"QQ/A"'), isNull);
      expect(MacOSIdentityHost.parseSalesCountry(''), isNull);
    });

    test('missing settings leave their fields empty', () async {
      final identity = await MacOSIdentityHost(
        run: run,
        localTime: '${home.path}/none',
      ).read();

      expect(identity.timeZone, isNull);
      expect(identity.automaticTimeZone, isFalse);
      expect(identity.languages, isEmpty);
      expect(identity.region, isNull);
    });

    test('a new language leads and takes the others to its region', () async {
      answers['AppleLanguages'] = '(\n    "en-KR",\n    "zh-Hans-KR"\n)\n';

      await MacOSIdentityHost(run: run).setLanguage('zh-Hant-TW');

      expect(commands.skip(1).map((command) => command.skip(3)), [
        ['AppleLanguages', '-array', 'zh-Hant-TW', 'en-TW', 'zh-Hans-TW'],
        ['AppleLocale', 'zh-Hant_TW'],
      ]);
      expect(MacOSIdentityHost.reorderLanguages(['en-KR', 'ko-KR'], 'en-US'), [
        'en-US',
        'ko-US',
      ]);
    });

    test('a time zone is reported only once the system holds it', () async {
      String? shell;
      var applies = true;
      final host = MacOSIdentityHost(
        run: run,
        localTime: localTime.path,
        runAsAdministrator: (command, _) async {
          shell = command;
          if (applies) {
            final zone = command.contains('Monaco') ? 'Rome' : 'Paris';
            await localTime.update('/var/db/timezone/zoneinfo/Europe/$zone');
          }
          return true;
        },
      );

      expect(
        await host.setTimeZone('Europe/Paris', prompt: ''),
        SystemChange.done,
      );
      expect(shell, contains('-settimezone Europe/Paris'));

      expect(
        await host.setTimeZone('Europe/Monaco', prompt: ''),
        SystemChange.done,
        reason: 'the system may keep another name of the place',
      );

      applies = false;
      await expectLater(
        host.setTimeZone('Asia/Tokyo', prompt: ''),
        throwsA(isA<ProcessException>()),
      );
    });

    test('turning the password dialog down changes nothing', () async {
      final host = MacOSIdentityHost(
        run: run,
        localTime: localTime.path,
        runAsAdministrator: (_, _) async => false,
      );

      expect(
        await host.setTimeZone('Europe/Paris', prompt: ''),
        SystemChange.declined,
      );
    });

    test('nothing but a zone name reaches the administrator shell', () {
      for (final zone in ['a; reboot', r'$(id)', "x'y", 'a b', '']) {
        expect(
          () => MacOSIdentityHost.timeZoneShell(zone),
          throwsArgumentError,
        );
      }
      expect(
        MacOSIdentityHost.timeZoneShell('America/Port-au-Prince'),
        contains('-settimezone America/Port-au-Prince; '),
      );
    });

    test('a zone the system tool passed over is linked by hand', () async {
      final seoul = File('${home.path}/Seoul')..writeAsStringSync('KST');
      final saigon = File('${home.path}/Saigon')..writeAsStringSync('ICT');
      final alias = '${home.path}/Ho_Chi_Minh';
      Process.runSync('/bin/ln', [saigon.path, alias]);
      Future<String> link(String file) async {
        final result = await Process.run('/bin/sh', [
          '-c',
          MacOSIdentityHost.linkShell(file, localTime.path),
        ]);
        expect(result.exitCode, 0, reason: '${result.stderr}');
        return localTime.target();
      }

      await localTime.update(seoul.path);
      expect(await link(saigon.path), saigon.path);
      expect(await link(alias), saigon.path, reason: 'the same clock already');
      expect(await link('${home.path}/Mars'), saigon.path);
    }, skip: Platform.isWindows);

    test('the system prompt decides whether the browser changes', () async {
      final host = MacOSIdentityHost(run: run);

      expect(
        await host.setBrowser((id: 'com.apple.Safari', name: 'Safari')),
        SystemChange.done,
      );
      expect(
        await host.setBrowser((id: 'org.mozilla.firefox', name: 'Firefox')),
        SystemChange.declined,
      );
    });
  });

  group('Windows', () {
    const answer =
        '{"timeZone":"Korea Standard Time","automatic":true,'
        '"languages":["ko","en-US"],"region":"ko-KR","browsers":['
        '{"id":"ChromeHTML","name":"Google Chrome","key":"Google Chrome",'
        '"machine":true},'
        '{"id":"FirefoxURL-1","name":"Firefox","key":"Firefox-1",'
        '"machine":false},'
        '{"id":"ChromeHTML","name":"Again","key":"Again","machine":true}]}';
    final scripts = <Map<String, String>>[];
    final tools = <List<String>>[];
    final opened = <Uri>[];

    WindowsIdentityHost host({ProcessResult? result}) => WindowsIdentityHost(
      run: (_, environment) async {
        scripts.add(environment);
        return result ?? _ok(answer);
      },
      runTool: (executable, arguments) async {
        tools.add([executable, ...arguments]);
        return _ok();
      },
      readBrowserId: () => 'ChromeHTML',
      ianaZoneOf: (zone) => zone == 'Korea Standard Time' ? 'Asia/Seoul' : null,
      windowsZoneOf: (zone) =>
          zone == 'Asia/Seoul' ? 'Korea Standard Time' : null,
      openSettings: (uri) async {
        opened.add(uri);
        return true;
      },
    );

    setUp(() {
      scripts.clear();
      tools.clear();
      opened.clear();
    });

    test('reads the answer once per browser', () async {
      final identity = await host().read();

      expect(identity.timeZone, 'Asia/Seoul');
      expect(identity.automaticTimeZone, isTrue);
      expect(identity.languages, ['ko', 'en-US']);
      expect(identity.region, 'ko-KR');
      expect(identity.browser?.name, 'Google Chrome');
      expect(identity.browsers.map((browser) => browser.name), [
        'Google Chrome',
        'Firefox',
      ]);
    });

    test('a failed script is an error, not an empty answer', () async {
      await expectLater(
        host(result: ProcessResult(1, 1, '', 'denied')).read(),
        throwsA(isA<ProcessException>()),
      );
    });

    test('a time zone goes by the name Windows gives it', () async {
      expect(
        await host().setTimeZone('Asia/Seoul', prompt: ''),
        SystemChange.done,
      );
      expect(tools, [
        ['tzutil', '/s', 'Korea Standard Time'],
      ]);
      await expectLater(
        host().setTimeZone('Mars/Base', prompt: ''),
        throwsA(isA<ProcessException>()),
      );
    });

    test('Chinese goes by the tag Windows formats dates with', () async {
      await host().setLanguage('zh-Hant-TW');
      await host().setLanguage('en-US');

      expect(scripts.map((environment) => environment['MYNTRA_LANGUAGE']), [
        'zh-TW',
        'en-US',
      ]);
    });

    test('a browser is picked on its own settings page', () async {
      final windows = host();
      final identity = await windows.read();
      for (final browser in identity.browsers) {
        expect(await windows.setBrowser(browser), SystemChange.handedOver);
      }
      await windows.setBrowser((id: 'gone', name: 'Gone'));

      expect(opened.map((uri) => uri.toString()), [
        'ms-settings:defaultapps?registeredAppMachine=Google%20Chrome',
        'ms-settings:defaultapps?registeredAppUser=Firefox-1',
        'ms-settings:defaultapps',
      ]);
    });
  });

  test('the machine running this answers for itself', () async {
    final host = systemIdentityHostOf(
      isMacOS: Platform.isMacOS,
      isWindows: Platform.isWindows,
    );
    final identity = await host!.read();

    expect(identity.timeZone, isNotEmpty);
    expect(identity.languages, isNotEmpty);
  }, skip: !Platform.isMacOS && !Platform.isWindows);
}
