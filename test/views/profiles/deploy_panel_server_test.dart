import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mintyx.dart';
import 'package:fl_clash/common/mintyx_deploy.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/profiles/add_panel_server.dart';
import 'package:fl_clash/views/profiles/deploy_panel_server.dart';
import 'package:fl_clash/views/profiles/panel/settings.dart';
import 'package:fl_clash/views/profiles/panel_server.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_panel.dart';
import '../../helpers/preferences.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

class _FakeDeployRunner implements MintyxDeployRunner {
  MintyxDeployRequest? lastDeployRequest;
  MintyxRepairRequest? lastRepairRequest;
  MintyxUpgradeRequest? lastUpgradeRequest;
  ({String host, int port, String user, MintyxSshAuth auth, bool disableTotp})?
  lastResetRequest;

  Future<MintyxDeployResult> Function(
    MintyxDeployRequest request,
    MintyxStepReport? onStep,
    MintyxHostKeyPrompt? onHostKeyChanged,
    PairingHandler? onPair,
  )?
  onDeploy;

  Future<MintyxRepairResult> Function(
    MintyxRepairRequest request,
    MintyxHostKeyPrompt? onHostKeyChanged,
    PairingHandler onPair,
  )?
  onRepair;

  Future<MintyxUpgradeResult> Function(
    MintyxUpgradeRequest request,
    MintyxHostKeyPrompt? onHostKeyChanged,
  )?
  onUpgrade;

  Future<MintyxResetPasswordResult> Function({
    required String host,
    required int port,
    required String user,
    required MintyxSshAuth auth,
    required bool disableTotp,
    MintyxHostKeyPrompt? onHostKeyChanged,
  })?
  onReset;

  @override
  Future<MintyxDeployResult> deploy(
    MintyxDeployRequest request, {
    MintyxStepReport? onStep,
    MintyxHostKeyPrompt? onHostKeyChanged,
    PairingHandler? onPair,
  }) {
    lastDeployRequest = request;
    return onDeploy!(request, onStep, onHostKeyChanged, onPair);
  }

  @override
  Future<MintyxRepairResult> repairPairing(
    MintyxRepairRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
    required PairingHandler onPair,
  }) {
    lastRepairRequest = request;
    return onRepair!(request, onHostKeyChanged, onPair);
  }

  @override
  Future<MintyxUpgradeResult> upgradeServer(
    MintyxUpgradeRequest request, {
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) {
    lastUpgradeRequest = request;
    return onUpgrade!(request, onHostKeyChanged);
  }

  @override
  Future<MintyxResetPasswordResult> resetPassword({
    required String host,
    int port = 22,
    String user = 'root',
    required MintyxSshAuth auth,
    bool disableTotp = false,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) {
    lastResetRequest = (
      host: host,
      port: port,
      user: user,
      auth: auth,
      disableTotp: disableTotp,
    );
    return onReset!(
      host: host,
      port: port,
      user: user,
      auth: auth,
      disableTotp: disableTotp,
      onHostKeyChanged: onHostKeyChanged,
    );
  }
}

class _NoopProfilesAction extends ProfilesAction {
  final imported = <List<String>>[];

  @override
  Future<int> importShareLinks(List<String> links) async {
    imported.add(links);
    return links.length;
  }
}

PairingRequest _pairingRequestFor({
  required String host,
  required int port,
  required String name,
  List<String> links = const [],
}) {
  return PairingRequest(
    id: '0123456789abcdef0123456789abcdef',
    createdAt: DateTime.utc(2026, 12, 18),
    name: name.isEmpty ? host : name,
    sshHost: host,
    sshPort: port,
    sshUser: 'mintyx-link',
    sshHostKey: fakeSshHostKey,
    sshPrivateKey: fakeSshPrivateKey,
    panelAddress: '127.0.0.1:8088',
    panelToken: fakePanelToken,
    links: links,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeSecretStore store;
  late FakePanels panels;
  late _FakeDeployRunner runner;
  late _NoopProfilesAction profilesAction;

  setUp(() async {
    store = FakeSecretStore();
    panels = FakePanels();
    runner = _FakeDeployRunner();
    profilesAction = _NoopProfilesAction();
    await mockPreferences();
  });

  void useDesktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  String? Function() watchClipboard(WidgetTester tester) {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        switch (call.method) {
          case 'Clipboard.setData':
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
            return null;
          case 'Clipboard.getData':
            return <String, Object?>{'text': fakeSshPrivateKey};
          default:
            return null;
        }
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return () => copied;
  }

  Future<ProviderContainer> mountLauncher(
    WidgetTester tester, {
    List<PanelServer> initialServers = const [],
    Widget Function(BuildContext context)? builder,
  }) async {
    useDesktop(tester);
    if (initialServers.isNotEmpty) {
      await mockPreferences({'panel_servers': json.encode(initialServers)});
    }
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles(const [])),
        profilesActionProvider.overrideWith(() => profilesAction),
        mintyxDeployRunnerProvider.overrideWithValue(runner),
        ...panels.overrides(store),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1280, 960);
    container.read(panelServersProvider);
    await tester.runAsync(pumpEventQueue);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: HostApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('en'),
          builder: (context, child) => wrapAppScopes(context, child!),
          home: Builder(
            builder:
                builder ??
                (context) => Center(
                  child: SkyButton(
                    label: 'open-add-panel',
                    onPressed: () => showAddPanelServerSheet(context),
                  ),
                ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('opens deploy sheet from AddPanelServerForm, shows live step '
      'progress, confirms changed host key, pairs in memory, copies one-time '
      'admin password, and opens the paired server', (tester) async {
    final copied = watchClipboard(tester);
    final openedGuides = <Uri>[];
    final previousLaunch = launchMintyxGuide;
    launchMintyxGuide = (uri) async {
      openedGuides.add(uri);
      return true;
    };
    addTearDown(() => launchMintyxGuide = previousLaunch);

    const existing = PanelServer(
      id: 'existing-tokyo',
      name: 'Old Tokyo',
      transport: PanelTransport.ssh,
      sshHost: '203.0.113.7',
      sshPort: 2222,
      sshUser: 'mintyx-link',
      sshHostKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOld',
      panelAddress: '127.0.0.1:8088',
    );
    final oldKey = fakeEd25519Key(second: true);
    store.secrets[existing.id] = PanelSecrets(
      token: fakePanelToken,
      privateKey: oldKey.privateKeyPem,
    ).encode();

    final deployGate = Completer<void>();
    runner.onDeploy = (request, onStep, onHostKeyChanged, onPair) async {
      onStep?.call(MintyxDeployStep.inspect, MintyxStepStatus.running, '');
      await deployGate.future;
      final trusted = await onHostKeyChanged!(
        host: request.host,
        port: request.port,
        keyType: 'ssh-ed25519',
        fingerprint: 'SHA256:NewHostKeyFingerprint',
        previousFingerprint: 'SHA256:OldHostKeyFingerprint',
      );
      if (!trusted) {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.hostKeyChanged,
          'host key rejected',
        );
      }
      onStep?.call(
        MintyxDeployStep.inspect,
        MintyxStepStatus.done,
        'Linux arm64',
      );
      onStep?.call(MintyxDeployStep.myntra, MintyxStepStatus.running, '');
      final paired = await onPair!(
        _pairingRequestFor(
          host: request.host,
          port: request.port,
          name: request.serverName,
          links: const ['naive+https://u:p@a.test:443#Tokyo'],
        ),
      );
      onStep?.call(MintyxDeployStep.myntra, MintyxStepStatus.done, '');
      return MintyxDeployResult(
        arch: 'arm64',
        alreadyDeployed: false,
        adminUser: 'admin',
        adminPassword: 'OneTimePassword-987654',
        lineName: 'Tokyo REALITY',
        port: 443,
        firewall: 'ufw',
        lineSkipped: false,
        pairedServerId: paired.serverId,
        importedLinks: paired.importedLinks,
        previousTokenRevoked: true,
        previousKeyRemoved: true,
      );
    };

    final container = await mountLauncher(
      tester,
      initialServers: const [existing],
    );
    final l = currentAppLocalizations;

    await tester.tap(find.text('open-add-panel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.mintyxDeployGuide));
    expect(openedGuides, [mintyxQuickStart('en')]);

    await tester.tap(find.text(l.mintyxDeploy));
    await tester.pumpAndSettle();
    expect(find.byType(DeployPanelServerSheet), findsOneWidget);

    final sheet = find.byType(DeployPanelServerSheet);
    Finder sheetFields() =>
        find.descendant(of: sheet, matching: find.byType(TextField));

    await tester.enterText(sheetFields().at(0), '203.0.113.7');
    await tester.enterText(sheetFields().at(1), '2222');
    await tester.enterText(sheetFields().at(2), 'ubuntu');
    await tester.enterText(sheetFields().at(3), 'sudo-secret');

    await tester.tap(
      find.descendant(of: sheet, matching: find.text(l.panelRegionAuto)),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SelectionSheet<String>),
        matching: find.text(l.panelRegionJp),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(sheetFields().at(4), 'Tokyo Edge');
    await tester.enterText(sheetFields().at(5), 'Edge.Example.com.');

    await tester.tap(
      find.descendant(of: sheet, matching: find.text(l.mintyxDeployAction)),
    );
    await tester.pump();

    expect(find.text(l.mintyxStepInspect), findsOneWidget);

    deployGate.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l.mintyxHostKeyChangedTitle), findsOneWidget);
    expect(find.textContaining('SHA256:OldHostKeyFingerprint'), findsOneWidget);
    expect(find.textContaining('SHA256:NewHostKeyFingerprint'), findsOneWidget);
    await tester.tap(find.text(l.replace));
    await tester.pumpAndSettle();

    final req = runner.lastDeployRequest!;
    expect(req.host, '203.0.113.7');
    expect(req.port, 2222);
    expect(req.user, 'ubuntu');
    expect(req.region, 'jp');
    expect(req.serverName, 'Tokyo Edge');
    expect(req.domain, 'edge.example.com');
    expect(req.skipFirstLine, isFalse);
    expect(req.previousPublicKey, oldKey.publicKeyAuthorized);
    expect(req.previousTokenSha256, isNotNull);
    expect(req.auth, isA<MintyxPasswordAuth>());

    expect(find.text('OneTimePassword-987654'), findsOneWidget);
    expect(find.textContaining(l.mintyxPairedStatus), findsOneWidget);

    await tester.tap(find.text(l.mintyxCopyPassword));
    await tester.pump();
    expect(copied(), 'OneTimePassword-987654');

    final pairedServer = container.read(panelServersProvider).single;
    expect(pairedServer.id, 'existing-tokyo');
    expect(pairedServer.name, 'Tokyo Edge');
    expect(profilesAction.imported, [
      ['naive+https://u:p@a.test:443#Tokyo'],
    ]);

    await tester.tap(find.text(l.mintyxOpenServer));
    await tester.pumpAndSettle();

    expect(find.byType(DeployPanelServerSheet), findsNothing);
    expect(find.byType(AddPanelServerForm), findsNothing);
    expect(find.byType(PanelServerView), findsOneWidget);
  });

  testWidgets('preserves and copies one-time adminPassword when a later step '
      'fails with partialResult, and supports SSH private key + advanced '
      'skipFirstLine', (tester) async {
    final copied = watchClipboard(tester);
    runner.onDeploy = (request, onStep, onHostKeyChanged, onPair) async {
      onStep?.call(MintyxDeployStep.setup, MintyxStepStatus.done, '');
      onStep?.call(
        MintyxDeployStep.myntra,
        MintyxStepStatus.failed,
        'sshd forwarding disabled',
      );
      throw const MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'forwarding refused',
        partialResult: MintyxDeployResult(
          arch: 'amd64',
          alreadyDeployed: false,
          adminUser: 'admin',
          adminPassword: 'SavedPartialPassword-42',
          firewall: 'none',
          lineSkipped: true,
        ),
      );
    };

    await mountLauncher(
      tester,
      builder: (context) => Center(
        child: SkyButton(
          label: 'open-deploy',
          onPressed: () => showDeployPanelServerSheet(context),
        ),
      ),
    );
    final l = currentAppLocalizations;

    await tester.tap(find.text('open-deploy'));
    await tester.pumpAndSettle();

    final sheet = find.byType(DeployPanelServerSheet);
    Finder sheetFields() =>
        find.descendant(of: sheet, matching: find.byType(TextField));

    await tester.enterText(sheetFields().at(0), '198.51.100.12');
    await tester.tap(
      find.descendant(of: sheet, matching: find.text(l.mintyxAuthPrivateKey)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: sheet, matching: find.text(l.paste)));
    await tester.pump();

    await tester.enterText(sheetFields().at(4), 'key-pass');

    final sheetScrollable = find
        .descendant(of: sheet, matching: find.byType(Scrollable))
        .first;
    final advancedBtn = find.descendant(
      of: sheet,
      matching: find.text(l.mintyxAdvancedOptions),
    );
    await tester.scrollUntilVisible(
      advancedBtn,
      200,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(advancedBtn);
    await tester.pumpAndSettle();

    final skipToggle = find.descendant(
      of: sheet,
      matching: find.text(l.mintyxSkipFirstLine),
    );
    await tester.scrollUntilVisible(
      skipToggle,
      200,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(skipToggle);
    await tester.pump();

    final deployBtn = find.descendant(
      of: sheet,
      matching: find.text(l.mintyxDeployAction),
    );
    await tester.scrollUntilVisible(
      deployBtn,
      200,
      scrollable: sheetScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(deployBtn);
    await tester.pumpAndSettle();

    final req = runner.lastDeployRequest!;
    expect(req.skipFirstLine, isTrue);
    expect(
      req.auth,
      isA<MintyxKeyAuth>()
          .having((a) => a.privateKeyPem, 'pem', fakeSshPrivateKey.trim())
          .having((a) => a.passphrase, 'passphrase', 'key-pass'),
    );

    final copyBtn = find.descendant(
      of: sheet,
      matching: find.text(l.mintyxCopyPassword),
    );
    await tester.scrollUntilVisible(copyBtn, 200, scrollable: sheetScrollable);
    await tester.pumpAndSettle();
    expect(find.text('SavedPartialPassword-42'), findsOneWidget);
    await tester.tap(copyBtn);
    await tester.pump();
    expect(copied(), 'SavedPartialPassword-42');

    final errNote = find.descendant(
      of: sheet,
      matching: find.text(l.mintyxErrorSshdForwardingDisabled),
    );
    await tester.scrollUntilVisible(errNote, 200, scrollable: sheetScrollable);
    expect(errNote, findsOneWidget);
  });

  test('maps every MintyxDeployErrorCode and step label cleanly', () {
    final l = lookupAppLocalizations(const Locale('en'));
    for (final step in MintyxDeployStep.values) {
      expect(mintyxDeployStepLabel(step, l), isNotEmpty);
    }
    for (final code in MintyxDeployErrorCode.values) {
      expect(
        mintyxDeployErrorMessage(MintyxDeployException(code, 'detail'), l),
        isNotEmpty,
        reason: code.name,
      );
    }
  });

  testWidgets('needsPairing SSH server in PanelServerView offers native '
      'Re-pair server sheet pre-filled with host, port, and name, rotating '
      'credentials in memory', (tester) async {
    final brokenServer = PanelServer(
      id: 'ssh-nagoya',
      name: 'Nagoya',
      transport: PanelTransport.ssh,
      sshHost: '203.0.113.9',
      sshPort: 2202,
      sshUser: 'mintyx-link',
      sshHostKey: fakeSshHostKey,
      panelAddress: '127.0.0.1:8088',
    );
    final oldKey = fakeEd25519Key(second: true);
    store.secrets[brokenServer.id] = PanelSecrets(
      token: fakePanelToken,
      privateKey: oldKey.privateKeyPem,
    ).encode();
    panels.failures['Nagoya'] = const PanelSshException(
      PanelSshIssue.authFailed,
    );

    runner.onRepair = (request, onHostKeyChanged, onPair) async {
      panels.failures.remove('Nagoya');
      final paired = await onPair(
        _pairingRequestFor(
          host: request.host,
          port: request.port,
          name: request.serverName,
        ),
      );
      return MintyxRepairResult(
        serverId: paired.serverId,
        importedLinks: paired.importedLinks,
        panelAddress: '127.0.0.1:8088',
        previousTokenRevoked: true,
        previousKeyRemoved: true,
      );
    };

    await mountLauncher(
      tester,
      initialServers: [brokenServer],
      builder: (_) => PanelServerView(serverId: brokenServer.id),
    );
    final l = currentAppLocalizations;

    expect(find.text(l.panelNeedsPairing), findsOneWidget);
    final repairButton = find.widgetWithText(FilledButton, l.panelRepairServer);
    expect(repairButton, findsOneWidget);

    await tester.tap(repairButton);
    await tester.pumpAndSettle();
    expect(find.byType(RepairPanelServerSheet), findsOneWidget);

    final sheet = find.byType(RepairPanelServerSheet);
    final fields = find.descendant(of: sheet, matching: find.byType(TextField));
    expect(
      tester.widget<TextField>(fields.at(0)).controller!.text,
      '203.0.113.9',
    );
    expect(tester.widget<TextField>(fields.at(1)).controller!.text, '2202');
    expect(tester.widget<TextField>(fields.at(2)).controller!.text, 'root');
    expect(tester.widget<TextField>(fields.at(4)).controller!.text, 'Nagoya');

    await tester.enterText(fields.at(3), 'root-pass');
    await tester.tap(
      find.descendant(of: sheet, matching: find.text(l.mintyxRepairAction)),
    );
    await tester.pumpAndSettle();

    final req = runner.lastRepairRequest!;
    expect(req.host, '203.0.113.9');
    expect(req.port, 2202);
    expect(req.user, 'root');
    expect(req.serverName, 'Nagoya');
    expect(req.noClient, isTrue);
    expect(req.previousPublicKey, oldKey.publicKeyAuthorized);
    expect(req.previousTokenSha256, isNotNull);

    expect(find.byType(RepairPanelServerSheet), findsNothing);
    expect(find.text(l.panelNeedsPairing), findsNothing);
  });

  testWidgets('PanelSettingsView offers Upgrade server components and Reset '
      'admin password for SSH servers', (tester) async {
    final copied = watchClipboard(tester);
    final sshServer = PanelServer(
      id: 'ssh-seoul',
      name: 'Seoul',
      transport: PanelTransport.ssh,
      sshHost: '203.0.113.55',
      sshPort: 22,
      sshUser: 'mintyx-link',
      sshHostKey: fakeSshHostKey,
      panelAddress: '127.0.0.1:8088',
    );
    store.secrets[sshServer.id] = PanelSecrets(
      token: fakePanelToken,
      privateKey: fakeSshPrivateKey,
    ).encode();

    runner.onUpgrade = (request, onHostKeyChanged) async {
      return const MintyxUpgradeResult(
        arch: 'amd64',
        panelDetail: 'v2.2.0 installed',
        xrayDetail: '26.1.18 up to date',
        caddyDetail: '2.10.2 updated',
      );
    };
    runner.onReset =
        ({
          required host,
          required port,
          required user,
          required auth,
          required disableTotp,
          onHostKeyChanged,
        }) async {
          return MintyxResetPasswordResult(
            adminUser: 'admin',
            adminPassword: 'ResetPassword-778899',
            totpDisabled: disableTotp,
          );
        };

    await mountLauncher(
      tester,
      initialServers: [sshServer],
      builder: (_) => const PanelSettingsView(serverId: 'ssh-seoul'),
    );
    final l = currentAppLocalizations;

    final upgradeItem = find.text(l.mintyxUpgradeTitle);
    await tester.scrollUntilVisible(
      upgradeItem,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text(l.panelSettingsMaintenance), findsOneWidget);

    await tester.tap(upgradeItem);
    await tester.pumpAndSettle();
    expect(find.byType(UpgradePanelServerSheet), findsOneWidget);

    final upgradeSheet = find.byType(UpgradePanelServerSheet);
    await tester.enterText(
      find.descendant(of: upgradeSheet, matching: find.byType(TextField)).at(3),
      'root-secret',
    );
    await tester.tap(
      find.descendant(
        of: upgradeSheet,
        matching: find.text(l.mintyxUpgradeUpdateGeo),
      ),
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: upgradeSheet,
        matching: find.text(l.mintyxUpgradeAction),
      ),
    );
    await tester.pumpAndSettle();

    expect(runner.lastUpgradeRequest!.host, '203.0.113.55');
    expect(runner.lastUpgradeRequest!.updateGeo, isTrue);
    expect(find.text('v2.2.0 installed'), findsOneWidget);
    expect(find.text('26.1.18 up to date'), findsOneWidget);
    expect(find.text('2.10.2 updated'), findsOneWidget);

    await tester.tap(
      find.descendant(of: upgradeSheet, matching: find.text(l.done)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(UpgradePanelServerSheet), findsNothing);

    final resetItem = find.text(l.mintyxResetPasswordTitle);
    await tester.ensureVisible(resetItem);
    await tester.pumpAndSettle();
    await tester.tap(resetItem);
    await tester.pumpAndSettle();
    expect(find.byType(ResetPanelPasswordSheet), findsOneWidget);

    final resetSheet = find.byType(ResetPanelPasswordSheet);
    await tester.enterText(
      find.descendant(of: resetSheet, matching: find.byType(TextField)).at(3),
      'root-secret',
    );
    await tester.tap(
      find.descendant(
        of: resetSheet,
        matching: find.text(l.mintyxResetDisableTotp),
      ),
    );
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: resetSheet,
        matching: find.text(l.mintyxResetPasswordAction),
      ),
    );
    await tester.pumpAndSettle();

    expect(runner.lastResetRequest!.host, '203.0.113.55');
    expect(runner.lastResetRequest!.disableTotp, isTrue);
    expect(find.text('ResetPassword-778899'), findsOneWidget);
    expect(find.text(l.mintyxResetTotpDisabledDone), findsOneWidget);

    await tester.tap(find.text(l.mintyxCopyPassword));
    await tester.pump();
    expect(copied(), 'ResetPassword-778899');

    await tester.tap(
      find.descendant(of: resetSheet, matching: find.text(l.done)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ResetPanelPasswordSheet), findsNothing);
  });
}
