import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/context_menu.dart';
import '../../helpers/fake_panel.dart';
import 'ops_harness.dart';

const _nginx = PanelApp(
  id: 'nginx',
  category: 'web',
  ports: [80],
  service: true,
  installed: true,
  version: '1.24.0',
  status: 'running',
);
const _caddy = PanelApp(
  id: 'caddy',
  category: 'web',
  ports: [80],
  service: true,
);
const _docker = PanelApp(
  id: 'docker',
  category: 'container',
  service: true,
  installed: true,
  version: '26.1.5',
  status: 'stopped',
);
const _htop = PanelApp(
  id: 'htop',
  category: 'tools',
  installed: true,
  version: '3.3.0',
);

void main() {
  late FakePanels panels;

  setUp(() {
    panels = FakePanels()
      ..apps = const PanelApps(
        supported: true,
        apps: [_nginx, _caddy, _docker, _htop],
      );
  });

  Future<void> pumpApps(WidgetTester tester) =>
      pumpOpsPage(tester, panels, const PanelAppsView(serverId: 'tokyo'));

  testWidgets('apps are listed by category with their status and version', (
    tester,
  ) async {
    await pumpApps(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelAppCategoryWeb), findsOneWidget);
    expect(find.text(l.panelAppCategoryContainer), findsOneWidget);
    expect(find.text(l.panelAppCategoryTools), findsOneWidget);
    expect(find.text('${l.running} · 1.24.0'), findsOneWidget);
    expect(find.text(l.panelAppStatusNotInstalled), findsOneWidget);
    expect(find.text('${l.panelAppStatusStopped} · 26.1.5'), findsOneWidget);
    expect(find.text('${l.panelAppStatusInstalled} · 3.3.0'), findsOneWidget);
    expect(find.text(l.panelAppSource), findsOneWidget);
    expect(panels.calls, contains('apps'));
  });

  testWidgets('the agents sit under their own category, named and described', (
    tester,
  ) async {
    panels.apps = panels.apps.copyWith(
      apps: [
        ...panels.apps.apps,
        const PanelApp(id: 'claude-code', category: 'ai'),
        const PanelApp(id: 'codex', category: 'ai'),
        const PanelApp(id: 'hermes-agent', category: 'ai'),
        const PanelApp(id: 'openclaw', category: 'ai'),
      ],
    );
    await pumpApps(tester);
    final l = currentAppLocalizations;

    await tester.scrollUntilVisible(find.text('OpenClaw'), 200);
    expect(find.text(l.panelAppCategoryAi), findsOneWidget);
    for (final (name, description) in [
      ('Claude Code', l.panelAppDescClaudeCode),
      ('Codex', l.panelAppDescCodex),
      ('Hermes Agent', l.panelAppDescHermesAgent),
      ('OpenClaw', l.panelAppDescOpenclaw),
    ]) {
      await tester.scrollUntilVisible(find.text(name), 200);
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.text(description), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Fail2Ban is named and described among the tools', (
    tester,
  ) async {
    panels.apps = panels.apps.copyWith(
      apps: [
        ...panels.apps.apps,
        const PanelApp(id: 'fail2ban', category: 'tools', service: true),
      ],
    );
    await pumpApps(tester);

    await tester.scrollUntilVisible(find.text('Fail2Ban'), 200);
    await tester.tap(find.text('Fail2Ban'));
    await tester.pumpAndSettle();
    expect(
      find.text(currentAppLocalizations.panelAppDescFail2ban),
      findsOneWidget,
    );
  });

  testWidgets('an install runs as a job whose progress and end are shown', (
    tester,
  ) async {
    await pumpApps(tester);
    final l = currentAppLocalizations;

    await tester.tap(find.text('Caddy'));
    await tester.pumpAndSettle();
    expect(find.text(l.panelAppDescCaddy), findsOneWidget);

    final started = DateTime.utc(2026, 12, 7, 9);
    panels.apps = panels.apps.copyWith(
      job: PanelAppJob(
        app: 'caddy',
        action: 'install',
        startedAt: started,
        log: const ['Reading package lists...', 'Unpacking caddy'],
      ),
    );
    await tester.tap(find.text(l.panelAppInstall));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(panels.calls, contains('app caddy install'));
    expect(find.text(l.panelAppBusyInstall), findsOneWidget);
    expect(
      find.text('Reading package lists...\nUnpacking caddy'),
      findsOneWidget,
    );

    panels.apps = PanelApps(
      supported: true,
      apps: [
        _nginx,
        _caddy.copyWith(installed: true, status: 'running', version: '2.6.2'),
        _docker,
        _htop,
      ],
      job: PanelAppJob(
        app: 'caddy',
        action: 'install',
        state: 'done',
        startedAt: started,
        endedAt: started.add(const Duration(seconds: 20)),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text(l.panelAppDoneInstall('Caddy')), findsWidgets);
    expect(find.text(l.running), findsOneWidget);
    expect(find.text('2.6.2'), findsOneWidget);
  });

  testWidgets('uninstalling asks first and says what is lost', (tester) async {
    await pumpApps(tester);
    final l = currentAppLocalizations;

    await rightClick(tester, find.text('Docker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.panelAppUninstall));
    await tester.pumpAndSettle();

    expect(find.text(l.panelAppRemoveConfirm('Docker')), findsOneWidget);
    await tapDialogButton(tester, l.cancel);
    expect(panels.calls, isNot(contains('app docker remove')));

    await rightClick(tester, find.text('Docker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.panelAppUninstall));
    await tester.pumpAndSettle();
    await tapDialogButton(tester, l.panelAppUninstall);

    expect(panels.calls, contains('app docker remove'));
  });

  testWidgets('stopping a running app is confirmed on its page', (
    tester,
  ) async {
    await pumpApps(tester);
    final l = currentAppLocalizations;

    await tester.tap(find.text('Nginx'));
    await tester.pumpAndSettle();
    expect(find.text(l.restart), findsOneWidget);
    expect(find.text(l.panelAppStart), findsNothing);

    await tester.tap(find.text(l.panelAppStop));
    await tester.pumpAndSettle();
    expect(find.text(l.panelAppStopConfirm('Nginx')), findsOneWidget);
    await tapDialogButton(tester, l.panelAppStop);

    expect(panels.calls, contains('app nginx stop'));
  });

  testWidgets('a port another program holds reads as such', (tester) async {
    await pumpApps(tester);
    final l = currentAppLocalizations;
    panels.nextChangeFailure = const PanelException(
      status: 409,
      code: 'conflict',
      message: 'hostapps: port 80 is already in use',
      field: 'port',
    );

    await tester.tap(find.text('Caddy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.panelAppInstall));
    await tester.pumpAndSettle();

    expect(find.text(l.panelAppPortTaken(80)), findsOneWidget);
  });

  testWidgets('a server that cannot manage apps says why', (tester) async {
    panels.apps = const PanelApps(reason: 'root', apps: [_caddy, _htop]);
    await pumpApps(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelAppUnsupported), findsOneWidget);
    expect(find.text(l.panelAppUnsupportedRoot), findsOneWidget);
    expect(find.text(l.panelAppDescCaddy), findsOneWidget);
    expect(find.text(l.panelAppSource), findsNothing);

    await tester.tap(find.text('Caddy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.panelAppInstall));
    await tester.pumpAndSettle();

    expect(panels.calls, isNot(contains('app caddy install')));
  });

  testWidgets('a failed load offers a retry', (tester) async {
    panels.failures[opsServer.name] = const PanelException(
      status: 500,
      code: 'internal',
    );
    await pumpApps(tester);
    final l = currentAppLocalizations;

    expect(find.text(l.panelLoadFailed), findsOneWidget);
    expect(find.text(l.panelInternalError), findsOneWidget);

    panels.failures.clear();
    await tester.tap(find.text(l.retry));
    await tester.pumpAndSettle();

    expect(find.text('Nginx'), findsOneWidget);
  });
}
