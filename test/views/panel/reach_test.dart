import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/profiles/panel/reach.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_panel.dart';
import '../../helpers/preferences.dart';
import '../../helpers/test_app.dart';

const _tokyo = PanelServer(
  id: 'tokyo',
  name: 'Tokyo',
  url: 'https://tokyo.example.com/mintyx',
  fingerprint: fakePanelCertificate,
);

final _checkedAt = DateTime.utc(2026, 5, 1, 8, 30);

PanelReachStatus _listStatus() => PanelReachStatus(
  enabled: true,
  configured: true,
  lastCheckAt: _checkedAt,
  nextCheckAt: _checkedAt.add(const Duration(minutes: 30)),
  targets: [
    PanelReachTarget(
      lineId: 1,
      lineName: 'Reality',
      protocol: PanelProtocols.reality,
      host: '203.0.113.7',
      port: 443,
      verdict: 'ok',
      lastResult: 'port_blocked',
      since: _checkedAt,
      chinaReached: 3,
      chinaAnswered: 3,
      controlReached: 2,
      controlAnswered: 2,
    ),
    const PanelReachTarget(
      lineId: 2,
      lineName: 'Hysteria',
      protocol: PanelProtocols.hysteria2,
      host: '2001:db8::7',
      port: 8443,
      ipOnly: true,
      verdict: 'ip_blocked',
      lastResult: 'ip_blocked',
    ),
  ],
);

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..reachStatus = _listStatus()
      ..reachConfig = const PanelReachConfig(
        enabled: true,
        smtp: PanelSmtp(
          host: 'smtp.example.com',
          username: 'me@example.com',
          passwordSet: true,
          from: 'me@example.com',
          to: 'me@example.com',
        ),
      );
  });

  AppLocalizations l() => currentAppLocalizations;

  Future<void> pumpReach(
    WidgetTester tester, {
    bool settle = true,
    Widget? home,
  }) async {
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
          home: home ?? PanelReachView(serverId: _tokyo.id),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  Finder field(String title) => find.descendant(
    of: find.widgetWithText(FormRow, title),
    matching: find.byType(TextFormField),
  );

  bool invalid(WidgetTester tester, String title) =>
      tester.widget<FormRow>(find.widgetWithText(FormRow, title)).invalid;

  Finder banner(String text) =>
      find.descendant(of: find.byType(ErrorBanner), matching: find.text(text));

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text(l().panelReachSettings));
    await tester.pumpAndSettle();
    expect(find.byType(FormPage), findsOneWidget);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(TextButton, l().save));
    await tester.pumpAndSettle();
  }

  Finder formScrollable() => find
      .descendant(of: find.byType(FormPage), matching: find.byType(Scrollable))
      .first;

  /// Drags the form until [target] can be tapped; [up] drags back toward
  /// the banner at its top.
  Future<void> scrollTo(
    WidgetTester tester,
    Finder target, {
    bool up = false,
  }) async {
    for (var i = 0; i < 20 && target.hitTestable().evaluate().isEmpty; i++) {
      await tester.drag(formScrollable(), Offset(0, up ? 150 : -150));
      await tester.pumpAndSettle();
    }
    expect(target.hitTestable(), findsWidgets);
  }

  Future<void> expectBanner(WidgetTester tester, String text) =>
      scrollTo(tester, banner(text), up: true);

  testWidgets('each line shows its verdict, what to do and the schedule', (
    tester,
  ) async {
    await pumpReach(tester, settle: false);
    expect(find.byType(ActivityIndicator), findsWidgets);
    await tester.pumpAndSettle();

    expect(find.text('Reality'), findsOneWidget);
    expect(find.text(l().panelReachVerdictOk), findsOneWidget);
    expect(find.text('203.0.113.7:443'), findsOneWidget);
    expect(
      find.text(l().panelReachPending(l().panelReachVerdictPortBlocked)),
      findsOneWidget,
    );
    expect(
      find.textContaining(l().panelReachProbes(3, 3, 2, 2)),
      findsOneWidget,
    );
    expect(find.text(l().panelReachVerdictIpBlocked), findsOneWidget);
    expect(find.text('2001:db8::7 · ${l().panelReachIpOnly}'), findsOneWidget);
    expect(find.text(l().panelReachAdviceIpBlocked), findsOneWidget);
    expect(find.text(l().panelReachIpOnlyHint), findsOneWidget);
    expect(find.text(l().panelReachLastCheck), findsOneWidget);
    expect(find.text(l().panelReachEvery(30)), findsOneWidget);
    expect(find.byTooltip(l().panelReachCheckNow), findsOneWidget);
  });

  testWidgets('a panel that cannot be read says why', (tester) async {
    panels.failures[_tokyo.name] = const PanelException(status: 401);
    await pumpReach(tester);

    expect(find.text(l().panelLoadFailed), findsOneWidget);
    expect(find.text(l().panelUnauthorized), findsOneWidget);
  });

  testWidgets('a check that is off says what it does and cannot run', (
    tester,
  ) async {
    panels
      ..reachStatus = const PanelReachStatus()
      ..reachConfig = const PanelReachConfig();
    await pumpReach(tester);

    expect(find.text(l().panelReachOff), findsOneWidget);
    expect(find.byTooltip(l().panelReachCheckNow), findsNothing);
    expect(find.text(l().panelReachLastCheck), findsNothing);
    expect(find.text(l().panelReachScheduleOff), findsOneWidget);
  });

  testWidgets('a check with no address to test sends you to settings', (
    tester,
  ) async {
    panels.reachStatus = const PanelReachStatus(enabled: true);
    await pumpReach(tester);

    expect(find.text(l().panelReachNoHost), findsOneWidget);
    expect(find.byTooltip(l().panelReachCheckNow), findsNothing);
    await tester.tap(find.text(l().panelReachNoHost));
    await tester.pumpAndSettle();
    expect(find.text(l().panelSettingsTitle), findsWidgets);
  });

  testWidgets('the status refreshes every 30 seconds until the page closes', (
    tester,
  ) async {
    int statuses() =>
        panels.calls.where((call) => call == 'reachStatus').length;
    await pumpReach(
      tester,
      home: Consumer(
        builder: (context, ref, _) {
          ref.watch(panelReachStatusProvider(_tokyo.id));
          return GestureDetector(
            onTap: () => BaseNavigator.push(
              context,
              PanelReachView(serverId: _tokyo.id),
            ),
            child: const Text('open'),
          );
        },
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Reality'), findsOneWidget);
    final opened = statuses();

    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(statuses(), opened + 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Reality'), findsNothing);
    final closed = statuses();
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(statuses(), closed);
  });

  testWidgets('check now runs a round, and a rate limit says to wait', (
    tester,
  ) async {
    await pumpReach(tester);

    await tester.tap(find.byTooltip(l().panelReachCheckNow));
    await tester.pumpAndSettle();
    expect(panels.calls, contains('checkReach'));
    expect(find.text(l().panelReachChecked), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    panels.nextChangeFailure = const PanelException(
      status: 429,
      code: 'rate_limited',
    );
    await tester.tap(find.byTooltip(l().panelReachCheckNow));
    await tester.pumpAndSettle();
    expect(find.text(l().panelReachCheckTooSoon), findsOneWidget);
  });

  testWidgets('the schedule saves and an empty password keeps the stored '
      'one', (tester) async {
    await pumpReach(tester);
    await openSettings(tester);

    await tester.enterText(field(l().panelReachInterval), '60');
    await scrollTo(tester, find.text(l().panelReachPassword));
    expect(find.text(l().panelReachPasswordKeep), findsOneWidget);
    await save(tester);

    expect(find.byType(FormPage), findsNothing);
    final body = panels.bodies['updateReachConfig']! as Map<String, Object?>;
    expect(body['intervalMinutes'], 60);
    expect(body['enabled'], true);
    expect(body['smtp'], {
      'host': 'smtp.example.com',
      'port': 587,
      'security': 'starttls',
      'username': 'me@example.com',
      'password': '',
      'from': 'me@example.com',
      'to': 'me@example.com',
    });
    expect(find.text(l().panelReachEvery(60)), findsOneWidget);
  });

  testWidgets('host resource alerts switch on apart from the schedule', (
    tester,
  ) async {
    await pumpReach(tester);
    await openSettings(tester);

    final hostAlerts = find.widgetWithText(FormRow, l().panelReachHostAlerts);
    await scrollTo(tester, hostAlerts);
    expect(find.text(l().panelReachHostAlertsHelp), findsOneWidget);
    await tester.tap(hostAlerts);
    await tester.pumpAndSettle();
    await save(tester);

    final body = panels.bodies['updateReachConfig']! as Map<String, Object?>;
    expect(body['hostAlerts'], true);
    expect(body['enabled'], true);
    expect(panels.reachConfig.hostAlerts, isTrue);
  });

  testWidgets('the form marks a value out of range, a plain sign-in and the '
      'field the panel refuses', (tester) async {
    await pumpReach(tester);
    await openSettings(tester);

    await tester.enterText(field(l().panelReachInterval), '5');
    await save(tester);
    await expectBanner(
      tester,
      l().panelReachRange(l().panelReachInterval, 10, 1440),
    );
    expect(invalid(tester, l().panelReachInterval), isTrue);
    expect(panels.bodies, isNot(contains('updateReachConfig')));

    await tester.enterText(field(l().panelReachInterval), '30');
    await scrollTo(tester, find.text(l().panelReachSecurity));
    await tester.tap(find.text(l().panelReachSecurity));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l().panelReachSecurityNone).last);
    await tester.pumpAndSettle();
    await save(tester);
    expect(invalid(tester, l().panelReachSecurity), isTrue);
    await expectBanner(tester, l().panelReachNoneSignIn);

    await scrollTo(tester, field(l().panelReachFrom));
    await tester.enterText(field(l().panelReachUsername), '');
    await tester.enterText(field(l().panelReachFrom), 'nobody');
    panels.nextChangeFailure = const PanelException(
      status: 400,
      code: 'invalid',
      message: 'from is not an email address',
      field: 'smtp.from',
    );
    await save(tester);
    expect(invalid(tester, l().panelReachFrom), isTrue);
    expect(panels.bodies, contains('updateReachConfig'));
    await expectBanner(
      tester,
      l().panelInvalid('from is not an email address'),
    );
    expect(find.byType(FormPage), findsOneWidget);

    await tester.tap(find.text(l().panelReachEnabled));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorBanner), findsNothing);
    await scrollTo(tester, field(l().panelReachFrom));
    expect(invalid(tester, l().panelReachFrom), isFalse);
    await tester.enterText(field(l().panelReachFrom), 'me@example.com');
    await save(tester);
    expect(find.byType(FormPage), findsNothing);
    final body = panels.bodies['updateReachConfig']! as Map<String, Object?>;
    expect(body['enabled'], false);
    expect(find.text(l().panelReachScheduleOff), findsOneWidget);
  });

  testWidgets('a test email uses the unsaved mail server and shows what the '
      'server answered', (tester) async {
    panels.reachConfig = const PanelReachConfig(
      smtp: PanelSmtp(host: 'smtp.example.com', username: 'me@example.com'),
    );
    await pumpReach(tester);
    await openSettings(tester);

    await scrollTo(tester, field(l().panelReachSmtpHost));
    await tester.enterText(field(l().panelReachSmtpHost), ' mail.example.org ');
    await tester.tap(find.byTooltip(l().panelReachTest));
    await tester.pumpAndSettle();
    final smtp = panels.bodies['sendReachTestEmail']! as Map<String, Object?>;
    expect(smtp['host'], 'mail.example.org');
    expect(find.text(l().panelReachTestSent), findsOneWidget);
    expect(panels.bodies, isNot(contains('updateReachConfig')));

    panels.testEmail = const PanelTestEmail(error: '535 bad credentials');
    await tester.tap(find.byTooltip(l().panelReachTest));
    await tester.pumpAndSettle();
    await expectBanner(tester, l().panelReachTestFailed('535 bad credentials'));

    await scrollTo(tester, field(l().panelReachSmtpHost));
    await tester.enterText(field(l().panelReachSmtpHost), '');
    await tester.tap(find.byTooltip(l().panelReachTest));
    await tester.pumpAndSettle();
    expect(invalid(tester, l().panelReachSmtpHost), isTrue);
    await expectBanner(tester, l().emptyTip(l().panelReachSmtpHost));
  });
}
