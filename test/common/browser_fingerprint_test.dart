import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/browser_fingerprint.dart';
import 'package:flutter_test/flutter_test.dart';

const _texts = (
  title: 'Check <b>',
  running: 'Running',
  done: 'Done</script><script>',
  failed: 'Failed',
);

Future<(int, String, HttpHeaders)> _request(
  Uri uri, {
  String method = 'GET',
  String? host,
  String? body,
}) async {
  final client = HttpClient();
  try {
    final request = await client.openUrl(method, uri);
    if (host != null) request.headers.set(HttpHeaders.hostHeader, host);
    if (body != null) request.write(body);
    final response = await request.close();
    return (
      response.statusCode,
      await utf8.decodeStream(response),
      response.headers,
    );
  } finally {
    client.close(force: true);
  }
}

void main() {
  group('what the page sent', () {
    test('is read field by field', () {
      final found = BrowserFingerprint.fromJson({
        'userAgent': ' Mozilla/5.0 ',
        'languages': ['ko-KR', 7, '', 'en'],
        'timeZone': 'Asia/Seoul',
        'cores': 10,
        'memory': 0.5,
        'automated': true,
        'v4': '203.0.113.8',
        'v6': 'nonsense',
        'resolver': '198.51.100.53',
      });

      expect(found.userAgent, 'Mozilla/5.0');
      expect(found.languages, ['ko-KR', 'en']);
      expect(found.cores, 10);
      expect(found.memory, 0.5);
      expect(found.automated, isTrue);
      expect(found.v4, '203.0.113.8');
      expect(found.v6, isNull);
      expect(found.gpu, isNull);
    });

    test('is held against what the browser told the server', () {
      Set<BrowserQuirk> of({String? agent, String? language}) =>
          BrowserFingerprint.fromJson(
            {
              'userAgent': 'Mozilla/5.0',
              'languages': ['en-US', 'en'],
              'quirks': ['canvas', 'nonsense', 4],
            },
            userAgentHeader: agent,
            languageHeader: language,
          ).quirks;

      expect(of(), {BrowserQuirk.canvas});
      expect(of(agent: 'Mozilla/5.0', language: 'en-US,en;q=0.9'), {
        BrowserQuirk.canvas,
      });
      expect(of(agent: 'Mozilla/4.0', language: 'zh-CN,zh;q=0.9'), {
        BrowserQuirk.canvas,
        BrowserQuirk.userAgent,
        BrowserQuirk.language,
      });
    });

    test('is dropped where it has the wrong shape and cut where too long', () {
      final found = BrowserFingerprint.fromJson({
        'userAgent': 'x' * 5000,
        'languages': List.filled(500, 'en'),
        'timeZone': ['Asia/Seoul'],
        'cores': -4,
        'memory': '8',
        'fonts': double.infinity,
        'automated': 'true',
        'webRtc': 'none',
      });

      expect(found.userAgent, hasLength(300));
      expect(found.languages, hasLength(16));
      expect(found.timeZone, isNull);
      expect(found.cores, isNull);
      expect(found.memory, isNull);
      expect(found.fonts, isNull);
      expect(found.automated, isFalse);
      expect(found.webRtc, isEmpty);
    });

    test('keeps only addresses that tell where this machine is', () {
      final found = BrowserFingerprint.fromJson({
        'webRtc': [
          '3f2a.local',
          '192.168.1.4',
          '10.0.0.2',
          '172.20.1.1',
          '198.18.0.1',
          '100.72.1.9',
          'fd00::1',
          'fe80::1',
          '198.51.100.4',
          '2001:db8::4',
        ],
      });

      expect(found.webRtc, ['198.51.100.4', '2001:db8::4']);
    });
  });

  group('the page', () {
    late BrowserCheck check;

    setUp(() async {
      final bindingOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = bindingOverrides);
      check = await BrowserCheck.start(
        _texts,
        script: 'run()',
        resolverProbe: 'https://probe.edns.ip-api.com/json',
      );
    });

    tearDown(() => check.close());

    test('is served on this machine alone, with its texts escaped', () async {
      final (status, page, headers) = await _request(check.address);

      expect(InternetAddress(check.address.host).isLoopback, isTrue);
      expect(status, HttpStatus.ok);
      expect(page, contains('Check &lt;b&gt;'));
      expect('</script>'.allMatches(page), hasLength(1));
      expect(
        headers.value('Content-Security-Policy'),
        allOf(contains("default-src 'none'"), isNot(contains('unsafe'))),
      );
    });

    test('is found only under its own address', () async {
      final port = check.address.port;

      expect(
        (await _request(check.address.replace(path: '/guess'))).$1,
        HttpStatus.notFound,
      );
      expect(
        (await _request(check.address, host: 'evil.example:$port')).$1,
        HttpStatus.notFound,
      );
      expect(
        (await _request(check.address, method: 'PUT')).$1,
        HttpStatus.methodNotAllowed,
      );
    });

    test('hands over the first answer it can read', () async {
      for (final body in ['nonsense', '[]', '"${'x' * 70000}"']) {
        final (status, _, _) = await _request(
          check.address,
          method: 'POST',
          body: body,
        );
        expect(status, HttpStatus.badRequest);
      }

      final (status, _, _) = await _request(
        check.address,
        method: 'POST',
        body: '{"timeZone":"Asia/Seoul"}',
      );
      expect(status, HttpStatus.noContent);
      expect((await check.result)?.timeZone, 'Asia/Seoul');
      expect((await _request(check.address)).$1, HttpStatus.notFound);
    });

    test('ends without an answer once closed', () async {
      await check.close();

      expect(await check.result, isNull);
    });
  });
}
