import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/browser_fingerprint.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/exposure_probe.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/icu.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app.dart';
import 'config.dart';
import 'ip_quality.dart';
import 'outbound_ip.dart';
import 'state.dart';

part 'generated/fingerprint.g.dart';

const _browserTimeout = Duration(seconds: 45);

@Riverpod(keepAlive: true)
SystemIdentityHost? systemIdentityHost(Ref ref) =>
    systemIdentityHostOf(isMacOS: system.isMacOS, isWindows: system.isWindows);

@Riverpod(keepAlive: true)
Icu? icu(Ref ref) => Icu.instance;

@Riverpod(keepAlive: true)
Future<bool> Function(Uri uri) browserLauncher(Ref ref) =>
    (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);

@Riverpod(keepAlive: true)
Dio exposureDirectDio(Ref ref) => directDio();

@Riverpod(keepAlive: true)
Dio exposureProxiedDio(Ref ref) => request.dio;

@riverpod
class SystemIdentityState extends _$SystemIdentityState {
  @override
  Future<SystemIdentity> build() async =>
      await ref.watch(systemIdentityHostProvider)?.read() ??
      const SystemIdentity();

  /// Keeps what is shown until the answer lands: this runs each time the
  /// person comes back from a settings page.
  Future<void> refresh() async {
    final host = ref.read(systemIdentityHostProvider);
    if (host == null) return;
    final next = await AsyncValue.guard(host.read);
    if (ref.mounted && (next.hasValue || !state.hasValue)) state = next;
  }

  Future<SystemChange> setTimeZone(String zone, {required String prompt}) =>
      _change((host) => host.setTimeZone(zone, prompt: prompt));

  Future<SystemChange> setLanguage(String tag) =>
      _change((host) => host.setLanguage(tag));

  Future<SystemChange> setBrowser(Browser browser) =>
      _change((host) => host.setBrowser(browser));

  Future<SystemChange> _change(
    Future<SystemChange> Function(SystemIdentityHost host) change,
  ) async {
    final host = ref.read(systemIdentityHostProvider);
    if (host == null || ref.read(safeModeProvider)) {
      return SystemChange.declined;
    }
    final link = ref.keepAlive();
    try {
      return await change(host);
    } finally {
      await refresh();
      link.close();
    }
  }
}

/// Null while disconnected or before the first answer.
@riverpod
IpInfo? fingerprintExitInfo(Ref ref) => ref.watch(isStartProvider)
    ? ref.watch(
        outboundIpProbeProvider.select(
          (state) => state.valueOf(routedOutbound),
        ),
      )
    : null;

@riverpod
Future<IpLocation?> ipLocation(Ref ref, String ip) async {
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  final location = await locateIp(
    ref.watch(exposureProxiedDioProvider),
    ip,
    cancelToken: cancelToken,
  );
  if (location != null && ref.mounted) ref.keepAlive();
  return location;
}

@riverpod
FingerprintExit? fingerprintExit(Ref ref) {
  final info = ref.watch(fingerprintExitInfoProvider);
  if (info == null) return null;
  return (
    info: info,
    quality: ref.watch(ipQualityProvider(info.ip)).value,
    location: ref.watch(ipLocationProvider(info.ip)).value,
  );
}

/// The persona the person picked, else what goes with the exit.
@riverpod
FingerprintExpectation? fingerprintExpectation(Ref ref) {
  final persona = ref.watch(
    appSettingProvider.select((state) => state.fingerprintPersona),
  );
  if (persona != null) {
    return FingerprintExpectation.ofPersona(
      persona,
      icu: ref.watch(icuProvider),
    );
  }
  final exit = ref.watch(fingerprintExitProvider);
  return exit == null
      ? null
      : FingerprintExpectation.of(exit, icu: ref.watch(icuProvider));
}

/// Empty until asked, and again once the traffic leaves elsewhere.
@Riverpod(keepAlive: true)
class ExposureCheck extends _$ExposureCheck {
  @override
  AsyncValue<Exposure?> build() {
    ref.watch(fingerprintExitInfoProvider);
    return const AsyncData(null);
  }

  Future<void> check() async {
    if (state.isLoading) return;
    final exit = ref.read(fingerprintExitInfoProvider);
    state = const AsyncLoading();
    final cancelToken = CancelToken();
    ref.onDispose(cancelToken.cancel);
    final next = await AsyncValue.guard<Exposure?>(
      () => probeExposure(
        direct: ref.read(exposureDirectDioProvider),
        proxied: ref.read(exposureProxiedDioProvider),
        cancelToken: cancelToken,
      ),
    );
    if (!cancelToken.isCancelled &&
        exit == ref.read(fingerprintExitInfoProvider)) {
      state = next;
    }
  }
}

enum BrowserCheckOutcome {
  answered,
  unanswered,

  /// Another check or another exit took over, so there is nothing to report.
  superseded,
}

@Riverpod(keepAlive: true)
class BrowserFingerprintCheck extends _$BrowserFingerprintCheck {
  BrowserCheck? _running;
  var _run = 0;

  @override
  AsyncValue<BrowserFingerprint?> build() {
    ref.watch(fingerprintExitInfoProvider);
    ref.onDispose(cancel);
    return const AsyncData(null);
  }

  Future<BrowserCheckOutcome> check(
    BrowserCheckTexts texts, {
    Duration timeout = _browserTimeout,
  }) async {
    cancel();
    final run = _run;
    state = const AsyncLoading();
    BrowserFingerprint? found;
    try {
      found = await _ask(texts, timeout, run);
    } finally {
      if (run == _run) {
        _running = null;
        state = AsyncData(found);
      }
    }
    return run != _run
        ? BrowserCheckOutcome.superseded
        : found == null
        ? BrowserCheckOutcome.unanswered
        : BrowserCheckOutcome.answered;
  }

  Future<BrowserFingerprint?> _ask(
    BrowserCheckTexts texts,
    Duration timeout,
    int run,
  ) async {
    final check = await BrowserCheck.start(texts);
    final timer = Timer(timeout, () => unawaited(check.close()));
    try {
      if (run != _run) return null;
      _running = check;
      return await ref.read(browserLauncherProvider)(check.address)
          ? await check.result
          : null;
    } finally {
      timer.cancel();
      unawaited(check.close());
    }
  }

  void cancel() {
    _run++;
    final running = _running;
    _running = null;
    if (running != null) unawaited(running.close());
  }
}

@riverpod
String systemVersion(Ref ref) => Platform.operatingSystemVersion;

@riverpod
FingerprintReport fingerprintReport(Ref ref) {
  final browser = ref.watch(browserFingerprintCheckProvider).value;
  final resolver = browser?.resolver;
  return FingerprintReport.of(
    exit: ref.watch(fingerprintExitProvider),
    expectation: ref.watch(fingerprintExpectationProvider),
    identity: ref.watch(systemIdentityStateProvider).value,
    exposure: ref.watch(exposureCheckProvider).value,
    browser: browser,
    browserResolverCountry: resolver == null
        ? null
        : ref.watch(ipLocationProvider(resolver)).value?.countryCode,
    systemVersion: ref.watch(systemVersionProvider),
    isMacOS: system.isMacOS,
  );
}
