import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mintyx.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/concord_service.dart';
import 'package:fl_clash/core/desktop/lifecycle.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_exits.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/views/home.dart';
import 'package:fl_clash/views/home_dock.dart';
import 'package:fl_clash/views/home_map.dart';
import 'package:fl_clash/views/home_servers.dart';
import 'package:fl_clash/views/home_tips.dart';
import 'package:fl_clash/views/server_quota.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../core/desktop/fake_concord_helper.dart';
import '../core/desktop/fakes.dart';
import '../helpers/fake_panel.dart';
import '../helpers/glyph_finders.dart';
import '../helpers/test_app.dart';

const _profile = Profile(id: 1, autoUpdateDuration: Duration.zero);

const _servers = Group(
  name: myntraGroup,
  type: GroupType.Selector,
  now: 'Tokyo',
  hidden: false,
  all: [
    Proxy(name: 'Tokyo', type: 'Naive'),
    Proxy(name: 'Osaka', type: 'Naive'),
    Proxy(name: 'REJECT', type: 'Reject'),
  ],
);

const _global = Group(
  name: 'GLOBAL',
  type: GroupType.Selector,
  hidden: true,
  all: [
    Proxy(name: 'Tokyo', type: 'Naive'),
    Proxy(name: 'Tokyo hy2', type: 'Hysteria2'),
  ],
);

class _MockCore extends Mock implements CoreHandlerInterface {}

class _Ips extends OutboundIpProbe {
  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: '203.0.113.8', countryCode: 'JP'),
    ),
  });

  @override
  void watch(String target) {}

  @override
  void unwatch(String target) {}
}

class _Ip extends _Ips {
  _Ip(this.ip);

  final String ip;

  @override
  RoutedProbeState<String, IpInfo> build() => RoutedProbeState({
    routedOutbound: ProbeEntry(
      phase: ProbePhase.fresh,
      value: IpInfo(ip: ip, countryCode: 'JP'),
    ),
  });
}

class _NoIp extends _Ips {
  _NoIp(this.phase);

  final ProbePhase phase;

  @override
  RoutedProbeState<String, IpInfo> build() =>
      RoutedProbeState({routedOutbound: ProbeEntry(phase: phase)});
}

class _Exits extends NodeExits {
  _Exits(this._seen);

  final Map<String, NodeExit> _seen;

  @override
  Map<String, NodeExit> build() => _seen;

  @override
  void lookUp(List<String> nodes) {}
}

class _RecordingCommonAction extends CommonAction {
  var toggles = 0;
  var directs = 0;

  @override
  void toggleRunning() => toggles++;

  @override
  void allowDirect() => directs++;

  final stricts = <bool>[];

  @override
  Future<void> setStrictMode(bool on) async => stricts.add(on);
}

class _RecordingProxiesAction extends ProxiesAction {
  final picks = <(String, String)>[];

  @override
  void changeProxyDebounce(String groupName, String proxyName) =>
      picks.add((groupName, proxyName));
}

Widget _app({
  required CoreHandlerInterface core,
  bool running = true,
  List<Profile> profiles = const [_profile],
  List<Group> groups = const [_servers],
  AppSettingProps settings = _seenTips,
  OutboundIpProbe Function() ips = _Ips.new,
  List<Override> extra = const [],
}) {
  return TestApp(
    locale: const Locale('en'),
    overrides: [
      isStartProvider.overrideWithValue(running),
      profilesProvider.overrideWithValue(profiles),
      currentProfileIdProvider.overrideWithBuild((_, _) => _profile.id),
      coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      outboundIpProbeProvider.overrideWith(ips),
      groupsProvider.overrideWithValue(groups),
      _settings(settings),
      ...extra,
    ],
    child: const HomeView(),
  );
}

/// The button that reads as [label], which only its tooltip spells out.
Finder _button(String label) => find.bySemanticsLabel(label);

/// The badge over the route, by the state it opens with.
Finder _state(String title) => find.byWidgetPredicate(
  (widget) =>
      widget is Semantics &&
      widget.properties.liveRegion == true &&
      widget.properties.label?.split('\n').first == title,
);

Finder _flag(String place) => find.widgetWithText(ServerFlag, place);

bool _selected(WidgetTester tester, String place) => tester
    .widget<PressSurface>(
      find.descendant(of: _flag(place), matching: find.byType(PressSurface)),
    )
    .selected;

Future<void> _openDetails(WidgetTester tester) async {
  await tester.tap(find.byGlyph(AppGlyphs.info));
  await tester.pumpAndSettle();
}

void _useView(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Override _settings(AppSettingProps settings) =>
    appSettingProvider.overrideWithBuild((_, _) => settings);

const _seenTips = AppSettingProps(
  acceptedDisclaimerVersion: disclaimerVersion,
  homeTipsShown: true,
);

void _useTallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockCore core;

  setUp(() {
    core = _MockCore();
    final locate = locateDevice;
    locateDevice = () => (latitude: 35, longitude: -119);
    addTearDown(() => locateDevice = locate);
    // The route flows for as long as it is connected, so nothing settles.
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
  });

  tearDown(
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .clearAccessibilityFeaturesTestValue,
  );

  void guard(GuardStatus status) {
    when(() => core.getGuardStatus()).thenAnswer((_) async => status);
  }

  testWidgets('a protected connection reads as locked, and its details name '
      'its exit, its node and its UDP carrier', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected, udp: 'Tokyo hy2'));
    await tester.pumpWidget(
      _app(core: core, groups: const [_servers, _global]),
    );
    await tester.pump();
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(_state(l10n.guardProtected), findsOneWidget);
    expect(find.byGlyph(AppGlyphs.lock), findsOneWidget);
    expect(_button(l10n.disconnect), findsOneWidget);
    expect(find.text(l10n.guardProtected), findsNothing);
    expect(find.text(l10n.exitAddress('203.0.113.8 · JP')), findsNothing);

    await _openDetails(tester);
    expect(find.text(l10n.guardProtected), findsOneWidget);
    expect(find.text(l10n.exitAddress('203.0.113.8 · JP')), findsOneWidget);
    expect(find.text(l10n.currentNode('Tokyo')), findsOneWidget);
    expect(find.text(l10n.udpVia('Tokyo hy2')), findsOneWidget);
    expect(find.text(l10n.udpPairHint), findsNothing);
  });

  testWidgets('connected, the card shows the exit address, copied by a press, '
      'and what the place carries over all its protocols', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(
      _app(
        core: core,
        groups: [
          _servers.copyWith(
            all: const [
              Proxy(name: 'Tokyo', type: 'Naive', server: 'tyo'),
              Proxy(name: 'Tokyo hy2', type: 'Hysteria2', server: 'tyo'),
              Proxy(name: 'Osaka', type: 'Naive', server: 'osa'),
            ],
          ),
        ],
        extra: [
          nodeSpeedsProvider.overrideWithBuild(
            (_, _) => const {
              'Tokyo': Traffic(up: 1024, down: 1048576),
              'Tokyo hy2': Traffic(up: 512, down: 1048576),
              'Osaka': Traffic(down: 4096),
            },
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('2 MB/s'), findsOneWidget);
    expect(find.text('1.5 KB/s'), findsOneWidget);
    await tester.tap(find.text('203.0.113.8'));
    await tester.pumpAndSettle();
    expect(copied, '203.0.113.8');
  });

  testWidgets('disconnected, the card shows neither exit nor speed', (
    tester,
  ) async {
    _useTallView(tester);
    await tester.pumpWidget(_app(core: core, running: false));
    await tester.pump();

    expect(find.text('203.0.113.8'), findsNothing);
    expect(find.textContaining('/s'), findsNothing);
  });

  group('the map', () {
    const chained = Group(
      name: myntraGroup,
      type: GroupType.Selector,
      now: 'BWH ATT66',
      hidden: false,
      all: [
        Proxy(name: 'BWH ATT66', type: 'Naive', server: '192.0.2.1'),
        Proxy(name: 'BWH Direct', type: 'Naive', server: '192.0.2.1'),
        Proxy(name: 'Tokyo', type: 'Naive', server: '192.0.2.2'),
        Proxy(name: 'Cabo A', type: 'Naive', server: '192.0.2.3'),
        Proxy(name: 'Cabo B', type: 'Naive', server: '192.0.2.4'),
      ],
    );
    final exits = nodeExitsProvider.overrideWith(
      () => _Exits(const {
        'BWH ATT66': NodeExit(country: 'JP', relayed: true),
        'BWH Direct': NodeExit(country: 'US'),
        'Cabo A': NodeExit(country: 'MX'),
        'Cabo B': NodeExit(country: 'MX'),
      }),
    );

    Finder onMap(Finder matching) =>
        find.descendant(of: find.byType(HomeMap), matching: matching);

    testWidgets('names every hop of a chain and flags the other countries', (
      tester,
    ) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      final proxies = _RecordingProxiesAction();
      await tester.pumpWidget(
        _app(
          core: core,
          groups: const [chained],
          extra: [exits, proxiesActionProvider.overrideWith(() => proxies)],
        ),
      );
      await tester.pump();

      final here = tester.getCenter(onMap(find.byGlyph(AppGlyphs.devices)));
      final host = tester.getCenter(onMap(find.text('BWH')));
      final exit = tester.getCenter(onMap(find.text('ATT66')));
      expect((host - here).distance, greaterThan(100));
      expect((exit - host).distance, greaterThan(100));
      final flags = tester
          .widgetList<RoundFlag>(onMap(find.byType(RoundFlag)))
          .map((flag) => flag.country);
      expect(flags, unorderedEquals(['US', 'JP', 'MX']));

      await tester.tap(_button('Cabo A\nCabo B'));
      await tester.pumpAndSettle();
      final items = tester.widget<PopupMenu>(find.byType(PopupMenu)).items;
      expect(items.map((item) => item.label), ['Cabo A', 'Cabo B']);
      await tester.tap(find.text('Cabo B').last);
      await tester.pumpAndSettle();
      expect(proxies.picks, [(myntraGroup, 'Cabo B')]);
    });

    testWidgets('flows while connected and holds still otherwise', (
      tester,
    ) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      for (final (running, still, flows) in [
        (true, false, true),
        (true, true, false),
        (false, false, false),
      ]) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: still);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _app(core: core, running: running, groups: const [chained]),
        );
        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        // Passes time without a frame, so what asks for one shows.
        await tester.binding.delayed(const Duration(milliseconds: 40));
        expect(
          tester.binding.hasScheduledFrame,
          flows,
          reason: 'running $running, still $still',
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  testWidgets('a narrow card shows an IPv4 exit and a two-word name whole, and '
      'cuts an IPv6 exit rather than shrink it', (tester) async {
    guard(const GuardStatus(state: GuardState.protected));
    const name = 'VULTR ATT66';
    bool cut(String text) => tester
        .renderObject<RenderParagraph>(
          find.descendant(
            of: find.descendant(
              of: find.byType(HomeDock),
              matching: find.text(text),
            ),
            matching: find.byType(RichText),
          ),
        )
        .didExceedMaxLines;

    for (final width in [380.0, 660.0]) {
      _useView(tester, Size(width, 800));
      for (final ip in ['255.255.255.255', '2001:db8:1234:5678::9abc']) {
        await tester.pumpWidget(
          _app(
            core: core,
            ips: () => _Ip(ip),
            groups: [
              _servers.copyWith(
                now: name,
                all: const [Proxy(name: name, type: 'Naive')],
              ),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(cut(ip), ip.contains(':'), reason: '$ip at $width');
        expect(cut(name), isFalse, reason: 'name at $width');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('an exit address the lookup could not get says so', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(core: core, ips: () => _NoIp(ProbePhase.failed)),
    );
    await tester.pump();
    await tester.pump();

    await _openDetails(tester);
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.exitUnavailable), findsOneWidget);
    expect(find.text(l10n.exitChecking), findsNothing);
  });

  testWidgets('an exit address still being looked up reads as checking', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(core: core, ips: () => _NoIp(ProbePhase.probing)),
    );
    await tester.pump();
    await tester.pump();

    // The spinner beside the address keeps turning.
    await tester.tap(find.byGlyph(AppGlyphs.info));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.exitChecking), findsOneWidget);
    expect(find.text(l10n.exitUnavailable), findsNothing);
  });

  testWidgets('a server with no hy2 node says its UDP is blocked', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(_app(core: core));
    await tester.pump();
    await tester.pump();

    await _openDetails(tester);
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.udpBlocked), findsOneWidget);
    expect(find.text(l10n.udpPairHint), findsOneWidget);
  });

  testWidgets('the saved pick is the place the card names', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected, udp: 'Osaka hy2'));
    await tester.pumpWidget(
      _app(
        core: core,
        profiles: [
          _profile.copyWith(selectedMap: const {myntraGroup: 'Osaka'}),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.descendant(of: find.byType(HomeDock), matching: find.text('Osaka')),
      findsOneWidget,
    );
    await _openDetails(tester);
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.currentNode('Osaka')), findsOneWidget);
    expect(find.text(l10n.udpVia('Osaka hy2')), findsOneWidget);
  });

  testWidgets('a group left with only REJECT names no node', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(
        core: core,
        groups: const [
          Group(
            name: myntraGroup,
            type: GroupType.Selector,
            now: 'REJECT',
            hidden: false,
            all: [Proxy(name: 'REJECT', type: 'Reject')],
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('REJECT'), findsNothing);
    expect(find.byType(ServerFlag), findsNothing);
  });

  testWidgets('a failed kill switch reads as a failure', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.exposed, message: 'wfp'));
    await tester.pumpWidget(
      _app(
        core: core,
        extra: [
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.authorized,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.guardExposed), findsOneWidget);
    expect(find.byGlyph(AppGlyphs.warning), findsOneWidget);
    expect(_button(l10n.reauthorizeCore), findsNothing);
    expect(_button(l10n.disconnect), findsOneWidget);
    await _openDetails(tester);
    expect(find.text('wfp'), findsOneWidget);
  });

  testWidgets('a Core without administrator rights offers to authorize it '
      'again instead of showing the raw error', (tester) async {
    _useTallView(tester);
    guard(
      const GuardStatus(
        state: GuardState.exposed,
        message: 'pfctl: /dev/pf: Permission denied',
      ),
    );
    final setup = _RecordingSetupAction();
    final common = _RecordingCommonAction();
    await tester.pumpWidget(
      _app(
        core: core,
        extra: [
          setupActionProvider.overrideWith(() => setup),
          commonActionProvider.overrideWith(() => common),
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.unauthorized,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.coreNotAuthorized), findsOneWidget);
    expect(find.text('pfctl: /dev/pf: Permission denied'), findsNothing);

    await tester.tap(find.widgetWithGlyph(PowerButton, AppGlyphs.wrench));
    expect(setup.reauthorizations, 1);
    expect(common.toggles, 0);
    await tester.tap(_button(l10n.disconnect));
    expect(common.toggles, 1);
  });

  testWidgets('a Core no password can authorize says what to change and '
      'offers no retry', (tester) async {
    _useTallView(tester);
    guard(
      const GuardStatus(
        state: GuardState.exposed,
        message: 'pfctl: /dev/pf: Permission denied',
      ),
    );
    await tester.pumpWidget(
      _app(
        core: core,
        extra: [
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.notAdmin,
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.coreNeedsAdminAccount), findsOneWidget);
    expect(find.text(l10n.coreNotAuthorized), findsNothing);
    expect(_button(l10n.reauthorizeCore), findsNothing);
    expect(find.text('pfctl: /dev/pf: Permission denied'), findsNothing);
  });

  testWidgets('safe mode leaves the raw error and offers no authorization', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.exposed, message: 'wfp'));
    await tester.pumpWidget(
      _app(core: core, extra: [safeModeProvider.overrideWithValue(true)]),
    );
    await tester.pump();
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.coreNotAuthorized), findsNothing);
    expect(_button(l10n.reauthorizeCore), findsNothing);
    await _openDetails(tester);
    expect(find.text('wfp'), findsOneWidget);
  });

  testWidgets('stopped, the button connects and asks the core nothing', (
    tester,
  ) async {
    _useTallView(tester);
    final common = _RecordingCommonAction();
    await tester.pumpWidget(
      _app(
        core: core,
        running: false,
        extra: [commonActionProvider.overrideWith(() => common)],
      ),
    );
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(_state(l10n.guardOff), findsOneWidget);
    expect(find.byGlyph(AppGlyphs.lockOpen), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    verifyNever(() => core.getGuardStatus());

    await tester.tap(_button(l10n.connect));
    expect(common.toggles, 1);
    await _openDetails(tester);
    expect(find.text(l10n.udpBlocked), findsNothing);
    expect(find.text(l10n.currentNode('Tokyo')), findsNothing);
  });

  testWidgets('Concord shows a running listener even without a profile', (
    tester,
  ) async {
    _useTallView(tester);
    final common = _RecordingCommonAction();
    final concord = CoreController.concord('concord');
    addTearDown(concord.close);
    await tester.pumpWidget(
      _app(
        core: concord,
        profiles: const [],
        extra: [commonActionProvider.overrideWith(() => common)],
      ),
    );
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(_state(l10n.connected), findsOneWidget);
    expect(_state(l10n.guardOff), findsNothing);
    expect(_state(l10n.guardProtected), findsNothing);
    expect(find.text(l10n.localProxyUnprotectedDesc), findsOneWidget);
    await tester.tap(_button(l10n.disconnect));
    expect(common.toggles, 1);
    await _openDetails(tester);
    expect(find.text(l10n.exitAddress('203.0.113.8 · JP')), findsOneWidget);
  });

  testWidgets('Concord shows the block its Helper keeps', (tester) async {
    _useTallView(tester);
    final transport = FakeDesktopCoreTransport.connected();
    final concord = ConcordService.test(
      DesktopCoreLifecycle(
        transport: transport,
        launcherResolver: MutableLauncherResolver(
          FakeLauncher(owner: CoreProcessOwner.helper, pid: 1),
        ),
      ),
      transport,
      guard: (FakeConcordHelper()..state = 'protected').client,
    );
    addTearDown(concord.close);
    await tester.pumpWidget(_app(core: concord));
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 10));
    }

    final l10n = currentAppLocalizations;
    expect(_state(l10n.guardProtected), findsOneWidget);
    expect(_state(l10n.connected), findsNothing);
  });

  testWidgets('Direct mode shows as Global, the way both Cores route it', (
    tester,
  ) async {
    final concord = CoreController.concord('concord');
    addTearDown(concord.close);
    await tester.pumpWidget(
      _app(
        core: concord,
        extra: [
          patchClashConfigProvider.overrideWithBuild(
            (_, _) => defaultClashConfig.copyWith(mode: Mode.direct),
          ),
        ],
      ),
    );
    final control = tester.widget<SkySegmented<Mode>>(
      find.byType(SkySegmented<Mode>),
    );
    expect(control.selected, Mode.global);
    expect(control.values, [Mode.global, Mode.rule]);
  });

  group('stopped once started up', () {
    Future<_RecordingCommonAction> pumpStopped(
      WidgetTester tester, {
      AppSettingProps settings = _seenTips,
      List<Override> extra = const [],
    }) async {
      _useTallView(tester);
      final common = _RecordingCommonAction();
      await tester.pumpWidget(
        _app(
          core: core,
          running: false,
          settings: settings,
          extra: [
            commonActionProvider.overrideWith(() => common),
            initProvider.overrideWithBuild((_, _) => true),
            ...extra,
          ],
        ),
      );
      await tester.pump();
      return common;
    }

    testWidgets('with no pause, the card warns that traffic may leave '
        'outside the tunnel', (tester) async {
      final common = await pumpStopped(
        tester,
        extra: [
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.authorized,
          ),
        ],
      );

      final l10n = currentAppLocalizations;
      expect(
        _button('${l10n.guardOff}\n${l10n.guardOffUnprotectedDesc}'),
        findsOneWidget,
      );
      expect(
        tester.widget<GlyphIcon>(find.byGlyph(AppGlyphs.lockOpen)).color,
        SkyColors.of(tester.element(find.byType(HomeDock))).danger,
      );
      expect(_button(l10n.reauthorizeCore), findsNothing);
      await tester.tap(_button(l10n.connect));
      expect(common.toggles, 1);
    });

    testWidgets('with no pause and a Core without administrator rights, the '
        'card offers to authorize it again', (tester) async {
      final setup = _RecordingSetupAction();
      await pumpStopped(
        tester,
        extra: [
          setupActionProvider.overrideWith(() => setup),
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.unauthorized,
          ),
        ],
      );

      final l10n = currentAppLocalizations;
      expect(find.text(l10n.coreNotAuthorized), findsOneWidget);
      expect(_button(l10n.connect), findsOneWidget);
      await tester.tap(_button(l10n.reauthorizeCore));
      expect(setup.reauthorizations, 1);
    });

    testWidgets('a pause the user chose raises no warning', (tester) async {
      await pumpStopped(
        tester,
        settings: _seenTips.copyWith(protectionPaused: true),
        extra: [
          authorizedTunEnableProvider.overrideWithBuild(
            (_, _) => TunAuthorizationState.unauthorized,
          ),
        ],
      );

      final l10n = currentAppLocalizations;
      expect(find.text(l10n.protectionPaused), findsOneWidget);
      expect(find.text(l10n.coreNotAuthorized), findsNothing);
      expect(_button(l10n.reauthorizeCore), findsNothing);
    });
  });

  group('strict mode', () {
    Future<_RecordingCommonAction> pumpStopped(
      WidgetTester tester,
      GuardState state, {
      bool opened = false,
      List<Override> extra = const [],
    }) async {
      _useTallView(tester);
      final common = _RecordingCommonAction();
      await tester.pumpWidget(
        _app(
          core: core,
          running: false,
          extra: [
            commonActionProvider.overrideWith(() => common),
            strictHoldsProvider.overrideWithValue(true),
            strictOpenedProvider.overrideWithValue(opened),
            coreGuardStateProvider.overrideWithBuild((_, _) => state),
            ...extra,
          ],
        ),
      );
      await tester.pump();
      return common;
    }

    testWidgets('held, the card offers to let traffic out besides connecting', (
      tester,
    ) async {
      final common = await pumpStopped(tester, GuardState.blocked);

      final l10n = currentAppLocalizations;
      expect(find.text(l10n.guardHeld), findsOneWidget);
      await tester.tap(_button(l10n.allowDirect));
      await tester.tap(_button(l10n.connect));
      expect(common.directs, 1);
      expect(common.toggles, 1);
    });

    testWidgets('opened by an administrator, the card says until when', (
      tester,
    ) async {
      await pumpStopped(tester, GuardState.off, opened: true);

      final l10n = currentAppLocalizations;
      expect(find.text(l10n.guardAllowedUntilRestart), findsOneWidget);
      expect(_button(l10n.allowDirect), findsNothing);
    });

    testWidgets('a block the unprivileged Core cannot hold offers to '
        'authorize it again', (tester) async {
      for (final (authorization, offered) in [
        (TunAuthorizationState.unauthorized, 1),
        (TunAuthorizationState.authorized, 0),
      ]) {
        final setup = _RecordingSetupAction();
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpStopped(
          tester,
          GuardState.exposed,
          extra: [
            setupActionProvider.overrideWith(() => setup),
            authorizedTunEnableProvider.overrideWithBuild(
              (_, _) => authorization,
            ),
          ],
        );

        final l10n = currentAppLocalizations;
        expect(_state(l10n.guardExposed), findsOneWidget);
        expect(
          find.text(l10n.coreNotAuthorized),
          findsNWidgets(offered),
          reason: '$authorization',
        );
        final retry = _button(l10n.reauthorizeCore);
        expect(retry, findsNWidgets(offered), reason: '$authorization');
        if (offered > 0) await tester.tap(retry);
        expect(setup.reauthorizations, offered, reason: '$authorization');
      }
    });
  });

  testWidgets('changing selection rebuilds only the two affected flags', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    const manyServers = Group(
      name: myntraGroup,
      type: GroupType.Selector,
      now: 'Tokyo',
      hidden: false,
      all: [
        Proxy(name: 'Tokyo', type: 'Naive'),
        Proxy(name: 'Osaka', type: 'Naive'),
        Proxy(name: 'Seoul', type: 'Naive'),
        Proxy(name: 'Singapore', type: 'Naive'),
      ],
    );
    final profiles = _MutableProfiles([
      _profile.copyWith(selectedMap: const {myntraGroup: 'Tokyo'}),
    ]);
    final container = ProviderContainer(
      overrides: [
        isStartProvider.overrideWithValue(true),
        profilesProvider.overrideWith(() => profiles),
        currentProfileIdProvider.overrideWithBuild((_, _) => _profile.id),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        outboundIpProbeProvider.overrideWith(_Ips.new),
        groupsProvider.overrideWithValue(const [manyServers]),
        _settings(_seenTips),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(locale: Locale('en'), child: HomeView()),
      ),
    );
    await tester.pump();

    var listRebuilds = 0;
    final rebuiltFlags = <String>[];
    debugOnRebuildDirtyWidget = (element, _) {
      final widget = element.widget;
      if (widget is ServerFlags) {
        listRebuilds++;
      } else if (widget is ServerFlag) {
        rebuiltFlags.add(widget.place.label);
      }
    };
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    profiles.setProfiles([
      _profile.copyWith(selectedMap: const {myntraGroup: 'Osaka'}),
    ]);
    await tester.pump();
    debugOnRebuildDirtyWidget = null;

    expect(listRebuilds, 0);
    expect(rebuiltFlags, unorderedEquals(['Tokyo', 'Osaka']));
  });

  testWidgets('lists the servers without the built-in outbounds', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    final proxies = _RecordingProxiesAction();
    await tester.pumpWidget(
      _app(
        core: core,
        extra: [proxiesActionProvider.overrideWith(() => proxies)],
      ),
    );
    await tester.pump();

    expect(_flag('Tokyo'), findsOneWidget);
    expect(_flag('Osaka'), findsOneWidget);
    expect(find.text('REJECT'), findsNothing);

    await tester.tap(_flag('Osaka'));
    await tester.pumpAndSettle();
    expect(proxies.picks, [(myntraGroup, 'Osaka')]);
    expect(find.byType(PopupMenu), findsNothing);
  });

  testWidgets('checks the saved pick, though the shown groups drop the '
      "Core's", (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(
        core: core,
        profiles: [
          _profile.copyWith(selectedMap: const {myntraGroup: 'Osaka'}),
        ],
      ),
    );
    await tester.pump();

    expect(_selected(tester, 'Osaka'), isTrue);
    expect(_selected(tester, 'Tokyo'), isFalse);
  });

  testWidgets("with nothing saved, the Core's own pick is checked", (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(_app(core: core));
    await tester.pump();

    expect(_selected(tester, 'Tokyo'), isTrue);
  });

  testWidgets('a place shows the flag its name or its exit gives away, and a '
      'globe before either does', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(
        core: core,
        groups: [
          _servers.copyWith(
            all: const [
              Proxy(name: 'Tokyo', type: 'Naive'),
              Proxy(name: 'BWH', type: 'Naive'),
              Proxy(name: 'Lab', type: 'Socks5'),
            ],
          ),
        ],
        extra: [
          nodeExitsProvider.overrideWith(
            () => _Exits(const {
              'BWH': NodeExit(country: 'US'),
              'Tokyo': NodeExit(country: 'SG'),
            }),
          ),
        ],
      ),
    );
    await tester.pump();

    String? countryOf(String place) => tester
        .widgetList<RoundFlag>(
          find.descendant(of: _flag(place), matching: find.byType(RoundFlag)),
        )
        .firstOrNull
        ?.country;
    expect(countryOf('Tokyo'), 'JP');
    expect(countryOf('BWH'), 'US');
    expect(countryOf('Lab'), isNull);
    expect(
      find.descendant(
        of: _flag('Lab'),
        matching: find.byGlyph(AppGlyphs.proxies),
      ),
      findsOneWidget,
    );
  });

  group('a place reached over several protocols', () {
    const places = Group(
      name: myntraGroup,
      type: GroupType.Selector,
      now: 'RBWH ATT66',
      hidden: false,
      all: [
        Proxy(name: 'RBWH ATT66', type: 'Vless', reality: true, server: 'bwh'),
        Proxy(name: 'HBWH ATT66', type: 'Hysteria2', server: 'bwh'),
        Proxy(name: 'NBWH ATT66', type: 'Naive', server: 'bwh'),
        Proxy(name: 'HGCP ATT66', type: 'Hysteria2', server: 'gcp'),
        Proxy(name: 'RGCP ATT66', type: 'Vless', reality: true, server: 'gcp'),
      ],
    );

    testWidgets('is one flag, whose tap offers them with the one in use '
        'checked', (tester) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      final proxies = _RecordingProxiesAction();
      await tester.pumpWidget(
        _app(
          core: core,
          groups: const [places],
          extra: [proxiesActionProvider.overrideWith(() => proxies)],
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byType(ServerFlag), findsNWidgets(2));

      await tester.tap(_flag('BWH ATT66'));
      await tester.pumpAndSettle();
      final items = tester.widget<PopupMenu>(find.byType(PopupMenu)).items;
      expect(items.map((item) => (item.label, item.checked)), [
        ('Naive', false),
        ('REALITY', true),
        ('Hysteria', false),
      ]);
      expect(proxies.picks, isEmpty);

      await tester.tap(find.text('Hysteria'));
      await tester.pumpAndSettle();
      expect(proxies.picks, [(myntraGroup, 'HBWH ATT66')]);
      expect(find.byType(PopupMenu), findsNothing);
    });

    testWidgets('keeps the protocol in use when it is moved to', (
      tester,
    ) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      final proxies = _RecordingProxiesAction();
      await tester.pumpWidget(
        _app(
          core: core,
          groups: const [places],
          extra: [proxiesActionProvider.overrideWith(() => proxies)],
        ),
      );
      await tester.pump();
      await tester.pump();

      await tester.tap(_flag('GCP ATT66'));
      await tester.pumpAndSettle();
      expect(proxies.picks, [(myntraGroup, 'RGCP ATT66')]);
      expect(find.byType(PopupMenu), findsOneWidget);
    });
  });

  testWidgets('a start under way shows at once and can be called off', (
    tester,
  ) async {
    _useTallView(tester);
    final setup = _RecordingSetupAction();
    await tester.pumpWidget(
      _app(
        core: core,
        running: false,
        extra: [
          setupActionProvider.overrideWith(() => setup),
          runStartingProvider.overrideWithBuild((_, _) => true),
        ],
      ),
    );
    await tester.pump();

    expect(_state(currentAppLocalizations.connecting), findsOneWidget);
    expect(find.byType(ActivityIndicator), findsOneWidget);
    await tester.tap(find.widgetWithGlyph(PowerButton, AppGlyphs.stop));
    expect(setup.runs, [false]);
  });

  group('the strict mode switch', () {
    Future<_RecordingCommonAction> pumpSwitch(
      WidgetTester tester, {
      required bool? strict,
      bool supported = true,
    }) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      final common = _RecordingCommonAction();
      await tester.pumpWidget(
        _app(
          core: core,
          extra: [
            commonActionProvider.overrideWith(() => common),
            strictModeSupportedProvider.overrideWithValue(supported),
            strictModeProvider.overrideWithBuild((_, _) => strict),
          ],
        ),
      );
      await tester.pump();
      return common;
    }

    testWidgets('asks for the other state, as Settings does', (tester) async {
      for (final strict in [false, true]) {
        await tester.pumpWidget(const SizedBox.shrink());
        final common = await pumpSwitch(tester, strict: strict);
        expect(tester.widget<SkySwitch>(find.byType(SkySwitch)).value, strict);
        await tester.tap(find.byType(SkySwitch));
        expect(common.stricts, [!strict]);
      }
    });

    testWidgets('waits for the Core to say which it is', (tester) async {
      final common = await pumpSwitch(tester, strict: null);
      await tester.tap(find.byType(SkySwitch), warnIfMissed: false);
      expect(common.stricts, isEmpty);
    });

    testWidgets('is left out where nothing could hold the block', (
      tester,
    ) async {
      await pumpSwitch(tester, strict: null, supported: false);
      expect(find.byType(SkySwitch), findsNothing);
    });
  });

  testWidgets('the details tell what the node in use is carrying and has '
      'carried', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(
        core: core,
        extra: [
          nodeSpeedsProvider.overrideWithBuild(
            (_, _) => const {'Tokyo': Traffic(up: 1536, down: 2097152)},
          ),
          nodeUsageProvider.overrideWithBuild(
            (_, _) => const {
              'Tokyo': Traffic(up: 1073741824, down: 2147483648),
              'Osaka': Traffic(down: 512),
            },
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();

    await _openDetails(tester);
    final l10n = currentAppLocalizations;
    expect(find.text(l10n.nodeUsed('3 GB')), findsOneWidget);
    expect(find.text('↑ 1.5 KB/s  ↓ 2 MB/s'), findsOneWidget);
    expect(find.text(l10n.nodeUsed('512 B')), findsNothing);
  });

  testWidgets('the last tile opens the add-server sheet', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(_app(core: core, groups: const []));
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.noServers), findsOneWidget);

    await tester.tap(_button(l10n.addServer));
    await tester.pumpAndSettle();

    expect(find.byType(AddServerForm), findsOneWidget);
  });

  testWidgets('with no server, the list offers to deploy one with Mintyx, '
      'and drops the offer once a server is there', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    final opened = <Uri>[];
    final launch = launchMintyxGuide;
    launchMintyxGuide = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => launchMintyxGuide = launch);
    final panels = [secretStoreProvider.overrideWithValue(FakeSecretStore())];
    await tester.pumpWidget(_app(core: core, groups: const [], extra: panels));
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.mintyxDeployHint), findsOneWidget);
    expect(find.text(l10n.mintyxDeploy), findsOneWidget);
    await tester.tap(find.text(l10n.mintyxDeployGuide));
    expect(opened, [mintyxQuickStart('en')]);

    await tester.pumpWidget(_app(core: core, extra: panels));
    await tester.pump();

    expect(find.text(l10n.mintyxDeployHint), findsNothing);
    expect(find.text(l10n.mintyxDeploy), findsNothing);
  });

  testWidgets('where no panel can be paired, an empty list offers no Mintyx', (
    tester,
  ) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(
      _app(
        core: core,
        groups: const [],
        extra: [secretStoreProvider.overrideWithValue(null)],
      ),
    );
    await tester.pump();

    final l10n = currentAppLocalizations;
    expect(find.text(l10n.noServers), findsOneWidget);
    expect(find.text(l10n.mintyxDeploy), findsNothing);
  });

  testWidgets('offers global and China direct, nothing else', (tester) async {
    _useTallView(tester);
    guard(const GuardStatus(state: GuardState.protected));
    await tester.pumpWidget(_app(core: core));
    await tester.pump();

    final segmented = tester.widget<SkySegmented<Mode>>(
      find.byType(SkySegmented<Mode>),
    );
    expect(segmented.values, [Mode.global, Mode.rule]);
    final l10n = currentAppLocalizations;
    expect(_button(l10n.routingGlobal), findsOneWidget);
    expect(_button(l10n.routingChinaDirect), findsOneWidget);
  });

  testWidgets('the column fills the compact window beside the collapsed '
      'sidebar, up to a reading width', (tester) async {
    guard(const GuardStatus(state: GuardState.protected));
    for (final (view, column) in const [
      (Size(852, 608), HomeView.maxWidth),
      (Size(640, 608), 600.0),
      (Size(1400, 900), HomeView.maxWidth),
    ]) {
      _useView(tester, view);
      await tester.pumpWidget(_app(core: core));
      await tester.pump();
      expect(
        tester.widget<ServerFlags>(find.byType(ServerFlags)).width,
        column,
      );
    }
  });

  group('warning marks', () {
    const marked = Group(
      name: myntraGroup,
      type: GroupType.Selector,
      now: 'LA direct',
      hidden: false,
      all: [
        Proxy(name: 'Tokyo', type: 'Naive'),
        Proxy(name: 'LA direct', type: 'Hysteria2', warning: 'Claude'),
        Proxy(name: 'SF direct', type: 'Hysteria2', warning: 'Claude'),
      ],
    );

    testWidgets('a node the subscription marks carries a red mark, and the '
        'button names the service while that node is picked', (tester) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      await tester.pumpWidget(_app(core: core, groups: const [marked]));
      await tester.pump();

      Finder markOf(String place) => find.descendant(
        of: _flag(place),
        matching: find.byGlyph(AppGlyphs.warning),
      );
      expect(markOf('LA direct'), findsOneWidget);
      expect(markOf('SF direct'), findsOneWidget);
      expect(markOf('Tokyo'), findsNothing);
      expect(
        find.bySemanticsLabel(
          RegExp(
            '^SF direct\n'
            '${currentAppLocalizations.nodeWarningHint('Claude')}',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('! Claude'), findsOneWidget);
    });

    testWidgets('an unmarked pick shows no warning under the button', (
      tester,
    ) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      await tester.pumpWidget(
        _app(
          core: core,
          groups: [marked.copyWith(now: 'Tokyo')],
        ),
      );
      await tester.pump();

      expect(find.text('! Claude'), findsNothing);
    });
  });

  group('server quotas', () {
    test('the bar turns from green to yellow at 70% and red at 90%', () {
      final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF3366FF));
      const danger = Color(0xFFC0393B);

      expect(quotaColor(scheme, danger, 0.69), scheme.success);
      expect(quotaColor(scheme, danger, 0.7), scheme.warning);
      expect(quotaColor(scheme, danger, 0.89), scheme.warning);
      expect(quotaColor(scheme, danger, 0.9), danger);
    });

    testWidgets('a place with a quota shows its share as a bar, and the '
        'details put it in figures', (tester) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      await tester.pumpWidget(
        _app(
          core: core,
          groups: const [
            Group(
              name: myntraGroup,
              type: GroupType.Selector,
              now: 'Tokyo Naive',
              hidden: false,
              all: [
                Proxy(name: 'Tokyo Naive', type: 'Naive', server: 'tokyo'),
                Proxy(name: 'Osaka', type: 'Naive', server: 'osaka'),
                Proxy(name: 'Tokyo hy2', type: 'Hysteria2', server: 'tokyo'),
              ],
            ),
          ],
          extra: [
            serverQuotasProvider.overrideWithBuild(
              (_, _) => {
                'tokyo': const ServerQuota(
                  resetDay: 1,
                  limitGb: 10,
                ).add({DateTime.now(): 3 * 1024 * 1024 * 1024 ~/ 2}),
              },
            ),
          ],
        ),
      );
      await tester.pump();
      await tester.pump();

      Finder fillOf(String place) => find.descendant(
        of: find.descendant(
          of: _flag(place),
          matching: find.byType(FractionallySizedBox),
        ),
        matching: find.byType(DecoratedBox),
      );
      expect(fillOf('Osaka'), findsNothing);
      final fill = tester.getSize(fillOf('Tokyo'));
      expect(fill.height, 4);
      expect(fill.width, greaterThan(0));

      await _openDetails(tester);
      final l10n = currentAppLocalizations;
      expect(find.text(l10n.quotaUsed('1.5', '10')), findsOneWidget);
      expect(find.textContaining(l10n.quotaLocalOnly), findsOneWidget);
    });

    testWidgets('shows a small positive server quota without rounding it to '
        'zero', (tester) async {
      await tester.pumpWidget(const TestApp(child: SizedBox.shrink()));
      final l10n = currentAppLocalizations;
      expect(
        quotaUsedText(
          l10n,
          const ServerQuota(resetDay: 1, limitGb: 0.025),
          DateTime.now(),
        ),
        l10n.quotaUsed('0', '0.025'),
      );
    });

    test('an edited limit starts from every digit it was saved with', () {
      expect(editableGb(2.25), '2.25');
      expect(editableGb(100), '100');
      expect(parseLimitGb(editableGb(0.125)), 0.125);
    });
  });

  group('first-run tips', () {
    const fresh = AppSettingProps(acceptedDisclaimerVersion: disclaimerVersion);
    const compact = Size(900, 640);

    /// A tip is laid out unseen for a frame before it shows.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 3; i++) {
        await tester.pump();
      }
    }

    Finder bubbleWith(String message) => find.ancestor(
      of: find.textContaining(message),
      matching: find.byType(HomeTipBubble),
    );

    void expectInside(WidgetTester tester, String message) {
      final rect = tester.getRect(bubbleWith(message));
      final window = Offset.zero & compact;
      expect(
        window.contains(rect.topLeft) && window.contains(rect.bottomRight),
        isTrue,
        reason: '$rect leaves the window',
      );
    }

    testWidgets('three tips take turns in a compact window, each counted as '
        'read once its control is used, without blocking it', (tester) async {
      _useView(tester, compact);
      guard(const GuardStatus(state: GuardState.protected));
      final proxies = _RecordingProxiesAction();
      final container = ProviderContainer(
        overrides: [
          isStartProvider.overrideWithValue(true),
          profilesProvider.overrideWithValue(const [_profile]),
          currentProfileIdProvider.overrideWithBuild((_, _) => _profile.id),
          coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
          outboundIpProbeProvider.overrideWith(_Ips.new),
          groupsProvider.overrideWithValue(const [_servers]),
          proxiesActionProvider.overrideWith(() => proxies),
          setupActionProvider.overrideWith(_RecordingSetupAction.new),
          _settings(fresh),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(locale: Locale('en'), child: HomeView()),
        ),
      );
      await settle(tester);

      final l10n = currentAppLocalizations;
      expect(find.byType(HomeTipBubble), findsOneWidget);
      expectInside(tester, l10n.homeTipPurpose);

      await tester.tap(find.text(l10n.homeTipNext));
      await settle(tester);
      expectInside(tester, l10n.homeTipRouting);

      await tester.tap(_button(l10n.routingChinaDirect));
      await settle(tester);
      expect(
        (container.read(setupActionProvider.notifier) as _RecordingSetupAction)
            .modes,
        [Mode.rule],
      );
      expectInside(tester, l10n.homeTipServers);
      expect(find.text(l10n.homeTipSkip), findsNothing);

      await tester.tap(_flag('Osaka'));
      await tester.pump();
      expect(proxies.picks, [(myntraGroup, 'Osaka')]);
      expect(find.byType(HomeTipBubble), findsNothing);
      expect(container.read(appSettingProvider).homeTipsShown, isTrue);
    });

    testWidgets('skip ends the tips, and the setting brings them back from '
        'the first, seen through or not', (tester) async {
      _useView(tester, compact);
      guard(const GuardStatus(state: GuardState.protected));
      final container = ProviderContainer(
        overrides: [
          isStartProvider.overrideWithValue(true),
          profilesProvider.overrideWithValue(const [_profile]),
          coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
          outboundIpProbeProvider.overrideWith(_Ips.new),
          groupsProvider.overrideWithValue(const [_servers]),
          _settings(fresh),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(locale: Locale('en'), child: HomeView()),
        ),
      );
      await settle(tester);

      final l10n = currentAppLocalizations;
      await tester.tap(find.text(l10n.homeTipNext));
      await settle(tester);
      await tester.tap(find.text(l10n.homeTipSkip));
      await tester.pump();
      expect(find.byType(HomeTipBubble), findsNothing);
      expect(container.read(appSettingProvider).homeTipsShown, isTrue);

      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(homeTipsShown: false));
      await settle(tester);
      expect(bubbleWith(l10n.homeTipPurpose), findsOneWidget);

      await tester.tap(find.text(l10n.homeTipNext));
      await settle(tester);
      expect(bubbleWith(l10n.homeTipRouting), findsOneWidget);
      container.read(homeTipsReplayProvider.notifier).replay();
      await settle(tester);
      expect(bubbleWith(l10n.homeTipPurpose), findsOneWidget);
    });

    testWidgets('no tip before the disclaimer is accepted or once they were '
        'seen', (tester) async {
      _useTallView(tester);
      guard(const GuardStatus(state: GuardState.protected));
      for (final settings in const [AppSettingProps(), _seenTips]) {
        await tester.pumpWidget(_app(core: core, settings: settings));
        await settle(tester);
        expect(find.byType(HomeTipBubble), findsNothing);
      }
    });

    testWidgets('the first tip names the LAN block and its allowlist on '
        'desktop only', (tester) async {
      late String desktop;
      late String android;
      await tester.pumpWidget(
        TestApp(
          locale: const Locale('en'),
          child: Builder(
            builder: (context) {
              desktop = homeTipMessage(
                context,
                HomeTip.purpose,
                isDesktop: true,
              );
              android = homeTipMessage(
                context,
                HomeTip.purpose,
                isDesktop: false,
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      final l10n = currentAppLocalizations;
      expect(desktop, contains(l10n.lanAllowList));
      expect(android, isNot(contains(l10n.lanAllowList)));
      expect(android, l10n.homeTipPurpose);
    });
  });
}

class _RecordingSetupAction extends SetupAction {
  final modes = <Mode>[];
  final runs = <bool>[];
  var reauthorizations = 0;

  @override
  void changeMode(Mode mode) => modes.add(mode);

  @override
  Future<void> reauthorizeCore() async => reauthorizations++;

  @override
  Future<bool> setRunning(bool running, {bool initialize = false}) async {
    runs.add(running);
    return running;
  }
}

class _MutableProfiles extends Profiles {
  _MutableProfiles(this._initial);

  final List<Profile> _initial;

  @override
  List<Profile> build() => _initial;

  void setProfiles(List<Profile> profiles) => state = profiles;
}
