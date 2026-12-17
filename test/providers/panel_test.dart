import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/misc.dart' show ProviderListenable;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yaml/yaml.dart';

import '../helpers/app_paths.dart';
import '../helpers/fake_panel.dart';
import '../helpers/preferences.dart';
import '../helpers/test_profiles.dart';

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

class _RecordingSetupAction extends SetupAction {
  var applies = 0;

  @override
  void applyProfileDebounce({bool silence = false, bool force = false}) =>
      applies++;
}

const _token = fakePanelToken;
const _otherToken = 'mtx_U2Vjb25kVG9rZW5Gb3JUaGVTYW1lUGFuZWxfX18';
const _presented = fakePanelCertificate;

PanelPairing _pairing({String token = _token, String fingerprint = ''}) =>
    PanelPairing(
      url: 'https://panel.example.com/mintyx',
      token: token,
      name: 'Tokyo',
      fingerprint: fingerprint,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;
  late FakeSecretStore store;
  late FakePanels panels;
  late _MockCoreHandlerInterface core;

  setUpAll(() async {
    home = Directory.systemTemp.createTempSync('myntra-panel-provider-');
    await useAppPaths(home);
  });

  tearDownAll(() {
    if (home.existsSync()) {
      home.deleteSync(recursive: true);
    }
  });

  ProviderContainer buildContainer({List<Profile> profiles = const []}) {
    final container = ProviderContainer(
      overrides: [
        ...panels.overrides(store),
        profilesProvider.overrideWith(() => TestProfiles(profiles)),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        setupActionProvider.overrideWith(_RecordingSetupAction.new),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    return container;
  }

  setUp(() async {
    store = FakeSecretStore();
    panels = FakePanels();
    core = _MockCoreHandlerInterface();
    when(() => core.validateConfig(any())).thenAnswer((_) async => null);
    await mockPreferences();
  });

  Future<String> savedPreferences() async {
    final raw = await SharedPreferences.getInstance();
    return [for (final key in raw.getKeys()) '$key=${raw.get(key)}'].join('\n');
  }

  test('a pinned panel is saved without its token, which goes to the '
      'credential store', () async {
    final container = buildContainer();
    container.read(panelServersProvider);
    await pumpEventQueue();

    final server = await container
        .read(panelActionsProvider.notifier)
        .pair(
          _pairing(fingerprint: _presented),
          trustCertificate: (_) => fail('a pinned panel asks nothing'),
        );
    await pumpEventQueue();

    expect(server, isNotNull);
    expect(server!.fingerprint, _presented);
    expect(store.secrets, {server.id: _token});
    expect(container.read(panelServersProvider), [server]);
    expect(await preferences.getPanelServers(), [server]);
    final saved = await savedPreferences();
    expect(saved, contains('panel.example.com'));
    expect(saved, isNot(contains('mtx_')));
    expect(panels.apis.single.closed, isTrue);
  });

  test('an untrusted certificate is pinned once the user trusts it', () async {
    final container = buildContainer();
    final asked = <String>[];

    final server = await container
        .read(panelActionsProvider.notifier)
        .pair(
          _pairing(),
          trustCertificate: (fingerprint) async {
            asked.add(fingerprint);
            return true;
          },
        );

    expect(asked, [_presented]);
    expect(server?.fingerprint, _presented);
    expect(store.secrets.values, [_token]);
  });

  test('declining the certificate stores nothing', () async {
    final container = buildContainer();

    final server = await container
        .read(panelActionsProvider.notifier)
        .pair(_pairing(), trustCertificate: (_) async => false);

    expect(server, isNull);
    expect(store.secrets, isEmpty);
    expect(container.read(panelServersProvider), isEmpty);
  });

  test('a certificate other than the pinned one is refused without '
      'asking', () async {
    final container = buildContainer();

    await expectLater(
      container
          .read(panelActionsProvider.notifier)
          .pair(
            _pairing(fingerprint: 'a' * 64),
            trustCertificate: (_) => fail('a pin is never overridden'),
          ),
      throwsA(
        isA<PanelCertificateException>().having(
          (e) => e.changed,
          'changed',
          true,
        ),
      ),
    );
    expect(store.secrets, isEmpty);
    expect(container.read(panelServersProvider), isEmpty);
  });

  test('a token the panel refuses is not stored', () async {
    panels.failures['Tokyo'] = const PanelException(
      status: 401,
      code: 'unauthorized',
    );
    final container = buildContainer();

    await expectLater(
      container
          .read(panelActionsProvider.notifier)
          .pair(
            _pairing(fingerprint: _presented),
            trustCertificate: (_) async => true,
          ),
      throwsA(isA<PanelException>()),
    );
    expect(store.secrets, isEmpty);
    expect(container.read(panelServersProvider), isEmpty);
  });

  test('pairing the same address again replaces its token in place', () async {
    final container = buildContainer();
    final actions = container.read(panelActionsProvider.notifier);
    final first = await actions.pair(
      _pairing(fingerprint: _presented),
      trustCertificate: (_) async => true,
    );
    final second = await actions.pair(
      _pairing(token: _otherToken, fingerprint: _presented),
      trustCertificate: (_) async => true,
      replaceCertificate: (_, _) => fail('the same certificate asks nothing'),
    );

    expect(second!.id, first!.id);
    expect(store.secrets, {first.id: _otherToken});
    expect(container.read(panelServersProvider), hasLength(1));
  });

  group('an added address', () {
    late ProviderContainer container;
    late PanelActions actions;
    late List<(String, String, String)> asked;

    Future<PanelServer> add(String fingerprint) async {
      container = buildContainer();
      final servers = container.read(panelServersProvider.notifier);
      await servers.ensureLoaded();
      final added = PanelServer(
        id: 'tokyo',
        name: 'Home',
        url: _pairing().url,
        fingerprint: fingerprint,
      );
      await servers.putPaired(added);
      await store.write(added.id, _otherToken);
      actions = container.read(panelActionsProvider.notifier);
      asked = [];
      return added;
    }

    PanelCertificateReplacePrompt answer(bool replace) => (server, pin) {
      asked.add((server.id, server.fingerprint, pin));
      return Future.value(replace);
    };

    test('sends and changes nothing for a link with another certificate '
        'until the user replaces it', () async {
      final added = await add('a' * 64);

      final kept = await actions.pair(
        _pairing(fingerprint: _presented),
        trustCertificate: (_) => fail('a pinned link asks nothing'),
        replaceCertificate: answer(false),
      );
      final unasked = await actions.pair(
        _pairing(fingerprint: _presented),
        trustCertificate: (_) => fail('a pinned link asks nothing'),
      );

      expect(kept, isNull);
      expect(unasked, isNull);
      expect(asked, [('tokyo', 'a' * 64, _presented)]);
      expect(panels.calls, isEmpty);
      expect(store.secrets, {'tokyo': _otherToken});
      expect(container.read(panelServersProvider), [added]);
      expect(await preferences.getPanelServers(), [added]);

      final replaced = await actions.pair(
        _pairing(fingerprint: _presented),
        trustCertificate: (_) => fail('a pinned link asks nothing'),
        replaceCertificate: answer(true),
      );

      expect(asked, hasLength(2));
      expect(asked.last, ('tokyo', 'a' * 64, _presented));
      expect(panels.calls, ['status']);
      expect(replaced!.id, 'tokyo');
      expect(replaced.fingerprint, _presented);
      expect(store.secrets, {'tokyo': _token});
    });

    test('keeps its pin when paired again by hand', () async {
      await add(_presented);

      final paired = await actions.pair(
        _pairing(),
        trustCertificate: (_) => fail('the pinned certificate asks nothing'),
        replaceCertificate: (_, _) => fail('the same certificate asks nothing'),
      );

      expect(paired!.fingerprint, _presented);
      expect(
        container.read(panelServersProvider).single.fingerprint,
        _presented,
      );
      expect(store.secrets, {'tokyo': _token});
    });

    test('paired by hand after its certificate changed pins the new one only '
        'once the user replaces it', () async {
      final added = await add('a' * 64);

      final kept = await actions.pair(
        _pairing(),
        trustCertificate: (_) => fail('an added panel asks to replace'),
        replaceCertificate: answer(false),
      );

      expect(kept, isNull);
      expect(asked, [('tokyo', 'a' * 64, _presented)]);
      expect(panels.calls, isEmpty);
      expect(store.secrets, {'tokyo': _otherToken});
      expect(container.read(panelServersProvider), [added]);

      final replaced = await actions.pair(
        _pairing(),
        trustCertificate: (_) => fail('an added panel asks to replace'),
        replaceCertificate: answer(true),
      );

      expect(panels.calls, ['status']);
      expect(replaced!.fingerprint, _presented);
      expect(store.secrets, {'tokyo': _token});
    });

    test('the system trusted asks before pinning a certificate it does not '
        'trust', () async {
      await add('');

      final replaced = await actions.pair(
        _pairing(),
        trustCertificate: (_) => fail('an added panel asks to replace'),
        replaceCertificate: answer(true),
      );

      expect(asked, [('tokyo', '', _presented)]);
      expect(replaced!.fingerprint, _presented);
    });
  });

  test('a group stays on this device and outlives pairing the server '
      'again', () async {
    final container = buildContainer();
    final actions = container.read(panelActionsProvider.notifier);
    final servers = container.read(panelServersProvider.notifier);
    final first = await actions.pair(
      _pairing(fingerprint: _presented),
      trustCertificate: (_) async => true,
    );

    await servers.setGroup(first!.id, 'Asia');
    final second = await actions.pair(
      _pairing(token: _otherToken, fingerprint: _presented),
      trustCertificate: (_) async => true,
    );

    expect(second!.group, 'Asia');
    expect(container.read(panelServersProvider), [second]);
    expect(await preferences.getPanelServers(), [second]);

    await servers.setGroup(first.id, '');
    expect((await preferences.getPanelServers()).single.group, isEmpty);
  });

  test('pairing a direct server again keeps its visitors\' profiles and a '
      'group set while it waits on the panel', () async {
    final container = buildContainer();
    final actions = container.read(panelActionsProvider.notifier);
    final servers = container.read(panelServersProvider.notifier);
    final first = await actions.pair(
      _pairing(fingerprint: _presented),
      trustCertificate: (_) async => true,
    );
    await servers.updateServer(
      first!.id,
      (server) => server.copyWith(group: 'Asia', visitorProfiles: {3: 7}),
    );

    final request = '${first.name} status';
    final gate = panels.gates[request] = Completer<void>();
    final again = actions.pair(
      _pairing(token: _otherToken, fingerprint: _presented),
      trustCertificate: (_) async => true,
    );
    while (!panels.requests.contains(request)) {
      await Future<void>.delayed(Duration.zero);
    }
    await servers.setGroup(first.id, 'Europe');
    gate.complete();
    final second = await again;

    expect(second!.group, 'Europe');
    expect(second.visitorProfiles, {3: 7});
    expect(await preferences.getPanelServers(), [second]);
  });

  test('a pairing the panel list cannot save leaves the credential store as '
      'it was', () async {
    final saving = await mockRefusingPreferences();
    final container = buildContainer();
    final actions = container.read(panelActionsProvider.notifier);
    final first = await actions.pair(
      _pairing(fingerprint: _presented),
      trustCertificate: (_) async => true,
    );
    saving.refuse = true;

    await expectLater(
      actions.pair(
        _pairing(token: _otherToken, fingerprint: _presented),
        trustCertificate: (_) async => true,
      ),
      throwsA(isA<PanelListSaveException>()),
    );
    await expectLater(
      actions.pair(
        const PanelPairing(
          url: 'https://osaka.example.com',
          token: _otherToken,
          name: 'Osaka',
          fingerprint: _presented,
        ),
        trustCertificate: (_) async => true,
      ),
      throwsA(isA<PanelListSaveException>()),
    );

    expect(store.secrets, {first!.id: _token});
    expect(container.read(panelServersProvider), [first]);
  });

  test(
    'removing a panel deletes its token and per-server preferences too',
    () async {
      final container = buildContainer();
      container.read(panelServersProvider);
      await pumpEventQueue();
      final actions = container.read(panelActionsProvider.notifier);
      final server = await actions.pair(
        _pairing(fingerprint: _presented),
        trustCertificate: (_) async => true,
      );
      await preferences.savePanelLineRegion(server!.id, 'jp');
      await preferences.savePanelLineRegion('osaka', 'kr');
      await preferences.savePanelWindowLayout(server.id, [
        {'app': 'lines'},
      ]);
      await preferences.savePanelWindowLayout('osaka', [
        {'app': 'lines'},
      ]);

      await actions.remove(server);
      await pumpEventQueue();

      expect(store.secrets, isEmpty);
      expect(container.read(panelServersProvider), isEmpty);
      expect(await preferences.getPanelServers(), isEmpty);
      expect(await preferences.getPanelLineRegion(server.id), isNull);
      expect(await preferences.getPanelLineRegion('osaka'), 'kr');
      expect(await preferences.getPanelWindowLayout(server.id), isEmpty);
      expect(await preferences.getPanelWindowLayout('osaka'), hasLength(1));
    },
  );

  test('the overview reads the token from the credential store', () async {
    final container = buildContainer();
    final server = await container
        .read(panelActionsProvider.notifier)
        .pair(
          _pairing(fingerprint: _presented),
          trustCertificate: (_) async => true,
        );

    final overview = await container.read(
      panelOverviewProvider(server!.id).future,
    );

    expect(overview.status.lineCount, 2);
    expect(overview.engine.running, isTrue);
    expect(panels.apis.last.token, _token);
  });

  test('a server whose token is gone reports it', () async {
    final container = buildContainer();
    final server = await container
        .read(panelActionsProvider.notifier)
        .pair(
          _pairing(fingerprint: _presented),
          trustCertificate: (_) async => true,
        );
    store.secrets.clear();
    container.invalidate(panelApiProvider(server!.id));

    await expectLater(
      container.read(panelOverviewProvider(server.id).future),
      throwsA(isA<PanelTokenMissingException>()),
    );
  });

  group('a change reloads every area it reaches', () {
    late ProviderContainer container;
    late String id;
    late List<ProviderListenable<Future<Object?>>> areas;

    Future<void> loadAll() =>
        Future.wait([for (final area in areas) container.read(area)]);

    Future<Set<String>> callsAfter(Future<Object?> Function() change) async {
      panels.calls.clear();
      await change();
      await loadAll();
      return panels.calls.toSet();
    }

    PanelAdmin admin() => container.read(panelAdminProvider.notifier);

    setUp(() async {
      panels
        ..lines = const [
          PanelLine(id: 1, name: 'Tokyo REALITY', exitId: 7),
          PanelLine(id: 2, name: 'Tokyo Hysteria2'),
        ]
        ..visitors = const [
          PanelVisitor(id: 3, name: 'Alice', lineIds: [1, 2], exitId: 7),
        ]
        ..exits = const [PanelExit(id: 7, name: 'Osaka relay')]
        ..rules = const PanelRules(
          rules: [
            PanelRule(
              id: 9,
              clientIds: [3],
              lineIds: [1],
              action: 'exit',
              exitId: 7,
            ),
          ],
          fallbackExitId: 7,
        );
      container = buildContainer();
      final server = await container
          .read(panelActionsProvider.notifier)
          .pair(
            _pairing(fingerprint: _presented),
            trustCertificate: (_) async => true,
          );
      id = server!.id;
      areas = [
        panelLineListProvider(id).future,
        panelOverviewProvider(id).future,
        panelVisitorsProvider(id).future,
        panelRulesProvider(id).future,
        panelRoutingProvider(id).future,
        panelReachStatusProvider(id).future,
        panelExitsProvider(id).future,
        panelExitLatenciesProvider(id).future,
        panelSettingsProvider(id).future,
        panelShareProvider(id, 3).future,
        panelRemoteLinesProvider(id, 3).future,
      ];
      for (final area in areas) {
        container.listen(area, (_, _) {});
      }
      await loadAll();
    });

    test('deleting a line takes it off visitors and rules', () async {
      final calls = await callsAfter(() => admin().deleteLine(id, 1));

      expect(calls, {
        'deleteLine 1',
        'lines',
        'status',
        'engine',
        'routing',
        'reachStatus',
        'share 3',
        'visitors',
        'rules',
      });
      final visitors = await container.read(panelVisitorsProvider(id).future);
      expect(visitors.single.lineIds, [2]);
      final rules = await container.read(panelRulesProvider(id).future);
      expect(rules.rules.single.lineIds, isEmpty);
    });

    test('deleting a visitor takes it off rules', () async {
      final calls = await callsAfter(() => admin().deleteVisitor(id, 3));

      expect(calls, {
        'deleteVisitor 3',
        'visitors',
        'status',
        'engine',
        'share 3',
        'remoteLines 3',
        'rules',
      });
      final rules = await container.read(panelRulesProvider(id).future);
      expect(rules.rules.single.clientIds, isEmpty);
    });

    test('unlinking an exit sends its lines and visitors straight out and '
        'turns off the rules that used it', () async {
      final calls = await callsAfter(
        () => admin().deleteExit(id, 7, unlink: true),
      );

      expect(calls, {
        'deleteExit 7 unlink',
        'exits',
        'routing',
        'lines',
        'exitLatencies',
        'visitors',
        'status',
        'engine',
        'share 3',
        'rules',
      });
      final (:lines, firewall: _) = await container.read(
        panelLineListProvider(id).future,
      );
      expect(lines.map((line) => line.exitId), [null, null]);
      final visitors = await container.read(panelVisitorsProvider(id).future);
      expect(visitors.single.exitId, isNull);
      final rules = await container.read(panelRulesProvider(id).future);
      expect(rules.fallbackExitId, isNull);
      expect(rules.rules.single.enabled, isFalse);
      expect(rules.rules.single.exitId, isNull);
    });

    test('routing reloads lines and exits', () async {
      final calls = await callsAfter(
        () => admin().updateRouting(
          id,
          const PanelRouting(lines: [PanelLineRoute(id: 2, exitId: 7)]),
        ),
      );

      expect(calls, {
        'updateRouting',
        'exits',
        'routing',
        'lines',
        'exitLatencies',
      });
    });

    test(
      'settings reload share links, reachability and visitor resets',
      () async {
        final calls = await callsAfter(
          () => admin().updateSettings(id, const PanelSettings()),
        );

        expect(calls, {
          'updateSettings',
          'settings',
          'share 3',
          'reachStatus',
          'visitors',
        });
      },
    );

    test('switching a line off reloads what any line change does', () async {
      final calls = await callsAfter(
        () => admin().setLineEnabled(id, 2, false),
      );

      expect(calls, {
        'line 2 false',
        'lines',
        'status',
        'engine',
        'routing',
        'reachStatus',
        'share 3',
      });
      final (:lines, firewall: _) = await container.read(
        panelLineListProvider(id).future,
      );
      expect(lines.last.enabled, isFalse);
    });

    test('a change the panel refuses still reloads what it may have '
        'touched', () async {
      panels
        ..calls.clear()
        ..nextChangeFailure = const PanelException(
          status: 502,
          code: 'engine',
          message: 'xray exited',
        );

      await expectLater(
        admin().deleteLine(id, 1),
        throwsA(isA<PanelException>()),
      );
      await loadAll();

      expect(
        panels.calls.toSet(),
        containsAll(['lines', 'visitors', 'rules', 'routing', 'reachStatus']),
      );
      final visitors = await container.read(panelVisitorsProvider(id).future);
      expect(visitors.single.lineIds, [1, 2]);
    });
  });

  group('SSH inbox pairing and tunnel subscriptions', () {
    const linkA = 'vless://aaa@203.0.113.7:443#Tokyo-VLESS';
    const linkB = 'hysteria2://bbb@203.0.113.7:8443#Tokyo-HY2';

    PairingRequest sshRequest({
      String name = 'Tokyo',
      String host = '203.0.113.7',
      int port = 22,
      String token = _token,
      String? privateKey,
      List<String> links = const [linkA],
    }) => PairingRequest(
      id: '0123456789abcdef0123456789abcdef',
      createdAt: DateTime.utc(2026, 12, 6, 10, 0, 0),
      name: name,
      sshHost: host,
      sshPort: port,
      sshUser: 'mintyx-link',
      sshHostKey: fakeSshHostKey,
      sshPrivateKey: privateKey ?? fakeSshPrivateKey,
      panelAddress: '127.0.0.1:8088',
      panelToken: token,
      links: links,
    );

    test('pairs an SSH server, stores token and private key together, keeps '
        'preferences secret-free, updates same host+port in place, and dedupes '
        'nodes', () async {
      when(() => core.decodeShareLinks([linkA])).thenAnswer(
        (_) async => [
          [
            {
              'name': 'Tokyo-VLESS',
              'type': 'vless',
              'server': '203.0.113.7',
              'port': 443,
            },
          ],
        ],
      );
      when(() => core.decodeShareLinks([linkA, linkB])).thenAnswer(
        (_) async => [
          [
            {
              'name': 'Tokyo-Renamed',
              'type': 'vless',
              'server': '203.0.113.7',
              'port': 443,
            },
          ],
          [
            {
              'name': 'Tokyo-HY2',
              'type': 'hysteria2',
              'server': '203.0.113.7',
              'port': 8443,
            },
          ],
        ],
      );

      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);

      final first = await actions.pairFromInbox(sshRequest());
      expect(first.server.isSsh, isTrue);
      expect(first.importedLinks, 1);

      final savedPrefs = await savedPreferences();
      expect(savedPrefs, contains('203.0.113.7'));
      expect(savedPrefs, isNot(contains('mtx_')));
      expect(savedPrefs, isNot(contains('PRIVATE KEY')));

      final stored = PanelSecrets.decode(store.secrets[first.server.id])!;
      expect(stored.token, _token);
      expect(stored.privateKey, fakeSshPrivateKey);

      final second = await actions.pairFromInbox(
        sshRequest(
          name: 'Tokyo New',
          token: _otherToken,
          privateKey: fakeSshOtherPrivateKey,
          links: const [linkA, linkB],
        ),
      );
      expect(second.server.id, first.server.id);
      expect(second.server.name, 'Tokyo New');
      expect(second.importedLinks, 1);
      expect(container.read(panelServersProvider), hasLength(1));

      final replaced = PanelSecrets.decode(store.secrets[first.server.id])!;
      expect(replaced.token, _otherToken);
      expect(replaced.privateKey, fakeSshOtherPrivateKey);

      final profile = container.read(profilesProvider).single;
      final yaml = loadYaml(await (await profile.file).readAsString()) as Map;
      expect(yaml['proxies'] as List, hasLength(2));
    });

    test('pairing an SSH server again keeps its group', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      final first = await actions.pairFromInbox(sshRequest(links: const []));
      await container
          .read(panelServersProvider.notifier)
          .setGroup(first.server.id, 'Asia');

      final second = await actions.pairFromInbox(
        sshRequest(name: 'Tokyo New', links: const []),
      );

      expect(second.server.id, first.server.id);
      expect(second.server.group, 'Asia');
      expect(container.read(panelServersProvider).single.group, 'Asia');
    });

    test('pairing again under a name that only repeats the host keeps the '
        "server's own name; a name of its own still renames it", () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      final first = await actions.pairFromInbox(sshRequest(links: const []));

      final again = await actions.pairFromInbox(
        sshRequest(name: '203.0.113.7', links: const []),
      );
      expect(again.server.id, first.server.id);
      expect(again.server.name, 'Tokyo');
      expect(container.read(panelServersProvider).single.name, 'Tokyo');

      final renamed = await actions.pairFromInbox(
        sshRequest(name: 'Tokyo New', links: const []),
      );
      expect(renamed.server.name, 'Tokyo New');
      expect(container.read(panelServersProvider).single.name, 'Tokyo New');
    });

    test('the host as name is matched the way the host is', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      await actions.pairFromInbox(
        sshRequest(host: 'Tokyo.Example.com', links: const []),
      );

      final again = await actions.pairFromInbox(
        sshRequest(
          name: 'TOKYO.example.com.',
          host: 'tokyo.example.com',
          links: const [],
        ),
      );

      expect(again.server.name, 'Tokyo');
      expect(container.read(panelServersProvider), hasLength(1));
    });

    test('a new server named after its host keeps that name, and one on '
        'another port is a server of its own', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      await actions.pairFromInbox(sshRequest(links: const []));

      final other = await actions.pairFromInbox(
        sshRequest(name: '203.0.113.7', port: 2222, links: const []),
      );

      expect(other.server.name, '203.0.113.7');
      expect([
        for (final server in container.read(panelServersProvider)) server.name,
      ], unorderedEquals(['Tokyo', '203.0.113.7']));
    });

    group('using a line on this computer', () {
      const line = PanelLine(
        id: 3,
        name: 'Tokyo REALITY',
        protocol: PanelProtocols.reality,
        port: 443,
      );
      const linkC = 'vless://ccc@203.0.113.7:443#Tokyo-REALITY';

      Future<String?> refusal(PanelActions actions, PanelServer server) async {
        try {
          await actions.useLineHere(server, line);
          return null;
        } on MessageException catch (error) {
          return error.message;
        }
      }

      test(
        "adds the line by the Myntra visitor's link, and only once",
        () async {
          when(() => core.decodeShareLinks([linkC])).thenAnswer(
            (_) async => [
              [
                {
                  'name': 'Tokyo-REALITY',
                  'type': 'vless',
                  'server': '203.0.113.7',
                  'port': 443,
                },
              ],
            ],
          );
          panels
            ..visitors = const [
              PanelVisitor(id: 1, name: 'Alice'),
              PanelVisitor(id: 2, name: panelDeployerVisitorName),
            ]
            ..shares = {
              1: const PanelShare(
                links: [PanelShareLink(lineId: 3, uri: 'vless://alice@x:443')],
              ),
              2: const PanelShare(
                links: [
                  PanelShareLink(lineId: 1, uri: linkA),
                  PanelShareLink(lineId: 3, uri: linkC),
                ],
              ),
            };
          final container = buildContainer();
          final actions = container.read(panelActionsProvider.notifier);
          final paired = await actions.pairFromInbox(
            sshRequest(links: const []),
          );

          expect(await actions.useLineHere(paired.server, line), isTrue);
          expect(panels.requests, contains('Tokyo share 2'));
          expect(panels.requests, isNot(contains('Tokyo share 1')));
          Future<List<Object?>> proxies() async {
            final profile = container.read(profilesProvider).single;
            final yaml = loadYaml(await (await profile.file).readAsString());
            return [
              for (final proxy in (yaml as Map)['proxies'] as List)
                (proxy as Map)['name'],
            ];
          }

          expect(await proxies(), ['Tokyo-REALITY']);

          expect(await actions.useLineHere(paired.server, line), isFalse);
          expect(await proxies(), ['Tokyo-REALITY']);
        },
      );

      test('says plainly why it cannot, and adds nothing, with no Myntra '
          'visitor, a Myntra visitor kept off the line, or no link Myntra '
          'can use', () async {
        final container = buildContainer();
        final actions = container.read(panelActionsProvider.notifier);
        final paired = await actions.pairFromInbox(sshRequest(links: const []));
        final l = currentAppLocalizations;

        panels.visitors = const [
          PanelVisitor(id: 1, name: 'Alice'),
          PanelVisitor(id: 2, name: 'myntra'),
        ];
        expect(await refusal(actions, paired.server), l.panelLineHereNoVisitor);

        panels.visitors = const [
          PanelVisitor(id: 2, name: panelDeployerVisitorName, lineIds: [1]),
        ];
        expect(
          await refusal(actions, paired.server),
          l.panelLineHereNotAllowed('Tokyo REALITY'),
        );
        expect(
          panels.requests.where((call) => call.contains('share')),
          isEmpty,
        );

        panels
          ..visitors = const [
            PanelVisitor(
              id: 2,
              name: panelDeployerVisitorName,
              lineIds: [1, 3],
            ),
          ]
          ..shares = {
            2: const PanelShare(links: [PanelShareLink(lineId: 1, uri: linkA)]),
          };
        expect(
          await refusal(actions, paired.server),
          l.panelLineHereNoLink('Tokyo REALITY'),
        );

        panels.shares = {
          2: const PanelShare(
            links: [PanelShareLink(lineId: 3, uri: 'https://203.0.113.7/sub')],
          ),
        };
        expect(
          await refusal(actions, paired.server),
          l.panelLineHereNoLink('Tokyo REALITY'),
        );

        final asked = panels.requests.length;
        await expectLater(
          actions.useLineHere(
            paired.server,
            const PanelLine(
              id: 4,
              name: 'SSH',
              protocol: PanelProtocols.forward,
              port: 2222,
            ),
          ),
          throwsA(
            isA<MessageException>().having(
              (error) => error.message,
              'message',
              l.panelLineHereNoLink('SSH'),
            ),
          ),
        );
        expect(panels.requests, hasLength(asked));
        expect(container.read(profilesProvider), isEmpty);
      });
    });

    /// Lets [pending] run until the fake panel holds its status call.
    Future<void> untilAsked(String request) async {
      while (!panels.requests.contains(request)) {
        await Future<void>.delayed(Duration.zero);
      }
    }

    test('a group set while pairing again waits on the panel stands', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      final servers = container.read(panelServersProvider.notifier);
      final first = await actions.pairFromInbox(sshRequest(links: const []));
      await servers.updateServer(
        first.server.id,
        (server) => server.copyWith(group: 'Asia', visitorProfiles: {3: 7}),
      );

      final gate = panels.gates['Tokyo New status'] = Completer<void>();
      final again = actions.pairFromInbox(
        sshRequest(name: 'Tokyo New', links: const []),
      );
      await untilAsked('Tokyo New status');
      await servers.setGroup(first.server.id, 'Europe');
      gate.complete();
      final second = await again;

      expect(second.server.name, 'Tokyo New');
      expect(second.server.group, 'Europe');
      expect(second.server.visitorProfiles, {3: 7});
      expect(container.read(panelServersProvider), [second.server]);
      expect(await preferences.getPanelServers(), [second.server]);
    });

    test('a failed import puts the server back as it was, but for a group '
        'set meanwhile', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      final servers = container.read(panelServersProvider.notifier);
      final first = await actions.pairFromInbox(sshRequest(links: const []));
      final importing = Completer<void>();
      when(() => core.decodeShareLinks([linkA])).thenAnswer((_) async {
        await importing.future;
        return const [[]];
      });

      final again = actions.pairFromInbox(sshRequest(name: 'Tokyo New'));
      await untilAsked('Tokyo New status');
      while (container.read(panelServersProvider).single.name != 'Tokyo New') {
        await Future<void>.delayed(Duration.zero);
      }
      await servers.setGroup(first.server.id, 'Europe');
      importing.complete();
      await expectLater(again, throwsA(isA<PairingInboxException>()));

      final listed = container.read(panelServersProvider).single;
      expect(listed.name, 'Tokyo');
      expect(listed.group, 'Europe');
      expect((await preferences.getPanelServers()).single, listed);
    });

    test('rolls back secrets and server list when node import fails', () async {
      when(
        () => core.decodeShareLinks([linkA]),
      ).thenAnswer((_) async => const [[]]);
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);

      await expectLater(
        actions.pairFromInbox(sshRequest()),
        throwsA(
          isA<PairingInboxException>().having(
            (e) => e.code,
            'code',
            PairingErrorCode.import,
          ),
        ),
      );
      expect(store.secrets, isEmpty);
      expect(container.read(panelServersProvider), isEmpty);
    });

    test('imports SSH visitor subscription through tunnel as a local profile '
        'and refreshes it in place when no public base URL is set', () async {
      final container = buildContainer();
      final actions = container.read(panelActionsProvider.notifier);
      final paired = await actions.pairFromInbox(sshRequest(links: const []));
      const visitor = PanelVisitor(id: 3, name: 'Myntra');

      final added = await actions.importVisitor(paired.server, visitor);
      expect(added, isTrue);
      final profile = container.read(profilesProvider).single;
      expect(profile.type, ProfileType.file);
      expect(profile.url, isEmpty);
      expect(profile.label, 'Tokyo · Myntra');
      expect(await (await profile.file).readAsString(), contains('Tokyo'));

      final updatedServer = container.read(
        panelServerProvider(paired.server.id),
      )!;
      expect(updatedServer.visitorProfiles, {3: profile.id});
      expect(await actions.importVisitor(updatedServer, visitor), isFalse);

      panels.subscriptionBody =
          'proxies:\n  - name: Tokyo-V2\n    type: vless\n';
      await actions.refreshVisitorSubscription(updatedServer, visitor);
      expect(container.read(profilesProvider), hasLength(1));
      expect(await (await profile.file).readAsString(), contains('Tokyo-V2'));

      panels.subscriptionBody =
          'proxies:\n  - name: Tokyo-V3\n    type: vless\n';
      expect(await actions.refreshLocalSubscriptions(updatedServer), 1);
      expect(await (await profile.file).readAsString(), contains('Tokyo-V3'));
    });

    test(
      'uses public URL import when panel settings set subscriptionBaseUrl',
      () async {
        final addedLinks = <String>[];
        final container = ProviderContainer(
          overrides: [
            ...panels.overrides(store),
            profilesProvider.overrideWith(TestProfiles.new),
            coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
            profilesActionProvider.overrideWith(
              () => _CapturingProfilesAction(addedLinks),
            ),
          ],
        );
        addTearDown(container.dispose);
        globalState.container = container;
        panels.settings = const PanelSettings(
          subscriptionBaseUrl: 'https://sub.example.com',
        );
        final actions = container.read(panelActionsProvider.notifier);
        final paired = await actions.pairFromInbox(sshRequest(links: const []));

        final added = await actions.importVisitor(
          paired.server,
          const PanelVisitor(id: 7, name: 'Alice'),
        );
        expect(added, isTrue);
        expect(addedLinks, ['https://sub.example.com/sub/t7?format=myntra']);
      },
    );
  });

  group('the token and private key stay out of', () {
    test('the app log', () {
      final printed = <String>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
      addTearDown(() => debugPrint = original);

      commonPrint.log('request Authorization: Bearer $_token');
      commonPrint.log(
        'pair myntra://panel?url=https%3A%2F%2Fa.b&token=$_token',
      );
      commonPrint.log('ssh key: $fakeSshPrivateKey');

      expect(printed, hasLength(3));
      final joined = printed.join('\n');
      expect(joined, isNot(contains(_token.substring(4))));
      expect(joined, isNot(contains('OPENSSH PRIVATE KEY')));
      expect(joined, isNot(contains('b3BlbnNzaC1rZXktdjE')));
    });

    test('the diagnostics export', () {
      final bytes = diagnosticsArchive((
        summary: 'Myntra panel token $_token\n$fakeSshPrivateKey',
        logs:
            '[APP] Bearer $_token\n[APP] myntra://panel?token=$_token\n'
            '[APP] key=$fakeSshPrivateKey',
        home: null,
      ));
      final archive = ZipDecoder().decodeBytes(bytes);
      for (final name in [diagnosticsSummaryName, diagnosticsLogsName]) {
        final text = utf8.decode(archive.findFile(name)!.content);
        expect(text, isNot(contains(_token.substring(4))), reason: name);
        expect(text, isNot(contains('OPENSSH PRIVATE KEY')), reason: name);
        expect(text, isNot(contains('b3BlbnNzaC1rZXktdjE')), reason: name);
      }
    });

    test('the error banners', () {
      final appLocalizations = currentAppLocalizations;
      const errors = <Object>[
        PanelException(status: 401, code: 'unauthorized'),
        PanelException(status: 403, code: 'forbidden'),
        PanelException(status: 502, code: 'engine', message: 'xray exited'),
        PanelException(status: 404, code: 'not_found'),
        PanelException.notPanel(),
        PanelCertificateException(presented: _presented, pinned: 'ab'),
        PanelCertificateException(presented: _presented),
        PanelTokenMissingException(),
        PanelListSaveException(),
        PanelLineException(PanelLineIssue.outdated),
        PanelLineException(PanelLineIssue.missing),
        PanelLineException(PanelLineIssue.refused, 'Caddy is not installed'),
        PanelSshException(PanelSshIssue.hostKeyMismatch),
        PanelSshException(PanelSshIssue.authFailed),
        PanelSshException(PanelSshIssue.channelFailed),
        PanelSshException(PanelSshIssue.invalidKey),
        PanelSshException(PanelSshIssue.connection),
        SecretStoreException('CredWrite', 0),
      ];
      for (final error in errors) {
        final message = userFacingErrorMessage(error, appLocalizations);
        expect(message, isNotEmpty);
        expect(message, isNot(contains('mtx_')), reason: '$error');
        expect(message, isNot(contains('PRIVATE KEY')), reason: '$error');
      }
    });
  });
}

class _CapturingProfilesAction extends ProfilesAction {
  _CapturingProfilesAction(this.links);

  final List<String> links;

  @override
  Future<void> addProfileFromLink(
    String link, {
    String? label,
    String ageSecretKey = '',
    bool navigate = true,
    bool? directOnboarding,
  }) async {
    links.add(link);
  }
}
