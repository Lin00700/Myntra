import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:fl_clash/views/profiles/panel/hermes.dart';
import 'package:fl_clash/views/profiles/panel/logs.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_panel.dart';
import 'ops_harness.dart';

const _unit = 'hermes-gateway.service';

const _gateway = PanelHermesGateway(
  unit: _unit,
  description: 'Hermes Agent Gateway',
  status: 'running',
  enabled: true,
);

const _bot = PanelHermesAgent(
  account: 'hermes',
  home: '/home/hermes/.hermes',
  version: '0.21.5',
  model: 'grok-4.7',
  provider: 'xai-oauth',
  soul: true,
  gateways: [_gateway],
);

const _ops = PanelHermesAgent(
  account: 'opsbot',
  home: '/home/opsbot/.hermes',
  version: '0.21.5',
  model: 'claude-sonnet',
  provider: 'anthropic',
  paused: true,
  pauseReason: 'maintenance',
);

const _hermesApp = PanelApp(
  id: panelHermesId,
  category: 'ai',
  others: [
    PanelAppCopy(account: 'hermes', version: '0.21.5'),
    PanelAppCopy(account: 'opsbot', version: '0.21.5'),
  ],
);

const _codex = PanelApp(
  id: 'codex',
  category: 'ai',
  others: [PanelAppCopy(account: 'ops', version: '0.9.0')],
);

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..apps = const PanelApps(supported: true, apps: [_hermesApp, _codex])
      ..hermes = const PanelHermes(supported: true, agents: [_bot, _ops]);
  });

  Future<void> pumpAgent(WidgetTester tester, [String account = 'hermes']) =>
      pumpOpsPage(
        tester,
        panels,
        PanelHermesView(serverId: 'tokyo', account: account),
      );

  Finder inForm(Finder finder) =>
      find.descendant(of: find.byType(FormPage), matching: finder);

  Finder formField(String title) => inForm(
    find.descendant(
      of: find.widgetWithText(FormRow, title),
      matching: find.byType(TextFormField),
    ),
  );

  Finder banner(String text) =>
      find.descendant(of: find.byType(ErrorBanner), matching: find.text(text));

  Future<void> save(WidgetTester tester, String label) async {
    await tester.tap(inForm(find.widgetWithText(TextButton, label)));
    await tester.pumpAndSettle();
  }

  Future<void> tapRow(WidgetTester tester, String text) async {
    final target = find.text(text).first;
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('a copy another account installed reads as theirs, and root '
      'may still install one', (tester) async {
    await pumpOpsPage(tester, panels, const PanelAppsView(serverId: 'tokyo'));
    final l = currentAppLocalizations;

    expect(find.text(l.panelAppStatusOthers), findsNWidgets(2));

    await tester.tap(find.text('Codex'));
    await tester.pumpAndSettle();

    expect(find.text(l.panelAppOthers), findsOneWidget);
    expect(find.text('ops'), findsOneWidget);
    expect(find.text('0.9.0'), findsOneWidget);
    expect(find.text(l.panelAppOthersTip), findsOneWidget);
    expect(find.text(l.panelAppInstall), findsOneWidget);
    expect(panels.calls, isNot(contains('hermes')));
  });

  testWidgets('the Hermes Agent page lists each agent, opening its own page', (
    tester,
  ) async {
    await pumpOpsPage(
      tester,
      panels,
      const PanelAppView(serverId: 'tokyo', appId: panelHermesId),
    );
    final l = currentAppLocalizations;

    expect(find.text(l.panelHermesAgents), findsOneWidget);
    expect(
      find.text('grok-4.7 · ${l.panelHermesGatewaysUp(1, 1)}'),
      findsOneWidget,
    );
    expect(
      find.text(
        '${l.panelHermesPaused} · claude-sonnet · '
        '${l.panelHermesGatewayMissing}',
      ),
      findsOneWidget,
    );
    expect(find.text(l.panelAppOthers), findsNothing);

    await tapRow(tester, 'hermes');

    expect(find.byType(PanelHermesView), findsOneWidget);
    expect(find.text(l.panelHermesTitle('hermes')), findsOneWidget);
    expect(find.text('grok-4.7'), findsOneWidget);
    expect(find.text('xai-oauth'), findsOneWidget);
    expect(find.text(_unit), findsOneWidget);
    expect(find.text(l.running), findsOneWidget);
    expect(find.text(l.panelHermesApplyTip), findsOneWidget);
  });

  testWidgets('a panel without the Hermes endpoints says to update it', (
    tester,
  ) async {
    panels.failures['${opsServer.name} hermes'] =
        const PanelException.outdated();
    await pumpOpsPage(
      tester,
      panels,
      const PanelAppView(serverId: 'tokyo', appId: panelHermesId),
    );

    expect(
      find.text(currentAppLocalizations.panelHermesOutdated),
      findsOneWidget,
    );
  });

  testWidgets('an emergency stop takes an optional reason and a resume '
      'needs none', (tester) async {
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    await tapRow(tester, l.panelHermesPause);
    expect(find.text(l.panelHermesPauseTip), findsWidgets);
    await tester.enterText(
      formField(l.panelHermesPauseReason),
      ' rotating keys ',
    );
    await save(tester, l.panelHermesPause);

    expect(find.byType(FormPage), findsNothing);
    expect(panels.calls, contains('hermes-pause hermes rotating keys'));
    expect(find.text(l.panelHermesPaused), findsOneWidget);
    expect(find.text('rotating keys'), findsOneWidget);

    await tapRow(tester, l.panelHermesResume);

    expect(panels.calls, contains('hermes-resume hermes'));
    expect(find.text(l.panelHermesPaused), findsNothing);
  });

  testWidgets('the model is checked before it is sent, and a failed command '
      'says what Hermes printed', (tester) async {
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    await tapRow(tester, 'grok-4.7');
    await tester.enterText(formField(l.panelHermesModel), 'grok 4');
    await save(tester, l.save);
    expect(banner(l.panelHermesModelInvalid), findsOneWidget);
    expect(panels.bodies.keys, isNot(contains(startsWith('hermes-model'))));

    panels.nextChangeFailure = const PanelException(
      status: 502,
      code: 'agent',
      message: 'config is locked',
    );
    await tester.enterText(formField(l.panelHermesModel), ' grok-4 ');
    await save(tester, l.save);
    expect(
      banner(l.panelHermesCommandFailed('config is locked')),
      findsOneWidget,
    );

    await save(tester, l.save);

    expect(find.byType(FormPage), findsNothing);
    expect(panels.bodies['hermes-model hermes grok-4'], {'model': 'grok-4'});
    expect(find.text('grok-4'), findsOneWidget);
  });

  testWidgets('the persona is read, edited and saved whole', (tester) async {
    panels.hermesSouls['hermes'] = const PanelHermesSoul(
      text: 'You are calm.',
      exists: true,
    );
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    await tapRow(tester, l.panelHermesSoul);
    expect(panels.calls, contains('hermes-soul hermes'));
    final editor = inForm(find.byType(TextField));
    expect(tester.widget<TextField>(editor).controller?.text, 'You are calm.');

    panels.nextChangeFailure = const PanelException(
      status: 409,
      code: 'conflict',
      field: 'state',
    );
    await tester.enterText(editor, 'You are brisk.');
    await save(tester, l.save);
    expect(banner(l.panelHermesSoulRefused), findsOneWidget);

    await save(tester, l.save);

    expect(find.byType(FormPage), findsNothing);
    expect(panels.bodies['hermes-soul-save hermes'], {
      'text': 'You are brisk.',
    });
    expect(panels.hermesSouls['hermes']?.text, 'You are brisk.');
  });

  testWidgets('a persona over 48 KiB is refused before it is sent', (
    tester,
  ) async {
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    await tapRow(tester, l.panelHermesSoul);
    await tester.enterText(
      inForm(find.byType(TextField)),
      '${'x' * 99}\n' * (panelHermesMaxSoulBytes ~/ 100 + 1),
    );
    await save(tester, l.save);

    expect(
      tester.widget<FormPage>(find.byType(FormPage)).error,
      l.panelHermesSoulTooLong,
    );
    expect(panels.bodies, isNot(contains('hermes-soul-save hermes')));
  });

  testWidgets('stopping a gateway is confirmed first', (tester) async {
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.restart), findsOneWidget);
    expect(find.text(l.panelAppStart), findsNothing);

    await tapRow(tester, l.panelAppStop);
    expect(find.text(l.panelHermesGatewayStopConfirm(_unit)), findsOneWidget);
    await tapDialogButton(tester, l.cancel);
    expect(panels.calls, isNot(contains('gateway hermes $_unit stop')));

    await tapRow(tester, l.panelAppStop);
    await tapDialogButton(tester, l.panelAppStop);

    expect(panels.calls, contains('gateway hermes $_unit stop'));
  });

  testWidgets('a gateway job shows its progress and how it ended', (
    tester,
  ) async {
    await pumpAgent(tester);
    final l = currentAppLocalizations;
    final started = DateTime.utc(2026, 12, 19, 9);
    final job = PanelAppJob(
      app: panelHermesId,
      action: 'restart',
      target: _unit,
      startedAt: started,
    );
    panels.hermes = panels.hermes.copyWith(job: job);

    await tester.scrollUntilVisible(
      find.text(l.restart),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.restart));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(panels.calls, contains('gateway hermes $_unit restart'));
    expect(
      tester
          .widget<DecorationListItem>(
            find.widgetWithText(DecorationListItem, l.restart),
          )
          .onPressed,
      isNull,
    );

    panels.hermes = panels.hermes.copyWith(
      job: job.copyWith(
        state: 'failed',
        endedAt: started.add(const Duration(seconds: 3)),
        error: 'Job for hermes-gateway.service failed.',
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text(l.panelAppFailedRestart(_unit)), findsWidgets);
    expect(find.text('Job for hermes-gateway.service failed.'), findsOneWidget);
  });

  testWidgets('an agent with no gateway says how to add one', (tester) async {
    await pumpAgent(tester, 'opsbot');
    final l = currentAppLocalizations;

    expect(find.text(l.panelHermesPaused), findsOneWidget);
    expect(find.text('maintenance'), findsOneWidget);
    expect(find.text(l.panelHermesResume), findsOneWidget);
    expect(find.text(l.panelHermesGatewayMissing), findsOneWidget);
    expect(find.text(l.panelHermesGatewayNone), findsOneWidget);
    expect(find.text(l.panelHermesGatewayLog), findsNothing);
  });

  testWidgets('a gateway log opens with its newest lines', (tester) async {
    panels.gatewayLogs['hermes/$_unit'] = [
      '2026-12-19T09:00:00+0000 bwh hermes[1]: gateway started',
      '2026-12-19T09:00:01+0000 bwh hermes[1]: telegram connected',
    ];
    await pumpAgent(tester);
    final l = currentAppLocalizations;

    await tapRow(tester, l.panelHermesGatewayLog);

    expect(find.byType(PanelGatewayLogView), findsOneWidget);
    expect(panels.calls, contains('gateway-log hermes $_unit'));
    expect(
      find.text('2026-12-19T09:00:01+0000 bwh hermes[1]: telegram connected'),
      findsOneWidget,
    );
  });
}
