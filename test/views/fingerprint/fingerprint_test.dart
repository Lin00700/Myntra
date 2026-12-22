import 'dart:io';

import 'package:fl_clash/common/browser_fingerprint.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/exposure_probe.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/common/system_identity.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/fingerprint.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/views/fingerprint/fingerprint.dart';
import 'package:fl_clash/views/fingerprint/tiles.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_identity.dart';
import '../../helpers/test_app.dart';

const _exitIp = '203.0.113.8';
const _ownIp = '198.51.100.4';

class _Ips extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: _exitIp, countryCode: 'KR'),
    ),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _Leaks extends ExposureCheck {
  _Leaks(this.result);

  final Exposure? result;

  @override
  AsyncValue<Exposure?> build() => const AsyncData(null);

  @override
  Future<void> check() async => state = AsyncData(result);
}

class _Browser extends BrowserFingerprintCheck {
  _Browser({this.result, this.outcome = BrowserCheckOutcome.answered});

  final BrowserFingerprint? result;
  final BrowserCheckOutcome outcome;

  @override
  AsyncValue<BrowserFingerprint?> build() => const AsyncData(null);

  @override
  Future<BrowserCheckOutcome> check(
    BrowserCheckTexts texts, {
    Duration? timeout,
  }) async {
    state = AsyncData(result);
    return outcome;
  }
}

class _Proxies extends ProxiesAction {
  final picked = <String>[];

  @override
  void changeProxyDebounce(String groupName, String proxyName) =>
      picked.add(proxyName);
}

const _korea = FingerprintExpectation(
  countryCode: 'KR',
  timeZone: 'Asia/Seoul',
  countryTimeZones: ['Asia/Seoul'],
  language: 'ko-KR',
  offsetOf: _noClock,
);

Duration? _noClock(String zone, DateTime at) => null;

const _koreanMac = SystemIdentity(
  timeZone: 'Asia/Seoul',
  languages: ['ko-KR'],
  region: 'ko-KR',
  browsers: [chrome, safari],
  browserId: 'com.google.Chrome',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeIdentityHost host;
  late _Proxies proxies;

  setUp(() => host = FakeIdentityHost());

  Future<void> open(
    WidgetTester tester, {
    bool connected = true,
    bool hideIp = false,
    Size size = const Size(1200, 1600),
    Exposure? leaks,
    _Browser Function()? browser,
    IpType type = IpType.residential,
    FingerprintPersona? persona,
    List<String> nodes = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TestApp(
        locale: const Locale('en'),
        overrides: [
          isStartProvider.overrideWithValue(connected),
          systemVersionProvider.overrideWithValue('Version 99.0'),
          appSettingProvider.overrideWithBuild(
            (_, _) =>
                AppSettingProps(hideIp: hideIp, fingerprintPersona: persona),
          ),
          outboundIpProbeProvider.overrideWith(_Ips.new),
          ipQualityProvider(_exitIp).overrideWith(
            (_) => IpQuality(
              ip: _exitIp,
              source: IpQualitySource.values.first,
              type: type,
              organization: 'Example Telecom',
            ),
          ),
          ipLocationProvider(
            _exitIp,
          ).overrideWith((_) => (countryCode: 'KR', timeZone: 'Asia/Seoul')),
          icuProvider.overrideWithValue(null),
          if (connected && persona == null)
            fingerprintExpectationProvider.overrideWithValue(_korea),
          groupsProvider.overrideWithValue([
            Group(
              name: myntraGroup,
              type: GroupType.Selector,
              all: [
                for (final name in ['DIRECT', ...nodes])
                  Proxy(name: name, type: 'vless'),
              ],
            ),
          ]),
          selectedProxyNameProvider(
            myntraGroup,
          ).overrideWithValue(nodes.firstOrNull),
          proxiesActionProvider.overrideWith(() => proxies = _Proxies()),
          systemIdentityHostProvider.overrideWithValue(host),
          exposureCheckProvider.overrideWith(() => _Leaks(leaks)),
          browserFingerprintCheckProvider.overrideWith(browser ?? _Browser.new),
        ],
        child: const FingerprintView(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  AppLocalizations l() => currentAppLocalizations;

  Finder flag(String country, {Type inside = CheckTile}) => find.descendant(
    of: find.byType(inside),
    matching: find.byWidgetPredicate(
      (w) => w is CountryFlag && w.code == country,
    ),
  );

  /// Agrees to what the check says it reaches out to.
  Future<void> check(WidgetTester tester, Finder button) async {
    await tap(tester, button);
    await tap(tester, find.text(l().fingerprintRunCheck).last);
  }

  testWidgets('an exit in another country marks what does not fit it', (
    tester,
  ) async {
    await open(tester, type: IpType.hosting);

    expect(find.text(l().fingerprintNotice(4)), findsOneWidget);
    expect(find.text(_exitIp), findsOneWidget);
    expect(find.text('Example Telecom'), findsOneWidget);
    expect(find.text('Los Angeles'), findsOneWidget);
    expect(find.text('Seoul'), findsOneWidget);
    // What the language and the region would have to be.
    expect(flag('KR'), findsNWidgets(2));
    expect(flag('US'), findsNWidgets(2));
    expect(find.text(l().fingerprintMatch), findsOneWidget);
  });

  testWidgets('a tile tells the rest once pressed', (tester) async {
    await open(tester, type: IpType.hosting);
    expect(find.textContaining(l().fingerprintHostingTip), findsNothing);

    await tap(tester, find.text(l().ipTypeHosting));
    expect(find.textContaining(l().fingerprintHostingTip), findsOneWidget);
    await tap(tester, find.text(l().confirm));

    await tap(tester, find.text(l().fingerprintRegion));
    expect(find.textContaining(l().fingerprintRegionTip), findsOneWidget);
  });

  testWidgets('a computer that fits its exit has nothing to match', (
    tester,
  ) async {
    host.identity = _koreanMac;
    await open(tester);

    expect(find.text(l().fingerprintGood), findsOneWidget);
    expect(find.text(l().fingerprintMatch), findsNothing);
  });

  testWidgets('disconnected, the settings show and can still be changed', (
    tester,
  ) async {
    await open(tester, connected: false);

    expect(find.text(l().fingerprintOffline), findsOneWidget);
    expect(flag('KR'), findsNothing);
    expect(find.text('Los Angeles'), findsOneWidget);
    await tap(tester, find.text(l().fingerprintRunCheck).first);
    expect(find.textContaining('ipify.org'), findsNothing);

    await tap(tester, find.text(l().fingerprintDefaultBrowser));
    await tap(tester, find.text('Safari').last);
    expect(host.changes, ['browser Safari']);
  });

  testWidgets('what points to China is marked before anything is connected', (
    tester,
  ) async {
    host.identity = const SystemIdentity(
      timeZone: 'Asia/Shanghai',
      languages: ['en-US', 'zh-Hans-US'],
      region: 'en-US',
      browsers: [(id: 'com.360.browser', name: '360')],
      browserId: 'com.360.browser',
      salesCountry: 'CN',
    );
    await open(tester, connected: false);

    expect(find.text(l().fingerprintNotice(4)), findsOneWidget);
    expect(find.text(l().fingerprintOffline), findsOneWidget);
    await tap(tester, find.text(l().fingerprintChineseModel));
    expect(find.textContaining(l().fingerprintChineseModelTip), findsOneWidget);
  });

  testWidgets('a mark on what already fits leaves nothing to match', (
    tester,
  ) async {
    host.identity = SystemIdentity(
      timeZone: _koreanMac.timeZone,
      languages: [..._koreanMac.languages, 'zh-Hans-KR'],
      region: _koreanMac.region,
      browsers: _koreanMac.browsers,
      browserId: _koreanMac.browserId,
    );
    await open(tester);

    expect(find.text(l().fingerprintNotice(1)), findsOneWidget);
    expect(find.text(l().fingerprintMatched), findsOneWidget);
  });

  testWidgets('matching the exit changes both settings once agreed to', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text(l().fingerprintMatch));
    for (final change in [
      '${l().fingerprintTimeZone}: Seoul',
      '${l().language} + ${l().fingerprintRegion}: ko-KR',
    ]) {
      expect(find.textContaining(change), findsOneWidget);
    }
    await tap(tester, find.text(l().cancel));
    expect(host.changes, isEmpty);

    await tap(tester, find.text(l().fingerprintMatch));
    await tap(tester, find.text(l().confirm));
    expect(host.changes, ['time zone Asia/Seoul', 'language ko-KR']);
    expect(find.text(l().fingerprintGood), findsOneWidget);
  });

  testWidgets('a persona sets the computer up, then asks for its node', (
    tester,
  ) async {
    await open(
      tester,
      persona: FingerprintPersona.usEast,
      nodes: ['Seoul 01', 'Backbone', '🇯🇵 01', 'Japan 02'],
    );
    expect(flag('KR', inside: Wrap), findsOneWidget);
    expect(flag('US', inside: Wrap), findsOneWidget);

    await tap(tester, find.text(l().fingerprintPersonaTokyo));
    expect(flag('JP', inside: Wrap), findsOneWidget);
    await tap(tester, find.text(l().fingerprintMatch));
    await tap(tester, find.text(l().confirm));
    expect(host.changes, ['time zone Asia/Tokyo', 'language ja-JP']);

    expect(find.text(l().fingerprintPickNode), findsOneWidget);
    expect(find.text('DIRECT'), findsNothing);
    double top(String node) => tester.getTopLeft(find.text(node)).dy;
    expect(top('Japan 02'), lessThan(top('Backbone')));
    expect(top('🇯🇵 01'), lessThan(top('Backbone')));
    await tap(tester, find.text('Japan 02'));
    expect(proxies.picked, ['Japan 02']);
  });

  testWidgets('five presses in a row on any portrait find the hidden one', (
    tester,
  ) async {
    await open(tester);
    final hidden = find.text(l().fingerprintPersonaBeijing);
    final seoul = find.text(l().fingerprintPersonaSeoul);
    Future<void> press(int times) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(seoul);
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await press(4);
    await tester.pump(const Duration(seconds: 2));
    await press(2);
    await tester.tap(find.text(l().fingerprintPersonaTokyo));
    await press(4);
    expect(hidden, findsNothing);

    await press(1);
    await tester.pumpAndSettle();
    expect(hidden, findsOneWidget);
    expect(flag('CN', inside: PersonaTile), findsOneWidget);
    await tap(tester, seoul);
    expect(hidden, findsOneWidget);
  });

  testWidgets('a persona needs no connection', (tester) async {
    await open(tester, connected: false);
    expect(find.text(l().fingerprintOffline), findsOneWidget);

    await tap(tester, find.text(l().fingerprintPersonaSeoul));
    await tap(tester, find.text(l().fingerprintMatch));
    await tap(tester, find.text(l().confirm));

    expect(host.changes, ['time zone Asia/Seoul', 'language ko-KR']);
    expect(find.text(l().fingerprintMatched), findsOneWidget);
  });

  testWidgets('turning down the time zone leaves the language alone', (
    tester,
  ) async {
    host.answer = SystemChange.declined;
    await open(tester);

    await tap(tester, find.text(l().fingerprintMatch));
    await tap(tester, find.text(l().confirm));

    expect(host.changes, ['time zone Asia/Seoul']);
    expect(find.text(l().fingerprintUnchanged), findsOneWidget);
    expect(find.text(l().fingerprintNotice(3)), findsOneWidget);
  });

  testWidgets('a change that fails says so and frees the button', (
    tester,
  ) async {
    host.failure = const ProcessException('systemsetup', [], 'no');
    await open(tester);

    await tap(tester, find.text(l().fingerprintMatch));
    await tap(tester, find.text(l().confirm));

    expect(host.changes, ['time zone Asia/Seoul']);
    expect(find.text(l().fingerprintMatch), findsOneWidget);
    expect(find.text(l().fingerprintChangeFailed), findsOneWidget);
  });

  testWidgets('the time zones of the exit come first', (tester) async {
    await open(tester);

    await tap(tester, find.text(l().fingerprintTimeZone));
    expect(find.text(l().fingerprintCurrent), findsOneWidget);
    expect(find.text(l().fingerprintSuggested), findsOneWidget);
    await tap(tester, find.text('Asia/Seoul'));

    expect(host.changes, ['time zone Asia/Seoul']);
  });

  testWidgets('a language is changed only after a word about signing out', (
    tester,
  ) async {
    await open(tester);

    await tap(tester, find.text(l().language));
    await tap(tester, find.text('ko-KR'));
    expect(find.text(l().fingerprintLanguageMessage('ko-KR')), findsOneWidget);
    expect(host.changes, isEmpty);
    await tap(tester, find.text(l().confirm));

    expect(host.changes, ['language ko-KR']);
  });

  testWidgets('a leak is called out ahead of what does not fit', (
    tester,
  ) async {
    await open(
      tester,
      leaks: const Exposure(
        v4: (direct: _ownIp, proxied: _exitIp),
        v6: (direct: null, proxied: null),
      ),
    );

    await tap(tester, find.text(l().fingerprintRunCheck).first);
    expect(find.textContaining('ipify.org'), findsOneWidget);
    await tap(tester, find.text(l().cancel));
    expect(find.text(l().fingerprintRisk(1)), findsNothing);

    await check(tester, find.text(l().fingerprintRunCheck).first);
    expect(find.text(l().fingerprintRisk(1)), findsOneWidget);
    await tap(tester, find.text(_ownIp));
    expect(find.textContaining(l().fingerprintDirectTip), findsOneWidget);
    await tap(tester, find.text(l().confirm));

    await tap(tester, find.byTooltip(l().fingerprintCheckAgain));
    expect(find.textContaining('ipify.org'), findsNothing);
  });

  testWidgets('no address shows once addresses are hidden', (tester) async {
    await open(
      tester,
      hideIp: true,
      leaks: const Exposure(
        v4: (direct: _ownIp, proxied: _exitIp),
        v6: (direct: '2001:db8::4', proxied: null),
        resolver: '198.51.100.53',
        resolverCountry: 'US',
      ),
      browser: () => _Browser(
        result: const BrowserFingerprint(v4: _exitIp, webRtc: [_ownIp]),
      ),
    );
    await check(tester, find.text(l().fingerprintRunCheck).first);
    await check(tester, find.text(l().fingerprintRunCheck));

    expect(find.textContaining('198.51.100.'), findsNothing);
    expect(find.textContaining(_exitIp), findsNothing);
    expect(find.textContaining('2001:db8'), findsNothing);

    await tap(tester, find.text(l().fingerprintWebRtc));
    expect(find.textContaining(l().fingerprintWebRtcTip), findsOneWidget);
    expect(find.textContaining(_ownIp), findsNothing);
  });

  testWidgets('a browser that sends nothing back is reported', (tester) async {
    await open(
      tester,
      browser: () => _Browser(outcome: BrowserCheckOutcome.unanswered),
    );

    await check(tester, find.text(l().fingerprintRunCheck).last);

    expect(find.text(l().fingerprintBrowserNoAnswer), findsOneWidget);
  });

  testWidgets('coming back from the system settings reads them again', (
    tester,
  ) async {
    await open(tester);
    host.identity = _koreanMac;

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();

    expect(find.text(l().fingerprintGood), findsOneWidget);
  });

  testWidgets('every width fits the rows', (tester) async {
    for (final width in [360.0, 860.0, 1600.0]) {
      await open(tester, size: Size(width, 900), type: IpType.hosting);
      expect(tester.takeException(), isNull, reason: '$width');
    }
  });
}
