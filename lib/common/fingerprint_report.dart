import 'package:fl_clash/common/browser_fingerprint.dart';
import 'package:fl_clash/common/exposure_probe.dart';
import 'package:fl_clash/common/fingerprint_marks.dart';
import 'package:fl_clash/common/icu.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';

enum CheckVerdict {
  /// Nothing to hold the value against.
  neutral,
  good,

  /// Tells a story that does not fit the exit, or is odd in itself.
  notice,

  /// Shows where this machine really is, or that a program drives it.
  risk,
}

enum FingerprintGroup { exit, exposure, system, browser }

enum FingerprintCheck {
  exitAddress(FingerprintGroup.exit),
  exitCountry(FingerprintGroup.exit),
  exitOperator(FingerprintGroup.exit),
  exitType(FingerprintGroup.exit),
  exitReputation(FingerprintGroup.exit),
  directV4(FingerprintGroup.exposure),
  directV6(FingerprintGroup.exposure),
  resolver(FingerprintGroup.exposure),
  timeZone(FingerprintGroup.system),
  language(FingerprintGroup.system),
  region(FingerprintGroup.system),
  browser(FingerprintGroup.system),
  systemVersion(FingerprintGroup.system),
  salesCountry(FingerprintGroup.system),
  browserAddress(FingerprintGroup.browser),
  webRtc(FingerprintGroup.browser),
  browserResolver(FingerprintGroup.browser),
  browserTimeZone(FingerprintGroup.browser),
  browserLanguage(FingerprintGroup.browser),
  userAgent(FingerprintGroup.browser),
  automation(FingerprintGroup.browser),
  gpu(FingerprintGroup.browser),
  screen(FingerprintGroup.browser),
  hardware(FingerprintGroup.browser),
  canvas(FingerprintGroup.browser),
  audio(FingerprintGroup.browser),
  fonts(FingerprintGroup.browser);

  const FingerprintCheck(this.group);

  final FingerprintGroup group;
}

@immutable
class FingerprintItem {
  const FingerprintItem({
    required this.check,
    this.fit = CheckVerdict.neutral,
    this.value,
    this.marks = const {},
  });

  final FingerprintCheck check;

  /// How it holds up against the exit or the persona.
  final CheckVerdict fit;

  /// Null when the check found nothing to show, which can be the good answer.
  final String? value;
  final Set<FingerprintMark> marks;

  CheckVerdict get verdict =>
      marks.isEmpty || fit == CheckVerdict.risk ? fit : CheckVerdict.notice;
}

/// Where the proxied traffic comes out, as far as it is known yet.
typedef FingerprintExit = ({
  IpInfo info,
  IpQuality? quality,
  IpLocation? location,
});

/// What everything is held against: the exit's country, or a persona.
class FingerprintExpectation {
  const FingerprintExpectation({
    required this.countryCode,
    this.timeZone,
    this.countryTimeZones = const [],
    this.language,
    this.isPersona = false,
    required this.offsetOf,
  });

  factory FingerprintExpectation.of(FingerprintExit exit, {Icu? icu}) {
    final country = exit.info.countryCode.toUpperCase();
    return FingerprintExpectation(
      countryCode: country,
      timeZone: exit.location?.timeZone,
      countryTimeZones: icu?.timeZonesOf(country) ?? const [],
      language: icu?.languageOf(country),
      offsetOf: (zone, at) => icu?.offsetOf(zone, at),
    );
  }

  factory FingerprintExpectation.ofPersona(
    FingerprintPersona persona, {
    Icu? icu,
  }) => FingerprintExpectation(
    countryCode: persona.countryCode,
    timeZone: persona.timeZone,
    language: persona.language,
    isPersona: true,
    offsetOf: (zone, at) => icu?.offsetOf(zone, at),
  );

  final String countryCode;
  final String? timeZone;
  final List<String> countryTimeZones;
  final String? language;

  /// Asked for by the person, so the exit too can be the one that is off.
  final bool isPersona;
  final Duration? Function(String zone, DateTime at) offsetOf;

  /// The zone to move this machine to; null when the country alone leaves
  /// several to pick from.
  String? get suggestedTimeZone =>
      timeZone ??
      (countryTimeZones.length == 1 ? countryTimeZones.single : null);

  /// Sites compare clocks, not names, so Vancouver passes for Los Angeles. A
  /// persona takes the zone itself: Seoul's clock is not enough for Tokyo.
  CheckVerdict timeZoneVerdict(String? zone) {
    final expected = timeZone == null ? countryTimeZones : [timeZone!];
    if (zone == null || expected.isEmpty) return CheckVerdict.neutral;
    return expected.any(
          (other) => isPersona ? zone == other : _sameClock(zone, other),
        )
        ? CheckVerdict.good
        : CheckVerdict.notice;
  }

  bool _sameClock(String a, String b) {
    if (a == b) return true;
    final year = DateTime.now().year;
    return [DateTime.utc(year), DateTime.utc(year, 7)].every((at) {
      final offset = offsetOf(a, at);
      return offset != null && offset == offsetOf(b, at);
    });
  }

  /// English is at home everywhere, unless its region names another country or
  /// the persona reads something else.
  CheckVerdict languageVerdict(String? tag) {
    final expected = language;
    if (tag == null || expected == null) return CheckVerdict.neutral;
    final parts = splitLanguageTag(tag);
    final wanted = splitLanguageTag(expected);
    final fits =
        (parts.language == wanted.language ||
            (parts.language == 'en' && !isPersona)) &&
        (parts.script == null ||
            wanted.script == null ||
            parts.script == wanted.script) &&
        (parts.region == null || parts.region == countryCode);
    return fits ? CheckVerdict.good : CheckVerdict.notice;
  }

  /// An address on the other coast gives the persona away as well.
  CheckVerdict exitVerdict(FingerprintExit exit) {
    if (!isPersona) return CheckVerdict.neutral;
    final zone = exit.location?.timeZone;
    final expected = timeZone;
    return exit.info.countryCode.toUpperCase() == countryCode &&
            (zone == null || expected == null || _sameClock(zone, expected))
        ? CheckVerdict.good
        : CheckVerdict.notice;
  }

  CheckVerdict regionVerdict(String? locale) {
    final region = locale == null ? null : splitLanguageTag(locale).region;
    if (region == null) return CheckVerdict.neutral;
    return region == countryCode ? CheckVerdict.good : CheckVerdict.notice;
  }
}

final _browserNames = [
  ('Edge', RegExp(r'Edg/(\d+)')),
  ('Opera', RegExp(r'OPR/(\d+)')),
  ('Firefox', RegExp(r'Firefox/(\d+)')),
  ('Chrome', RegExp(r'Chrome/(\d+)')),
  ('Safari', RegExp(r'Version/(\d+)[\d.]* Safari/')),
];

/// `Chrome 143 · macOS`; the whole string where it names no browser known here.
String describeUserAgent(String userAgent) {
  for (final (name, pattern) in _browserNames) {
    if (pattern.firstMatch(userAgent)?[1] case final version?) {
      final system = userAgent.contains('Mac OS X')
          ? 'macOS'
          : userAgent.contains('Windows NT')
          ? 'Windows'
          : userAgent.contains('Linux')
          ? 'Linux'
          : null;
      return ['$name $version', ?system].join(' · ');
    }
  }
  return userAgent;
}

/// `Apple M5` out of
/// `ANGLE (Apple, ANGLE Metal Renderer: Apple M5, Unspecified Version)`, which
/// Firefox cuts to `ANGLE (Apple, ANGLE Metal Renderer: Apple M1), or similar`.
String describeGpu(String gpu) {
  final plain = gpu.replaceFirst(RegExp(r', or similar$'), '');
  final renderer = RegExp(
    r'^ANGLE \([^,]+, (.+?)(?:, [^,]+)?\)$',
  ).firstMatch(plain)?[1];
  return (renderer ?? plain)
      .replaceFirst(RegExp(r'^ANGLE Metal Renderer: '), '')
      .replaceFirst(RegExp(r' (\(0x|Direct3D).*$'), '');
}

/// Dart's `Version 26.5 (Build 25F84)` or `"Windows 11 Pro" 10.0 (Build 26100)`
/// by the name people know it.
String describeSystemVersion(String version) {
  if (RegExp(r'^Version (\S+)').firstMatch(version)?[1] case final number?) {
    return 'macOS $number';
  }
  final windows = RegExp(r'^"([^"]+)".*Build (\d+)').firstMatch(version);
  return windows == null ? version : '${windows[1]} (${windows[2]})';
}

@immutable
class FingerprintReport {
  const FingerprintReport(this.items);

  /// Without an [expectation] the values still show, held against nothing.
  factory FingerprintReport.of({
    FingerprintExit? exit,
    FingerprintExpectation? expectation,
    SystemIdentity? identity,
    Exposure? exposure,
    BrowserFingerprint? browser,
    String? browserResolverCountry,
    String? systemVersion,
    required bool isMacOS,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final items = [
      if (exit != null) ..._exitItems(exit, expectation),
      if (exit != null && exposure != null) ..._exposureItems(exit, exposure),
      if (identity != null)
        ..._systemItems(identity, expectation, systemVersion, today),
      if (browser != null)
        ..._browserItems(
          browser,
          exit,
          expectation,
          browserResolverCountry,
          today,
          isMacOS: isMacOS,
        ),
    ];
    // Only somebody who asked to look Chinese is not given away by it.
    final asked =
        expectation != null &&
        expectation.isPersona &&
        expectation.countryCode == _china;
    return FingerprintReport([
      for (final item in items)
        asked && item.marks.contains(FingerprintMark.china)
            ? FingerprintItem(
                check: item.check,
                fit: item.fit,
                value: item.value,
                marks: item.marks.difference(const {FingerprintMark.china}),
              )
            : item,
    ]);
  }

  static const _china = 'CN';

  static Set<FingerprintMark> _marks({
    bool china = false,
    bool outdated = false,
    bool altered = false,
  }) => {
    if (china) FingerprintMark.china,
    if (outdated) FingerprintMark.outdated,
    if (altered) FingerprintMark.altered,
  };

  final List<FingerprintItem> items;

  Iterable<FingerprintItem> of(FingerprintGroup group) =>
      items.where((item) => item.check.group == group);

  int count(CheckVerdict verdict) =>
      items.where((item) => item.verdict == verdict).length;

  CheckVerdict verdictOf(FingerprintCheck check) =>
      items.where((item) => item.check == check).firstOrNull?.verdict ??
      CheckVerdict.neutral;

  static List<FingerprintItem> _exitItems(
    FingerprintExit exit,
    FingerprintExpectation? expectation,
  ) {
    final quality = exit.quality;
    return [
      FingerprintItem(check: FingerprintCheck.exitAddress, value: exit.info.ip),
      FingerprintItem(
        check: FingerprintCheck.exitCountry,
        fit: expectation?.exitVerdict(exit) ?? CheckVerdict.neutral,
        value: [
          exit.info.countryCode.toUpperCase(),
          ?exit.location?.timeZone,
        ].join(' · '),
        marks: _marks(china: exit.info.countryCode.toUpperCase() == _china),
      ),
      FingerprintItem(
        check: FingerprintCheck.exitOperator,
        value: quality?.organization,
        marks: _marks(china: isChineseOperator(quality?.organization)),
      ),
      FingerprintItem(
        check: FingerprintCheck.exitType,
        fit: switch (quality?.type) {
          null => CheckVerdict.neutral,
          IpType.hosting => CheckVerdict.notice,
          _ => CheckVerdict.good,
        },
        value: quality?.type.name,
      ),
      FingerprintItem(
        check: FingerprintCheck.exitReputation,
        fit: switch (quality) {
          null => CheckVerdict.neutral,
          IpQuality(isTor: true) ||
          IpQuality(isAbuser: true) => CheckVerdict.risk,
          IpQuality(isProxy: true) ||
          IpQuality(isVpn: true) => CheckVerdict.notice,
          _ => CheckVerdict.good,
        },
        value: null,
      ),
    ];
  }

  static List<FingerprintItem> _exposureItems(
    FingerprintExit exit,
    Exposure exposure,
  ) {
    CheckVerdict addressVerdict(ExposedAddress address) {
      final direct = address.direct;
      if (direct == null) {
        return address == exposure.v4 && address.proxied == null
            ? CheckVerdict.neutral
            : CheckVerdict.good;
      }
      return direct == address.proxied || direct == exit.info.ip
          ? CheckVerdict.good
          : CheckVerdict.risk;
    }

    return [
      FingerprintItem(
        check: FingerprintCheck.directV4,
        fit: addressVerdict(exposure.v4),
        value: exposure.v4.direct,
      ),
      FingerprintItem(
        check: FingerprintCheck.directV6,
        fit: exposure.v6.direct == null
            ? CheckVerdict.good
            : addressVerdict(exposure.v6),
        value: exposure.v6.direct,
      ),
      _resolverItem(
        FingerprintCheck.resolver,
        exit,
        exposure.resolver,
        exposure.resolverCountry,
      ),
    ];
  }

  static FingerprintItem _resolverItem(
    FingerprintCheck check,
    FingerprintExit? exit,
    String? resolver,
    String? country,
  ) => FingerprintItem(
    check: check,
    fit: exit == null || country == null
        ? CheckVerdict.neutral
        : country.toUpperCase() == exit.info.countryCode.toUpperCase()
        ? CheckVerdict.good
        : CheckVerdict.risk,
    value: resolver == null
        ? null
        : country == null
        ? resolver
        : '$resolver · $country',
    marks: _marks(china: country?.toUpperCase() == _china),
  );

  static List<FingerprintItem> _systemItems(
    SystemIdentity identity,
    FingerprintExpectation? expectation,
    String? systemVersion,
    DateTime now,
  ) {
    final languages = identity.languages;
    return [
      FingerprintItem(
        check: FingerprintCheck.timeZone,
        fit:
            expectation?.timeZoneVerdict(identity.timeZone) ??
            CheckVerdict.neutral,
        value: identity.timeZone,
        marks: _marks(china: isChineseTimeZone(identity.timeZone)),
      ),
      FingerprintItem(
        check: FingerprintCheck.language,
        fit:
            expectation?.languageVerdict(languages.firstOrNull) ??
            CheckVerdict.neutral,
        value: languages.isEmpty ? null : languages.join(', '),
        marks: _marks(china: languages.any(isChineseLocale)),
      ),
      FingerprintItem(
        check: FingerprintCheck.region,
        fit:
            expectation?.regionVerdict(identity.region) ?? CheckVerdict.neutral,
        value: identity.region,
        marks: _marks(china: isChineseLocale(identity.region)),
      ),
      FingerprintItem(
        check: FingerprintCheck.browser,
        value: identity.browser?.name,
        marks: _marks(china: isChineseBrowser(identity.browser)),
      ),
      FingerprintItem(
        check: FingerprintCheck.systemVersion,
        value: systemVersion == null
            ? null
            : describeSystemVersion(systemVersion),
        marks: _marks(
          outdated:
              systemVersion != null && isOutdatedSystem(systemVersion, now),
        ),
      ),
      if (identity.salesCountry case final country?)
        FingerprintItem(
          check: FingerprintCheck.salesCountry,
          value: country,
          marks: _marks(china: country == _china),
        ),
    ];
  }

  static final _virtualGpu = RegExp(
    'swiftshader|llvmpipe|basic render|vmware|virtualbox|parallels|virtio|'
    'paravirtual',
    caseSensitive: false,
  );

  static List<FingerprintItem> _browserItems(
    BrowserFingerprint browser,
    FingerprintExit? exit,
    FingerprintExpectation? expectation,
    String? resolverCountry,
    DateTime now, {
    required bool isMacOS,
  }) {
    final known = {?browser.v4, ?browser.v6, ?exit?.info.ip};
    final leaked = [
      for (final address in browser.webRtc)
        if (!known.contains(address)) address,
    ];
    final language = browser.languages.firstOrNull;
    final address = browser.v4 ?? browser.v6;
    final gpu = browser.gpu;
    final agent = browser.userAgent;
    final hardware = [
      if (browser.cores case final cores?) '$cores',
      if (browser.memory case final memory?) '$memory GB',
    ];
    bool isOdd(BrowserQuirk quirk) => browser.quirks.contains(quirk);
    CheckVerdict seen(Object? value) =>
        value == null ? CheckVerdict.neutral : CheckVerdict.good;
    final namesSystem =
        agent != null &&
        agent.contains(isMacOS ? 'Mac OS X' : 'Windows NT') &&
        (browser.platform?.toLowerCase().startsWith(isMacOS ? 'mac' : 'win') ??
            true);
    final ownFonts = agent == null
        ? null
        : agent.contains('Mac OS X')
        ? browser.macFonts
        : agent.contains('Windows NT')
        ? browser.windowsFonts
        : null;
    return [
      FingerprintItem(
        check: FingerprintCheck.browserAddress,
        fit: exit == null || browser.v4 == null
            ? CheckVerdict.neutral
            : browser.v4 == exit.info.ip
            ? CheckVerdict.good
            : CheckVerdict.notice,
        value: address,
      ),
      FingerprintItem(
        check: FingerprintCheck.webRtc,
        fit: known.isEmpty
            ? CheckVerdict.neutral
            : leaked.isEmpty
            ? CheckVerdict.good
            : CheckVerdict.risk,
        value: leaked.isEmpty ? null : leaked.join('\n'),
      ),
      _resolverItem(
        FingerprintCheck.browserResolver,
        exit,
        browser.resolver,
        resolverCountry,
      ),
      FingerprintItem(
        check: FingerprintCheck.browserTimeZone,
        fit:
            expectation?.timeZoneVerdict(browser.timeZone) ??
            CheckVerdict.neutral,
        value: browser.timeZone,
        marks: _marks(
          china: isChineseTimeZone(browser.timeZone),
          altered: isOdd(BrowserQuirk.timeZone),
        ),
      ),
      FingerprintItem(
        check: FingerprintCheck.browserLanguage,
        fit: expectation?.languageVerdict(language) ?? CheckVerdict.neutral,
        value: browser.languages.isEmpty ? null : browser.languages.join(', '),
        marks: _marks(
          china: browser.languages.any(isChineseLocale),
          altered: isOdd(BrowserQuirk.language),
        ),
      ),
      FingerprintItem(
        check: FingerprintCheck.userAgent,
        fit: agent == null
            ? CheckVerdict.neutral
            : namesSystem
            ? CheckVerdict.good
            : CheckVerdict.notice,
        value: agent == null ? null : describeUserAgent(agent),
        marks: _marks(
          china: isChineseUserAgent(agent),
          outdated: isOutdatedBrowser(agent, now),
          altered: isOdd(BrowserQuirk.userAgent),
        ),
      ),
      FingerprintItem(
        check: FingerprintCheck.automation,
        fit: browser.automated || isOdd(BrowserQuirk.automation)
            ? CheckVerdict.risk
            : CheckVerdict.good,
        value: null,
      ),
      FingerprintItem(
        check: FingerprintCheck.gpu,
        fit: gpu == null
            ? CheckVerdict.neutral
            : _virtualGpu.hasMatch(gpu)
            ? CheckVerdict.notice
            : CheckVerdict.good,
        value: gpu,
        marks: _marks(
          altered:
              isOdd(BrowserQuirk.gpu) ||
              (gpu?.contains(RegExp(isMacOS ? 'Direct3D' : 'Apple|Metal')) ??
                  false),
        ),
      ),
      FingerprintItem(
        check: FingerprintCheck.screen,
        fit: seen(browser.screen),
        value: browser.screen,
        marks: _marks(altered: isOdd(BrowserQuirk.screen)),
      ),
      FingerprintItem(
        check: FingerprintCheck.hardware,
        fit: seen(hardware.firstOrNull),
        value: hardware.isEmpty ? null : hardware.join(' · '),
        marks: _marks(
          altered: isOdd(BrowserQuirk.hardware) || browser.cores == 1,
        ),
      ),
      FingerprintItem(
        check: FingerprintCheck.canvas,
        fit: seen(browser.canvas),
        value: browser.canvas,
        marks: _marks(altered: isOdd(BrowserQuirk.canvas)),
      ),
      FingerprintItem(
        check: FingerprintCheck.audio,
        fit: seen(browser.audio),
        value: browser.audio,
        marks: _marks(altered: isOdd(BrowserQuirk.audio)),
      ),
      FingerprintItem(
        check: FingerprintCheck.fonts,
        fit: seen(browser.fonts),
        value: browser.fonts?.toString(),
        marks: _marks(
          china: browser.chinaFonts > 1,
          altered: browser.fonts != null && ownFonts == 0,
        ),
      ),
    ];
  }
}
