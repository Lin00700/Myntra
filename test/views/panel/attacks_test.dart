import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/panel/attacks.dart';
import 'package:fl_clash/views/profiles/panel/attacks_report.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_panel.dart';
import '../../helpers/glyph_finders.dart';
import '../../helpers/preferences.dart';
import '../../helpers/test_app.dart';

const _tokyo = PanelServer(
  id: 'tokyo',
  name: 'Tokyo',
  url: 'https://tokyo.example.com/mintyx',
  fingerprint: fakePanelCertificate,
);

PanelAttacker _attacker(
  int index, {
  String kind = 'ssh_login',
  String country = 'CN',
}) => PanelAttacker(
  ip: '198.51.100.$index',
  hits: 10 + index,
  firstAt: DateTime.utc(2026, 4, 20),
  lastAt: DateTime.utc(2026, 5, 1, 8, index % 60),
  kinds: [PanelAttackKindCount(kind: kind, hits: 10 + index)],
  lookedUp: true,
  country: country,
  network: 'EXAMPLE-NET',
  abuseEmail: 'abuse@example.net',
);

PanelAttackSummary _summary({int sources = 3, bool lookup = true}) =>
    PanelAttackSummary(
      sources: sources,
      hits: 120,
      kinds: const [
        PanelAttackKindCount(kind: 'ssh_login', hits: 21, sources: 2),
        PanelAttackKindCount(kind: 'line_probe', hits: 13, sources: 1),
      ],
      countries: const [
        PanelAttackCountry(country: 'CN', sources: 2, hits: 21),
        PanelAttackCountry(country: 'US', sources: 1, hits: 13),
      ],
      networks: const [
        PanelAttackNetwork(
          network: 'EXAMPLE-NET',
          country: 'CN',
          abuseEmail: 'abuse@example.net',
          sources: 2,
          hits: 21,
        ),
      ],
      daily: const [
        PanelAttackDay(day: '2026-04-29', hits: {'ssh_login': 5}),
        PanelAttackDay(
          day: '2026-04-30',
          hits: {'ssh_login': 7, 'line_probe': 3},
        ),
        PanelAttackDay(day: '2026-05-01', hits: {'line_probe': 9}),
      ],
      lookup: PanelAttackLookup(enabled: lookup, lookedUp: 3),
      sshLog: 'ok',
    );

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..attackSummary = _summary()
      ..attackers = [
        _attacker(1),
        _attacker(2),
        _attacker(3, kind: 'line_probe', country: 'US'),
      ];
  });

  AppLocalizations l() => currentAppLocalizations;

  Future<void> pumpAttacks(WidgetTester tester, {bool settle = true}) async {
    final store = FakeSecretStore()..secrets[_tokyo.id] = fakePanelToken;
    await mockPreferences({
      'panel_servers': json.encode([_tokyo]),
    });
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: panels.overrides(store));
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1000, 2400);
    container.read(panelServersProvider);
    await tester.runAsync(pumpEventQueue);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HostApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('en'),
          builder: (context, child) => wrapAppScopes(context, child!),
          home: PanelAttacksView(serverId: _tokyo.id),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  Finder pageScrollable() => find
      .descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    bool up = false,
  }) async {
    for (var i = 0; i < 40 && target.hitTestable().evaluate().isEmpty; i++) {
      await tester.drag(pageScrollable(), Offset(0, up ? 400 : -400));
      await tester.pumpAndSettle();
    }
    expect(target.hitTestable(), findsWidgets);
  }

  Future<void> openBarMenu(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byGlyph(AppGlyphs.more),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the summary shows kinds, the trend, origins and the sources', (
    tester,
  ) async {
    await pumpAttacks(tester, settle: false);
    expect(find.byType(ActivityIndicator), findsWidgets);
    await tester.pumpAndSettle();

    expect(find.text(l().panelAttackStatSources), findsOneWidget);
    expect(find.text('120'), findsOneWidget);
    expect(find.text(l().panelAttackSubtitle(30)), findsOneWidget);
    expect(find.text(l().panelAttackKindSshLogin), findsOneWidget);
    expect(find.text(l().panelAttackKindSshScanDesc), findsOneWidget);
    expect(find.text(l().panelAttackTrend(3)), findsOneWidget);
    for (final tick in ['04-29', '04-30', '05-01']) {
      expect(find.text(tick), findsOneWidget);
    }
    expect(
      find.byTooltip(
        '2026-04-30 · ${l().panelAttackHits(10)}\n'
        '${l().panelAttackKindSshLogin} 7\n'
        '${l().panelAttackKindLineProbe} 3',
      ),
      findsOneWidget,
    );

    await scrollTo(tester, find.text(l().panelAttackNetworks));
    expect(find.text('🇨🇳 China'), findsOneWidget);
    expect(find.text('🇺🇸 United States'), findsOneWidget);
    expect(find.byTooltip(l().panelAttackCopyEmail), findsOneWidget);

    await scrollTo(tester, find.text('198.51.100.3'));
    expect(find.text('198.51.100.1'), findsOneWidget);
    expect(find.text(l().panelAttackShown(3)), findsOneWidget);
    expect(panels.calls, contains('attackers   50 0'));
  });

  testWidgets('a day one kind fills keeps its small kinds inside the chart', (
    tester,
  ) async {
    panels.attackSummary = _summary().copyWith(
      daily: const [
        PanelAttackDay(day: '2026-04-30', hits: {'ssh_login': 3}),
        PanelAttackDay(
          day: '2026-05-01',
          hits: {'ssh_login': 98, 'ssh_scan': 1, 'line_probe': 1},
        ),
      ],
    );
    await pumpAttacks(tester);

    expect(find.text('100'), findsOneWidget);
    final bar = find.descendant(
      of: find.byTooltip(
        '2026-05-01 · ${l().panelAttackHits(100)}\n'
        '${l().panelAttackKindSshLogin} 98\n'
        '${l().panelAttackKindSshScan} 1\n'
        '${l().panelAttackKindLineProbe} 1',
      ),
      matching: find.byType(DecoratedBox),
    );
    final heights = [
      for (final element in bar.evaluate())
        (element.renderObject! as RenderBox).size.height,
    ];
    expect(heights, hasLength(3));
    expect(heights.reduce((a, b) => a + b) + 2, lessThanOrEqualTo(96));
    expect(heights.where((height) => height == 2), hasLength(2));
  });

  testWidgets('the summary refreshes every 30 seconds while the page is '
      'open', (tester) async {
    await pumpAttacks(tester);
    int summaries() =>
        panels.calls.where((call) => call == 'attackSummary').length;
    final loaded = summaries();

    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(summaries(), loaded + 1);
  });

  testWidgets('a panel that cannot be read says why', (tester) async {
    panels.failures[_tokyo.name] = const PanelException(status: 403);
    await pumpAttacks(tester);

    expect(find.text(l().panelLoadFailed), findsOneWidget);
    expect(find.text(l().panelReadOnly), findsOneWidget);
  });

  testWidgets('kind and country filters reload the sources from the start', (
    tester,
  ) async {
    bool? selected(String title) => tester
        .widget<DecorationListItem>(
          find
              .ancestor(
                of: find.text(title).first,
                matching: find.byType(DecorationListItem),
              )
              .first,
        )
        .isSelected;
    await pumpAttacks(tester);

    await tester.tap(find.text(l().panelAttackKindLineProbe));
    await tester.pumpAndSettle();
    expect(panels.calls, contains('attackers line_probe  50 0'));

    expect(selected(l().panelAttackKindLineProbe), isTrue);
    expect(selected(l().panelAttackKindSshLogin), isFalse);

    await scrollTo(tester, find.text('🇨🇳 China'));
    await tester.tap(find.text('🇨🇳 China'));
    await tester.pumpAndSettle();
    expect(panels.calls, contains('attackers line_probe CN 50 0'));
    expect(selected('🇨🇳 China'), isTrue);

    await scrollTo(tester, find.byTooltip(l().panelAttackClearFilters));
    expect(
      find.text('${l().panelAttackKindLineProbe} · 🇨🇳 China'),
      findsOneWidget,
    );
    expect(find.text(l().panelAttackEmptyFiltered), findsOneWidget);
    await tester.tap(find.byTooltip(l().panelAttackClearFilters));
    await tester.pumpAndSettle();
    expect(find.byTooltip(l().panelAttackClearFilters), findsNothing);

    await scrollTo(tester, find.byTooltip(l().panelAttackFilterKind));
    await tester.tap(find.byTooltip(l().panelAttackFilterKind));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l().panelAttackKindSshLogin).last);
    await tester.pumpAndSettle();
    expect(panels.calls, contains('attackers ssh_login  50 0'));
  });

  testWidgets('sources come 50 at a time', (tester) async {
    panels
      ..attackSummary = _summary(sources: 60)
      ..attackers = [for (var i = 1; i <= 60; i++) _attacker(i)];
    await pumpAttacks(tester);

    await scrollTo(tester, find.text(l().panelAttackLoadMore));
    await tester.tap(find.text(l().panelAttackLoadMore));
    await tester.pumpAndSettle();

    expect(panels.calls, contains('attackers   50 50'));
    await scrollTo(tester, find.text('198.51.100.60'));
    expect(find.text(l().panelAttackLoadMore), findsNothing);
    expect(find.text(l().panelAttackShown(60)), findsOneWidget);
  });

  testWidgets('an address a newer attack pushes onto the next page shows '
      'once, and the source it pushed out still loads', (tester) async {
    panels
      ..attackSummary = _summary(sources: 100)
      ..attackers = [for (var i = 1; i <= 100; i++) _attacker(i)];
    await pumpAttacks(tester);

    panels.attackers = [_attacker(200), ...panels.attackers];
    await scrollTo(tester, find.text(l().panelAttackLoadMore));
    await tester.tap(find.text(l().panelAttackLoadMore));
    await tester.pumpAndSettle();

    expect(panels.calls, contains('attackers   50 50'));
    await scrollTo(tester, find.text('198.51.100.51'));
    expect(find.text('198.51.100.50'), findsOneWidget);

    await scrollTo(tester, find.text(l().panelAttackLoadMore));
    await tester.tap(find.text(l().panelAttackLoadMore));
    await tester.pumpAndSettle();

    expect(panels.calls, contains('attackers   50 100'));
    await scrollTo(tester, find.text('198.51.100.100'));
    expect(find.text(l().panelAttackLoadMore), findsNothing);
  });

  testWidgets('every poll reads the loaded pages again with the summary, so '
      'a source that moved up shows', (tester) async {
    panels
      ..attackSummary = _summary(sources: 60)
      ..attackers = [for (var i = 1; i <= 60; i++) _attacker(i)];
    await pumpAttacks(tester);
    await scrollTo(tester, find.text(l().panelAttackLoadMore));
    await tester.tap(find.text(l().panelAttackLoadMore));
    await tester.pumpAndSettle();
    int asked(int offset) =>
        panels.calls.where((c) => c == 'attackers   50 $offset').length;
    final (first, second) = (asked(0), asked(50));

    panels
      ..attackSummary = _summary(sources: 61)
      ..attackers = [_attacker(200), ...panels.attackers];
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect((asked(0), asked(50)), (first + 1, second + 1));
    await scrollTo(tester, find.text('198.51.100.200'), up: true);
  });

  testWidgets('clearing asks first, says how much goes, then empties the '
      'page', (tester) async {
    await pumpAttacks(tester);

    await openBarMenu(tester);
    await tester.tap(find.text(l().panelAttackClear));
    await tester.pumpAndSettle();
    expect(find.text(l().panelAttackClearConfirm(3)), findsOneWidget);
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).destructive,
      isTrue,
    );
    await tester.tap(find.widgetWithText(TextButton, l().cancel));
    await tester.pumpAndSettle();
    expect(panels.calls, isNot(contains('clearAttacks')));

    await openBarMenu(tester);
    await tester.tap(find.text(l().panelAttackClear));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, l().panelAttackClear));
    await tester.pumpAndSettle();

    expect(panels.calls, contains('clearAttacks'));
    expect(find.text(l().panelAttackCleared), findsOneWidget);
    expect(find.text(l().panelAttackEmpty), findsOneWidget);
    expect(find.text('198.51.100.1'), findsNothing);
  });

  testWidgets('origin lookup says what it sends and turns on, and a refusal '
      'leaves it off', (tester) async {
    panels.attackSummary = _summary(lookup: false);
    await pumpAttacks(tester);

    expect(find.text(l().panelAttackOriginsOff), findsOneWidget);
    await scrollTo(tester, find.text(l().panelAttackLookupDisclosure));
    Finder lookupSwitch() => find.descendant(
      of: find.widgetWithText(ListItem, l().panelAttackLookup),
      matching: find.byType(Switch),
    );

    panels.nextChangeFailure = const PanelException(status: 403);
    await tester.tap(lookupSwitch());
    await tester.pumpAndSettle();
    expect(find.text(l().panelReadOnly), findsOneWidget);
    expect(tester.widget<Switch>(lookupSwitch()).value, isFalse);

    await tester.tap(lookupSwitch());
    await tester.pumpAndSettle();
    expect(panels.bodies['setAttackLookup'], {'lookup': true});
    expect(tester.widget<Switch>(lookupSwitch()).value, isTrue);
    expect(find.text(l().panelAttackOriginsOff), findsNothing);
  });

  testWidgets('an attacker page drafts the abuse report to copy or mail', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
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
    final launched = <Uri>[];
    final launch = launchAttackReportMail;
    launchAttackReportMail = (uri) async {
      launched.add(uri);
      return true;
    };
    addTearDown(() => launchAttackReportMail = launch);
    panels.attackReports['198.51.100.1'] = const PanelAttackReport(
      ip: '198.51.100.1',
      to: 'abuse@example.net',
      subject: 'Abuse from 198.51.100.1',
      body: 'Hello,\nline two',
    );
    await pumpAttacks(tester);

    await scrollTo(tester, find.text('198.51.100.1'));
    await tester.tap(find.text('198.51.100.1'));
    await tester.pumpAndSettle();
    expect(panels.calls, contains('attackReport 198.51.100.1'));
    expect(find.text('Abuse from 198.51.100.1'), findsOneWidget);

    await tester.tap(find.byTooltip(l().panelAttackReportCopyAll));
    await tester.pumpAndSettle();
    expect(
      copied,
      'To: abuse@example.net\nSubject: Abuse from 198.51.100.1\n\n'
      'Hello,\nline two',
    );

    await tester.tap(find.byTooltip(l().panelAttackReportOpenMail));
    await tester.pumpAndSettle();
    expect(
      launched.single.toString(),
      'mailto:abuse@example.net?subject=Abuse%20from%20198.51.100.1'
      '&body=Hello%2C%0Aline%20two',
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('198.51.100.2'));
    await tester.tap(find.text('198.51.100.2'));
    await tester.pumpAndSettle();
    expect(find.text(l().panelRequestFailed(404)), findsOneWidget);
    await tester.tap(find.byTooltip(l().panelAttackReportOpenMail));
    await tester.pumpAndSettle();
    expect(launched, hasLength(1));

    panels.attackReports['198.51.100.2'] = const PanelAttackReport(
      ip: '198.51.100.2',
      to: 'abuse@example.net',
      subject: 'Abuse from 198.51.100.2',
      body: 'Hello',
    );
    await tester.tap(find.byTooltip(l().retry));
    await tester.pumpAndSettle();
    expect(find.text('Abuse from 198.51.100.2'), findsOneWidget);

    launchAttackReportMail = (uri) async => false;
    await tester.tap(find.byTooltip(l().panelAttackReportOpenMail));
    await tester.pumpAndSettle();
    expect(find.text(l().panelAttackReportNoMailApp), findsOneWidget);
  });
}
