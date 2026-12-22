import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/fingerprint.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_identity.dart';

const _texts = (title: 't', running: 'r', done: 'd', failed: 'f');
const _seoul = IpInfo(ip: '203.0.113.8', countryCode: 'KR');
const _tokyo = IpInfo(ip: '203.0.113.9', countryCode: 'JP');

final _exit = NotifierProvider<_Exit, IpInfo?>(_Exit.new);

class _Exit extends Notifier<IpInfo?> {
  @override
  IpInfo? build() => _seoul;

  void move(IpInfo? info) => state = info;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.answer);

  final FutureOr<String> Function(Uri uri) answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(await answer(options.uri), 200);

  @override
  void close({bool force = false}) {}
}

Dio _dio(FutureOr<String> Function(Uri uri) answer) =>
    Dio()..httpClientAdapter = _Adapter(answer);

void main() {
  late FakeIdentityHost host;

  setUp(() {
    host = FakeIdentityHost();
    final bindingOverrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = bindingOverrides);
  });

  ProviderContainer build({
    bool safeMode = false,
    Future<bool> Function(Uri uri)? open,
    FutureOr<String> Function(Uri uri)? answer,
  }) {
    final container = ProviderContainer(
      overrides: [
        safeModeProvider.overrideWithValue(safeMode),
        systemIdentityHostProvider.overrideWithValue(host),
        browserLauncherProvider.overrideWithValue(open ?? (_) async => false),
        fingerprintExitInfoProvider.overrideWith((ref) => ref.watch(_exit)),
        for (final info in [_seoul, _tokyo])
          ipQualityProvider(info.ip).overrideWithValue(const AsyncLoading()),
        exposureDirectDioProvider.overrideWithValue(_dio(answer ?? (_) => '')),
        exposureProxiedDioProvider.overrideWithValue(_dio(answer ?? (_) => '')),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> post(Uri page, String body) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(page);
      request.write(body);
      await (await request.close()).drain<void>();
    } finally {
      client.close(force: true);
    }
  }

  group('system settings', () {
    test('are read again after a change', () async {
      final container = build();
      container.listen(systemIdentityStateProvider, (_, _) {});
      await container.read(systemIdentityStateProvider.future);

      final change = await container
          .read(systemIdentityStateProvider.notifier)
          .setTimeZone('Asia/Seoul', prompt: '');

      expect(change, SystemChange.done);
      expect(
        container.read(systemIdentityStateProvider).value?.timeZone,
        'Asia/Seoul',
      );
    });

    test('stay as they are in safe mode', () async {
      final container = build(safeMode: true);
      container.listen(systemIdentityStateProvider, (_, _) {});
      await container.read(systemIdentityStateProvider.future);
      final state = container.read(systemIdentityStateProvider.notifier);

      expect(
        await state.setTimeZone('Asia/Seoul', prompt: ''),
        SystemChange.declined,
      );
      expect(await state.setLanguage('ko-KR'), SystemChange.declined);
      expect(await state.setBrowser(safari), SystemChange.declined);
      expect(host.changes, isEmpty);
    });

    test('are read again after a change that failed', () async {
      final container = build();
      container.listen(systemIdentityStateProvider, (_, _) {});
      await container.read(systemIdentityStateProvider.future);
      host.failure = const ProcessException('tzutil', []);

      await expectLater(
        container.read(systemIdentityStateProvider.notifier).setLanguage('ko'),
        throwsA(isA<ProcessException>()),
      );
      expect(host.reads, 2);
      expect(container.read(systemIdentityStateProvider).value?.languages, [
        'en-US',
      ]);
    });
  });

  group('the browser check', () {
    test('keeps what the page sent until the exit moves', () async {
      final container = build(
        open: (page) async {
          unawaited(post(page, jsonEncode({'timeZone': 'Asia/Seoul'})));
          return true;
        },
      );
      final checks = container.read(browserFingerprintCheckProvider.notifier);

      expect(await checks.check(_texts), BrowserCheckOutcome.answered);
      expect(
        container.read(browserFingerprintCheckProvider).value?.timeZone,
        'Asia/Seoul',
      );

      container.read(_exit.notifier).move(_tokyo);
      expect(container.read(browserFingerprintCheckProvider).value, isNull);
    });

    test('ends when no browser opens or none answers', () async {
      var opens = false;
      final container = build(open: (_) async => opens);
      final checks = container.read(browserFingerprintCheckProvider.notifier);

      expect(await checks.check(_texts), BrowserCheckOutcome.unanswered);
      opens = true;
      expect(
        await checks.check(_texts, timeout: const Duration(milliseconds: 20)),
        BrowserCheckOutcome.unanswered,
      );
      expect(
        container.read(browserFingerprintCheckProvider).isLoading,
        isFalse,
      );
    });

    test('gives way to a second one', () async {
      final pages = <Uri>[];
      final container = build(
        open: (page) async {
          pages.add(page);
          return true;
        },
      );
      final checks = container.read(browserFingerprintCheckProvider.notifier);

      final first = checks.check(_texts);
      final second = checks.check(_texts);
      expect(await first, BrowserCheckOutcome.superseded);
      expect(container.read(browserFingerprintCheckProvider).isLoading, isTrue);
      while (pages.isEmpty) {
        await Future<void>.delayed(Duration.zero);
      }
      await post(pages.last, '{"cores":8}');

      expect(await second, BrowserCheckOutcome.answered);
      expect(container.read(browserFingerprintCheckProvider).value?.cores, 8);
    });

    test('does not stay busy when the browser cannot be asked', () async {
      final container = build(
        open: (_) async => throw const FormatException('no browser'),
      );

      await expectLater(
        container.read(browserFingerprintCheckProvider.notifier).check(_texts),
        throwsFormatException,
      );
      expect(
        container.read(browserFingerprintCheckProvider).isLoading,
        isFalse,
      );
    });
  });

  group('the leak check', () {
    test('lands in the report', () async {
      final container = build(
        answer: (uri) => switch (uri.host) {
          'api4.ipify.org' => '198.51.100.4',
          _ => '',
        },
      );
      container.listen(fingerprintReportProvider, (_, _) {});

      await container.read(exposureCheckProvider.notifier).check();

      expect(
        container
            .read(fingerprintReportProvider)
            .verdictOf(FingerprintCheck.directV4),
        CheckVerdict.good,
      );
    });

    test('is dropped when the exit moves under it', () async {
      final gate = Completer<String>();
      final container = build(answer: (_) => gate.future);
      container.listen(exposureCheckProvider, (_, _) {});

      final check = container.read(exposureCheckProvider.notifier).check();
      expect(container.read(exposureCheckProvider).isLoading, isTrue);
      container.read(_exit.notifier).move(_tokyo);
      expect(container.read(exposureCheckProvider).isLoading, isFalse);
      gate.complete('198.51.100.4');
      await check;

      expect(container.read(exposureCheckProvider).value, isNull);
    });
  });
}
