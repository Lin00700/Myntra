import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/yaml.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_check.dart';
import 'package:fl_clash/core/desktop/concord_links.dart';
import 'package:fl_clash/core/desktop/concord_session_rpc.dart';
import 'package:fl_clash/core/desktop/concord_service.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/event.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/views/connection/concord_connection.dart';
import 'package:fl_clash/views/connection/concord_session_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod/riverpod.dart';

import '../test/core/desktop/fake_concord_helper.dart';
import '../test/plugins/code_forge/support.dart' show initEditorNative;

void main() {
  if (const String.fromEnvironment('CONCORD_CORE').isEmpty) {
    throw StateError('Run make concord-test');
  }
  late Directory appHome;
  setUpAll(() async {
    appHome = await Directory.systemTemp.createTemp('concord-shell-');
    AppPath.configureConcord(appHome);
  });
  tearDownAll(() => appHome.delete(recursive: true));
  test(
    'switches A → B, fails closed, recovers only on explicit selection',
    _selection,
  );
  test('local HTTP goes through Concord and fails closed after exit', () async {
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    expect(await const ConcordCheck(core).run(), isPositive);
  });
  test('SOCKS5 UDP does not go direct with an HTTP outbound', _rejectUdp);
  test('global mode only leaves through the server picked', _globalMode);
  test('the exit address is asked through the server picked', _exitAddress);
  test('the locked TUN applies without a warning', _lockedTun);
  test('shared Concord controller decodes a node share link', () async {
    final home = await Directory.systemTemp.createTemp('concord-links-');
    addTearDown(() => home.delete(recursive: true));
    final backend = ConcordService(
      const String.fromEnvironment('CONCORD_CORE'),
    );
    addTearDown(backend.close);
    await backend.start();
    await backend.initialize(home.path);
    final decoded = await backend.decodeShareLinks([
      'socks5://127.0.0.1:1080#Local',
    ]);
    expect(decoded.single.single, containsPair('type', 'socks5'));
    expect(decoded.single.single, containsPair('name', 'Local'));
  });
  test('the shell can apply its working config without a profile', () async {
    final home = await Directory.systemTemp.createTemp('concord-shell-');
    addTearDown(() => home.delete(recursive: true));
    final backend = ConcordService(
      const String.fromEnvironment('CONCORD_CORE'),
    );
    addTearDown(backend.close);
    await backend.start();
    await backend.initialize(home.path);
    final port = await reserveLoopbackPort();
    await File(p.join(home.path, 'config.yaml')).writeAsString('''
mixed-port: $port
allow-lan: false
rules:
  - MATCH,REJECT
''');
    await backend.setupConfig(
      const SetupParams(
        selectedMap: {},
        options: CoreOptions(testUrl: 'http://127.0.0.1/'),
      ),
    );
    await backend.startListener();
    expect(backend.readyMixedPort, port);
    await backend.stop();
    expect(backend.readyMixedPort, isNull);
  });
  test(
    'Concord lifecycle negotiates, applies, patches and rejects invalid profiles',
    () async {
      final home = await Directory.systemTemp.createTemp('concord-backend-');
      addTearDown(() => home.delete(recursive: true));
      final backend = ConcordService(
        const String.fromEnvironment('CONCORD_CORE'),
      );
      addTearDown(backend.close);
      final first = await backend.start();
      expect(await backend.isInit, isFalse);
      await backend.initialize(home.path);
      expect(await backend.isInit, isTrue);
      expect(backend.readyMixedPort, isNull);
      expect(backend.capabilities!.methods, contains('config.patch'));
      expect(backend.capabilities!.core.proxyTypes, contains('socks5'));
      await expectLater(
        backend.startListener(),
        throwsA(isA<CoreMethodException>()),
      );
      final base = await File(
        p.join(home.path, 'profile.yaml'),
      ).writeAsString('rules:\n  - MATCH,REJECT\n');
      const options = CoreOptions(testUrl: 'http://127.0.0.1/');
      await backend.setupConfig(
        SetupParams(
          base: SetupBase(path: base.path, overlay: 'log-level: warning'),
          selectedMap: const {},
          options: options,
        ),
      );
      expect(
        (await backend.engineStates().first).phase,
        ConcordEnginePhase.configured,
      );
      final port = await reserveLoopbackPort();
      await backend.updateConfig(
        const UpdateParams(
          tun: Tun(enable: false),
          mixedPort: 0,
          allowLan: false,
          findProcessMode: FindProcessMode.strict,
          mode: Mode.rule,
          logLevel: LogLevel.warning,
          externalController: ExternalControllerStatus.close,
          options: options,
        ).copyWith(mixedPort: port),
      );
      expect((await backend.call('config.general'))['mixedPort'], port);
      await backend.startListener();
      expect((await backend.engineStates().first).isReady, isTrue);
      expect(backend.readyMixedPort, port);
      await backend.stopListener();
      expect(backend.readyMixedPort, isNull);
      await backend.startListener();
      expect(backend.readyMixedPort, port);
      await base.writeAsString('rules: [');
      await expectLater(
        backend.apply({
          'profile': {'path': base.path},
          'overlay': <String, Object?>{},
        }),
        throwsA(
          isA<ConcordRpcError>().having(
            (error) => error.fellBack,
            'fell back',
            true,
          ),
        ),
      );
      expect((await backend.engineStates().first).isReady, isFalse);
      expect(backend.readyMixedPort, isNull);
      await expectLater(
        Socket.connect(InternetAddress.loopbackIPv4, port),
        throwsA(isA<SocketException>()),
      );
      final restarted = await backend.restart();
      expect(
        restarted.session!.connectionGeneration,
        greaterThan(first.session!.connectionGeneration),
      );
      expect(await backend.isInit, isFalse);
      expect(backend.capabilities, isNull);
    },
  );

  test(
    'saved YAML builds and runs with providers, rules and a saved pick',
    () async {
      final home = await Directory.systemTemp.createTemp('concord-profile-');
      addTearDown(() => home.delete(recursive: true));
      final backend = ConcordService(
        const String.fromEnvironment('CONCORD_CORE'),
      );
      addTearDown(backend.close);
      await backend.start();
      await backend.initialize(home.path);
      final port = await reserveLoopbackPort();
      final path = p.join(home.path, 'saved.yaml');
      await File(path).writeAsString('''
proxies:
  - {name: inline, type: direct}
proxy-groups:
  - {name: Pick, type: select, proxies: [inline, REJECT], use: [local]}
proxy-providers:
  local:
    type: inline
    payload:
      - {name: provider-node, type: direct}
rule-providers:
  local:
    type: inline
    behavior: domain
    payload: [example.test]
sub-rules:
  local: ['MATCH,Pick']
rules:
  - RULE-SET,local,Pick
  - MATCH,REJECT
''');
      final inspected = await backend.getProfileBase(path);
      expect(inspected.proxyGroups, 1);
      expect(inspected.matchRules, ['MATCH,REJECT']);
      final listeners = await reserveLoopbackPort();
      final overlay = await File(path).readAsString();
      final params = SetupParams(
        base: SetupBase(
          path: path,
          overlay:
              '''
mixed-port: $port
allow-lan: false
tun: {enable: false}
listeners:
  - {name: local, type: http, listen: 127.0.0.1, port: $listeners}
${overlay.substring(overlay.indexOf('proxy-providers:'), overlay.indexOf('sub-rules:'))}
''',
        ),
        selectedMap: {'Pick': 'REJECT'},
        options: const CoreOptions(testUrl: 'http://127.0.0.1/'),
      );
      await backend.setupConfig(params);
      await backend.startListener();
      expect(backend.readyMixedPort, port);
      expect(await backend.profileSelections(path), {'Pick': 'REJECT'});
      final groups = await backend.getProxies();
      expect(groups.proxies['Pick'], containsPair('now', 'REJECT'));
      expect(
        groups.proxies['provider-node'],
        containsPair('provider-name', 'local'),
      );
      final extra = await Socket.connect(
        InternetAddress.loopbackIPv4,
        listeners,
      );
      extra.destroy();
      final watch = StreamIterator(backend.proxyChanges());
      addTearDown(watch.cancel);
      expect(await watch.moveNext(), isTrue);
      final changed = await backend.selectProfileProxy(
        path,
        const ChangeProxyParams(groupName: 'Pick', proxyName: 'inline'),
      );
      expect(changed.changed, isTrue);
      expect(
        await watch.moveNext().timeout(const Duration(seconds: 3)),
        isTrue,
      );
      expect(await backend.profileSelections(path), {'Pick': 'inline'});
      final working = await File(
        p.join(home.path, 'config.yaml'),
      ).readAsString();
      expect(working, contains('sub-rules:'));
      expect(working, contains('rule-providers:'));
      final other = p.join(home.path, 'other.yaml');
      await File(other).writeAsString('''
proxy-groups:
  - {name: Pick, type: select, proxies: [DIRECT, REJECT]}
rules: ['MATCH,Pick']
''');
      await backend.setupConfig(
        params.copyWith(
          base: SetupBase(path: other, overlay: 'mixed-port: $port'),
          selectedMap: {'Pick': 'DIRECT'},
        ),
      );
      expect(await backend.profileSelections(other), {'Pick': 'DIRECT'});
      expect(await backend.profileSelections(path), isNull);
      await backend.setupConfig(
        params.copyWith(selectedMap: {'Pick': 'inline'}),
      );
      expect(await backend.profileSelections(path), {'Pick': 'inline'});
      await File(path).writeAsString('''
proxies:
  - {name: unsupported, type: unimplemented-protocol}
rules: ['MATCH,unsupported']
''');
      await expectLater(
        backend.setupConfig(params),
        throwsA(isA<CoreMethodException>()),
      );
      expect(backend.readyMixedPort, isNull);
      await File(
        path,
      ).writeAsString('rules: ["DOMAIN,example.test,NOT-A-PROXY"]');
      await expectLater(
        backend.setupConfig(params),
        throwsA(isA<CoreMethodException>()),
      );
      expect(backend.readyMixedPort, isNull);
      await expectLater(
        backend.startListener(),
        throwsA(isA<CoreMethodException>()),
      );
    },
  );
  test('Concord reports a blocked listener as a fault, not readiness', () async {
    final home = await Directory.systemTemp.createTemp('concord-fault-');
    addTearDown(() => home.delete(recursive: true));
    final occupied = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(occupied.close);
    final backend = ConcordService(
      const String.fromEnvironment('CONCORD_CORE'),
    );
    addTearDown(backend.close);
    await backend.start();
    await backend.initialize(home.path);
    await File(p.join(home.path, 'config.yaml')).writeAsString(
      "mixed-port: ${occupied.port}\nbind-address: 127.0.0.1\nrules: ['MATCH,REJECT']\n",
    );
    await backend.apply();
    await expectLater(
      backend.startEngine(),
      throwsA(
        isA<CoreMethodException>().having(
          (error) => error.details,
          'status',
          isA<ConcordEngineStatus>().having(
            (status) => status.faults,
            'faults',
            isNotEmpty,
          ),
        ),
      ),
    );
    expect((await backend.engineStates().first).isReady, isFalse);
  });
  test(
    'a missing Concord executable does not launch another backend',
    () async {
      final home = await Directory.systemTemp.createTemp('concord-missing-');
      addTearDown(() => home.delete(recursive: true));
      final missing = CoreController.concord(p.join(home.path, 'missing'));
      final container = ProviderContainer(
        overrides: [coreHandlerProvider.overrideWithValue(missing)],
      );
      addTearDown(container.dispose);
      final controller = container.read(coreHandlerProvider);
      addTearDown(controller.close);
      await expectLater(
        controller.start(),
        throwsA(
          isA<DesktopCoreFailure>().having(
            (failure) => failure.cause,
            'launch failure',
            isA<ProcessException>(),
          ),
        ),
      );
      expect(await controller.isInit, isFalse);
    },
  );
  test('preserves colons in Concord and v2rayN SOCKS passwords', () async {
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final links = await core.decodeShareLinks([
      'socks5://fixture:example%3Aonly@127.0.0.1:1080#Local',
      'socks5://Zml4dHVyZTpleGFtcGxl@127.0.0.1:1080#Legacy',
      'socks://${base64.encode(utf8.encode('fixture:example:only')).replaceAll('=', '')}@127.0.0.1:1080#v2rayN',
    ]);
    expect(links[0].single['password'], 'example:only');
    expect(links[1].single['password'], 'example');
    expect(links[2].single['password'], 'example:only');
  });
  test('applies editor data and profile scripts through Concord', () async {
    final core = CoreController.concord(
      const String.fromEnvironment('CONCORD_CORE'),
    );
    addTearDown(core.close);
    await core.start();
    await core.init(0);
    final scope = ProviderContainer(
      overrides: [coreHandlerProvider.overrideWithValue(core)],
    );
    addTearDown(scope.dispose);

    const dialer = {'name': 'Relay hop', 'type': 'direct'};
    const node = {
      'name': 'Editor node',
      'type': 'socks5',
      'server': '127.0.0.1',
      'port': 1080,
    };
    expect(await core.validateProxies([node, dialer]), isEmpty);
    final issues = await core.validateProxies([
      node,
      {'name': 'Unsupported', 'type': 'sudoku'},
      {'name': 'Unsupported', 'type': 'trusttunnel'},
    ]);
    expect(issues[1], contains("proxy type 'sudoku' is not supported"));
    expect(issues[2], contains("proxy type 'trusttunnel' is not supported"));

    const provider = ClashProvider(
      id: 44,
      label: 'app-rules',
      behavior: RuleProviderBehavior.domain,
      format: RuleProviderFormat.yaml,
    );
    final source = File(await provider.path);
    await source.create(recursive: true);
    await source.writeAsString('payload: [smoke.example]\n');
    final prepared = provider.withInfo(
      await core.compileRuleSet(provider.fileName),
    );
    expect(prepared.isCompiled, isTrue);
    expect(
      await core.dumpRuleSet(await prepared.corePath),
      contains('smoke.example'),
    );

    final setup = scope.read(setupActionProvider.notifier);
    const state = SetupState(
      profileId: null,
      profileLastUpdateDate: null,
      profileType: ProfileType.file,
      rules: [],
      proxyGroups: [],
      addedRules: [],
      script: null,
      overrides: ProfileOverrides(),
    );
    const options = CoreOptions(testUrl: 'https://example.test/204');
    final custom = await setup.getProfile(
      setupState: state.copyWith(
        profileId: 42,
        profileType: ProfileType.custom,
        proxyGroups: const [
          ProxyGroup(
            id: 1,
            name: 'Editor group',
            type: GroupType.Selector,
            proxies: ['Editor node', 'Relay hop'],
          ),
        ],
        appProxies: const [
          CustomProxy(id: 1, definition: node),
          CustomProxy(id: 2, definition: dialer),
        ],
        proxyDialers: const {1: 'Relay hop'},
        clashProviders: [prepared],
        rules: [
          Rule.parse('RULE-SET,app-rules,Editor group', id: 1),
          Rule.parse('MATCH,REJECT', id: 2),
        ],
      ),
      patchConfig: const PatchClashConfig(mode: Mode.rule),
    );
    final customYaml = await core.buildProfile(custom.base!);
    expect(customYaml, contains('dialer-proxy: "Relay hop"'));
    expect(await File(custom.base!.path).exists(), isFalse);
    await core.setupConfig(
      params: SetupParams(
        base: custom.base,
        selectedMap: const {'Editor group': 'Relay hop'},
        options: options,
      ),
    );
    expect(await core.concordProfileSelections(42), {
      'Editor group': 'Relay hop',
    });
    expect(
      (await core.getExternalProviders()).map((entry) => entry.name),
      contains('app-rules'),
    );

    await initEditorNative();
    final file = File(await appPath.getProfilePath('43'));
    await file.create(recursive: true);
    const original = 'rules: ["MATCH,DIRECT"]\n';
    await file.writeAsString(original);
    final script = await Script.create(label: 'script').save('''
function main(config) {
  config.rules = ['MATCH,REJECT'];
  return config;
}
''');
    final scripted = await setup.getProfile(
      setupState: state.copyWith(
        profileId: 43,
        script: script,
        exitTargets: const {'My exit': 'DIRECT'},
        addedRules: [
          Rule.parse(
            'DOMAIN,script.example,My exit',
            id: 1,
          ).copyWith(customExit: true),
        ],
      ),
      patchConfig: const PatchClashConfig(mode: Mode.rule),
    );
    final built = loadPlainYaml(await core.buildProfile(scripted.base!)) as Map;
    expect(built['rules'], ['DOMAIN,script.example,DIRECT', 'MATCH,REJECT']);
    await core.setupConfig(
      params: SetupParams(
        base: scripted.base,
        selectedMap: const {},
        options: options,
      ),
    );
    expect(await file.readAsString(), original);
  });

  test(
    'the shared service reports traffic, connections, rules and logs',
    () async {
      final home = await Directory.systemTemp.createTemp('concord-telemetry-');
      addTearDown(() => home.delete(recursive: true));
      final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => origin.close(force: true));
      final release = Completer<void>();
      origin.listen((request) async {
        request.response
          ..bufferOutput = false
          ..write('x' * 200000);
        await release.future;
        await request.response.close();
      });
      final events = _Events();
      coreEventManager.addListener(events);
      addTearDown(() => coreEventManager.removeListener(events));
      final backend = ConcordService(
        const String.fromEnvironment('CONCORD_CORE'),
      );
      addTearDown(backend.close);
      await backend.start();
      await backend.initialize(home.path);
      final port = await reserveLoopbackPort();
      await File(p.join(home.path, 'config.yaml')).writeAsString('''
mixed-port: $port
log-level: debug
rules:
  - IP-CIDR,127.0.0.0/8,DIRECT
  - MATCH,REJECT
''');
      await backend.setupConfig(
        const SetupParams(
          selectedMap: {},
          options: CoreOptions(testUrl: 'http://127.0.0.1/'),
        ),
      );
      await backend.startLog();
      await backend.startListener();
      await backend.getNodeTraffic();
      expect((await backend.watchRoute(true)).running, isTrue);
      expect((await backend.getRules()).length, 2);
      expect((await backend.getMemoryStats()).rss, greaterThan(0));

      final client = HttpClient()..findProxy = (_) => 'PROXY 127.0.0.1:$port';
      addTearDown(() => client.close(force: true));
      final request = await client.getUrl(
        Uri.parse('http://127.0.0.1:${origin.port}/'),
      );
      final response = await request.close();
      var received = 0;
      final done = response
          .listen((chunk) => received += chunk.length)
          .asFuture();
      await _until(() async => await backend.getConnectionCount() == 1);
      await _until(
        () async => (await backend.getTotalTraffic(false)).down >= 200000,
      );
      expect((await backend.getTotalTraffic(true)).down, 0);
      final open = await backend.getConnectionsWith((items) => items.single);
      expect(open.metadata.destinationPort, '${origin.port}');
      expect(open.rule, 'IPCIDR');
      final nodes = await backend.getNodeTraffic();
      expect(nodes['DIRECT']!.download, greaterThanOrEqualTo(200000));
      expect(nodes['DIRECT']!.down, greaterThan(0));
      release.complete();
      await done;
      expect(received, 200000);
      await _until(() async => await backend.getConnectionCount() == 0);
      await _until(() async => events.closed.contains(open.id));
      expect(events.requests.map((info) => info.id), contains(open.id));
      expect(events.logs, isNotEmpty);

      await backend.resetTraffic();
      expect((await backend.getTotalTraffic(false)).down, 0);
      await backend.reportNetworkChange();
      await backend.stopListener();
      await _until(() async => events.routes.any((route) => !route.running));
      await backend.watchRoute(false);
      await backend.stopLog();
      await backend.restart();
      await expectLater(
        backend.getTraffic(false),
        throwsA(isA<CoreMethodException>()),
      );
      await backend.initialize(home.path);
      expect(await backend.getConnectionCount(), 0);
    },
  );

  test('desktop service validates with real Concord and no Go RPC', () async {
    const service = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final home = await Directory.systemTemp.createTemp('profile-');
    addTearDown(() => home.delete(recursive: true));
    final profile = File('${home.path}/test.yaml');
    const valid = 'rules:\n  - MATCH,DIRECT\n';
    await profile.writeAsString(valid);
    expect(await service.validate(profile.path), isNull);
    expect(await profile.readAsString(), valid);
    const broken = 'rules: [';
    await profile.writeAsString(broken);
    expect(await service.validate(profile.path), isNotEmpty);
    expect(await profile.readAsString(), broken);
  });
  test(
    'shared profile validation converts raw subscriptions with Concord',
    () async {
      final core = CoreController.concord(
        const String.fromEnvironment('CONCORD_CORE'),
      );
      addTearDown(core.close);
      await core.start();
      await core.init(0);
      final file = File(p.join(appHome.path, 'subscription.yaml'));
      const original = 'ss://YWVzLTEyOC1nY206cGFzcw@127.0.0.1:1080#Myntra';
      Future<Map<String, Object?>> convert(String links) async {
        await file.writeAsString(base64.encode(utf8.encode(links)));
        expect(await core.validateProfile(file.path), isNull);
        return loadPlainYaml(await file.readAsString()) as Map<String, Object?>;
      }

      final saved = await convert(original);
      final savedNode = (saved['proxies'] as List).single as Map;
      final savedPick = savedNode['name'] as String;
      expect(savedPick, isNot('Myntra'));
      expect(saved['rules'], ['MATCH,Myntra']);

      final refreshed = await convert(
        'ss://YWVzLTEyOC1nY206cGFzcw@127.0.0.1:1081#'
        '${Uri.encodeComponent(savedPick)}\n$original',
      );
      final nodes = (refreshed['proxies'] as List).cast<Map>();
      expect(
        nodes.singleWhere((node) => node['name'] == savedPick)['port'],
        savedNode['port'],
      );
      expect(nodes.map((node) => node['name']).toSet(), hasLength(2));
      expect(refreshed['proxy-groups'], [
        {
          'name': 'Myntra',
          'type': 'select',
          'proxies': nodes.map((node) => node['name']).toList(),
        },
      ]);
      const unsupportedYaml = '''
proxies: []
rules: ['MATCH,Missing']
''';
      await file.writeAsString(unsupportedYaml);
      expect(await core.validateProfile(file.path), isNotNull);
      expect(await file.readAsString(), unsupportedYaml);
    },
  );
  test('imports profiles for one session without writing app data', () async {
    final home = await Directory.systemTemp.createTemp('profiles-');
    addTearDown(() => home.delete(recursive: true));
    final release = File(p.join(home.path, 'Myntra', 'share-links.yaml'));
    await release.create(recursive: true);
    await release.writeAsString('release data');
    final developer = Directory(
      p.join(home.path, 'io.github.link2theworld.myntra.concord.developer'),
    );
    const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
    final links = ConcordSessionLinks(core);
    final imported = File(p.join(home.path, 'selected.yaml'));
    const yaml = '''
proxies:
  - {name: File, type: socks5, server: 127.0.0.1, port: 1080}
''';
    await imported.writeAsString(yaml);
    final snapshot = await ConcordFile.read(imported.path);
    final moved = await imported.rename(p.join(home.path, 'moved.yaml'));
    final replacement = yaml.replaceFirst('name: File', 'name: Replacement');
    await imported.writeAsString(replacement);
    final fileProfile = await core.loadContent(snapshot.content);
    expect(fileProfile.nodes, ['File']);
    await fileProfile.close();
    expect(await links.addLinks('socks5://127.0.0.1:1080#Local'), 'Local');
    await expectLater(
      links.addLinks('socks5://127.0.0.1:65536#Invalid'),
      throwsFormatException,
    );
    await expectLater(links.addLinks('socks5://broken'), throwsFormatException);
    await links.addLinks('socks5://127.0.0.1:1081#Local');
    await links.addLinks(
      'http://127.0.0.1:8080#HTTP\nhttps://127.0.0.1:8443#HTTPS',
    );
    final https = (await core.decodeShareLinks([
      'https://127.0.0.1:8443#HTTPS',
    ])).single.single;
    expect(https['tls'], isTrue);
    expect(https['skip-cert-verify'], isFalse);
    final profile = await links.connect();
    addTearDown(profile.close);
    expect(profile.nodes, ['Local', 'Local-01', 'HTTP', 'HTTPS']);
    expect(profile.selected, 'Local');
    await expectLater(
      ConcordSessionLinks(core).connect(),
      throwsFormatException,
    );
    expect(await developer.exists(), isFalse);
    expect(await release.readAsString(), 'release data');
    expect(await moved.readAsString(), yaml);
    expect(await imported.readAsString(), replacement);
  });
}

Future<void> _until(Future<bool> Function() ready) async {
  final trace = StackTrace.current;
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (!await ready()) {
    if (DateTime.now().isAfter(deadline)) {
      Error.throwWithStackTrace(TestFailure('Concord never got there'), trace);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

class _Events with CoreEventListener {
  final requests = <TrackerInfo>[];
  final closed = <String>{};
  final logs = <Log>[];
  final routes = <RouteSnapshot>[];

  @override
  void onRequest(TrackerInfo trackerInfo) => requests.add(trackerInfo);

  @override
  void onRequestsClosed(Set<String> ids) => closed.addAll(ids);

  @override
  void onLog(Log log) => logs.add(log);

  @override
  void onRouteChanged(RouteSnapshot snapshot) => routes.add(snapshot);
}

Future<void> _rejectUdp() async {
  final loopback = InternetAddress.loopbackIPv4;
  final target = await RawDatagramSocket.bind(loopback, 0);
  addTearDown(target.close);
  final received = Completer<Datagram>();
  final listener = target.listen((event) {
    if (event != RawSocketEvent.read) return;
    final packet = target.receive();
    if (packet != null && !received.isCompleted) received.complete(packet);
  });
  addTearDown(listener.cancel);

  final outbound = await ServerSocket.bind(loopback, 0);
  addTearDown(outbound.close);
  const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
  final profile = await core.loadContent('''
proxies:
  - {name: HTTP, type: http, server: 127.0.0.1, port: ${outbound.port}}
''');
  addTearDown(profile.close);
  expect(profile.selected, 'HTTP');

  const timeout = Duration(seconds: 5);
  final control = await Socket.connect(
    loopback,
    profile.port,
    timeout: timeout,
  );
  addTearDown(control.destroy);
  final replies = ChunkedStreamReader<int>(control);
  addTearDown(replies.cancel);
  control.add([5, 1, 0]);
  expect(await replies.readChunk(2).timeout(timeout), [5, 0]);

  final client = await RawDatagramSocket.bind(loopback, 0);
  addTearDown(client.close);
  control.add([
    5,
    3,
    0,
    1,
    ...loopback.rawAddress,
    client.port >> 8,
    client.port & 0xff,
  ]);
  final relay = await replies.readChunk(10).timeout(timeout);
  expect(relay.take(8), [5, 0, 0, 1, ...loopback.rawAddress]);
  final relayPort = (relay[8] << 8) | relay[9];
  final packet = [
    0,
    0,
    0,
    1,
    ...loopback.rawAddress,
    target.port >> 8,
    target.port & 0xff,
    ...utf8.encode('Concord UDP fixture'),
  ];
  expect(client.send(packet, loopback, relayPort), packet.length);
  await expectLater(
    received.future.timeout(const Duration(seconds: 1)),
    throwsA(isA<TimeoutException>()),
    reason: 'The loopback destination must not receive a direct UDP packet.',
  );
}

Future<HttpServer> _origin(List<String> hits) async {
  final target = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => target.close(force: true));
  target.listen((request) async {
    hits.add('direct');
    request.response.write('direct');
    await request.response.close();
  });
  return target;
}

/// An HTTP proxy that answers every tunnelled request with its own name.
Future<ServerSocket> _endpoint(
  String name,
  List<String> hits,
  String target,
) async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(server.close);
  server.listen((socket) async {
    hits.add(name);
    var connected = false;
    await for (final line in const LineSplitter().bind(
      utf8.decoder.bind(socket),
    )) {
      if (line.startsWith('CONNECT ')) {
        expect(line, startsWith('CONNECT $target '));
      }
      if (line.isNotEmpty) continue;
      if (!connected) {
        socket.write('HTTP/1.1 200 Connection Established\r\n\r\n');
        connected = true;
        await socket.flush();
      } else {
        socket.write(
          'HTTP/1.1 200 OK\r\nContent-Length: ${name.length}\r\nConnection: close\r\n\r\n$name',
        );
        await socket.flush();
        await socket.close();
        break;
      }
    }
  });
  return server;
}

/// Global mode must not fall back to what a profile, or Concord's own GLOBAL
/// group, sends direct.
Future<void> _globalMode() async {
  final home = await Directory.systemTemp.createTemp('concord-global-');
  addTearDown(() => home.delete(recursive: true));
  final hits = <String>[];
  final target = await _origin(hits);
  final a = await _endpoint('A', hits, '127.0.0.1:${target.port}');
  final b = await _endpoint('B', hits, '127.0.0.1:${target.port}');
  final path = p.join(home.path, 'saved.yaml');
  await File(path).writeAsString('''
proxies:
  - {name: A, type: http, server: 127.0.0.1, port: ${a.port}}
  - {name: B, type: http, server: 127.0.0.1, port: ${b.port}}
  - {name: Plain, type: direct}
proxy-groups:
  - {name: Pick, type: select, proxies: [Plain, DIRECT, A]}
rules: ['DOMAIN,localhost,Pick', 'MATCH,Pick']
''');
  final backend = ConcordService(
    const String.fromEnvironment('CONCORD_CORE'),
    geodataPath: 'core/geodata',
  );
  addTearDown(backend.close);
  await backend.start();
  await backend.initialize(home.path);
  final port = await reserveLoopbackPort();
  SetupParams params(String mode) => SetupParams(
    base: SetupBase(path: path, overlay: 'mode: $mode\nmixed-port: $port'),
    selectedMap: const {'GLOBAL': 'DIRECT'},
    options: const CoreOptions(testUrl: 'http://127.0.0.1/'),
  );
  Future<String> request() async {
    final client = HttpClient()..findProxy = (_) => 'PROXY 127.0.0.1:$port';
    try {
      final req = await client.get('localhost', target.port, '/');
      final response = await req.close().timeout(const Duration(seconds: 5));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      return await utf8.decoder.bind(response).join();
    } finally {
      client.close(force: true);
    }
  }

  await backend.setupConfig(params('global'));
  await backend.startListener();
  expect(await request(), 'A');
  await backend.selectProfileProxy(
    path,
    const ChangeProxyParams(groupName: 'Myntra', proxyName: 'B'),
  );
  expect(await request(), 'B');
  expect(backend.udpCarrier, isNull);
  final groups = await backend.getProxies();
  expect(groups.all, isNot(contains('GLOBAL')));
  expect(groups.proxies.keys, isNot(contains('Myntra UDP')));
  await b.close();
  await expectLater(request(), throwsA(isA<HttpException>()));
  expect(hits, isNot(contains('direct')));
  expect(backend.matchTarget, 'REJECT');

  await backend.setupConfig(params('rule'));
  expect(backend.matchTarget, 'Pick');
  expect(await request(), 'direct');

  await File(path).writeAsString(
    jsonEncode(
      concordLinkProfile([
        {'name': 'A', 'type': 'http', 'server': '127.0.0.1', 'port': a.port},
      ]),
    ),
  );
  await backend.setupConfig(params('rule'));
  expect(await request(), 'A');
  final rules = (await backend.call('rule.list'))['rules'] as List;
  expect(rules.map((rule) => (rule as Map)['target']), [
    'DIRECT',
    'DIRECT',
    'DIRECT',
    'Myntra UDP',
    'Myntra',
    'REJECT',
  ]);
}

Future<void> _exitAddress() async {
  final home = await Directory.systemTemp.createTemp('concord-exit-');
  addTearDown(() => home.delete(recursive: true));
  final hits = <String>[];
  final target = await _origin(hits);
  final node = await _endpoint('1.1.1.1', hits, '127.0.0.1:${target.port}');
  final path = p.join(home.path, 'saved.yaml');
  await File(path).writeAsString('''
proxies:
  - {name: A, type: http, server: 127.0.0.1, port: ${node.port}}
rules: ['MATCH,A']
''');
  final backend = ConcordService(const String.fromEnvironment('CONCORD_CORE'));
  addTearDown(backend.close);
  await backend.start();
  await backend.initialize(home.path);
  final port = await reserveLoopbackPort();
  await backend.setupConfig(
    SetupParams(
      base: SetupBase(path: path, overlay: 'mode: global\nmixed-port: $port'),
      selectedMap: const {},
      options: const CoreOptions(testUrl: 'http://127.0.0.1/'),
    ),
  );
  final params = OutboundIpParams(
    urls: ['http://127.0.0.1:${target.port}/'],
    timeout: 3000,
  );
  expect((await backend.outboundIp(params)).error, isNotNull);
  expect(hits, isEmpty);

  await backend.startListener();
  final route = await backend.watchRoute(true);
  expect(route.running, isTrue);
  final answer = await backend.outboundIp(params);
  expect(answer.body, '1.1.1.1');
  expect(answer.chains.first, 'A');
  expect(answer.coreEpoch, route.coreEpoch);
  expect(hits, isNot(contains('direct')));
}

/// Only applied: a start would take this machine's routes.
Future<void> _lockedTun() async {
  final home = await Directory.systemTemp.createTemp('concord-locked-');
  addTearDown(() => home.delete(recursive: true));
  final path = p.join(home.path, 'saved.yaml');
  await File(path).writeAsString('''
proxies:
  - {name: A, type: socks5, server: 127.0.0.1, port: 1, udp: true}
tun: {enable: false, route-exclude-address: [0.0.0.0/0]}
rules: ['MATCH,A']
''');
  final backend = ConcordService(
    const String.fromEnvironment('CONCORD_CORE'),
    geodataPath: 'core/geodata',
    helper: FakeConcordHelper().helper,
  );
  addTearDown(backend.close);
  await backend.start();
  await backend.initialize(home.path);
  await backend.setLanAllowList(['192.168.1.0/24']);
  await backend.setupConfig(
    SetupParams(
      base: SetupBase(
        path: path,
        overlay: 'mode: rule\nmixed-port: 0\ntun: {enable: true}',
      ),
      selectedMap: const {},
      options: const CoreOptions(testUrl: 'http://127.0.0.1/'),
    ),
  );
  expect(
    (await backend.engineStates().first).phase,
    ConcordEnginePhase.configured,
  );
  final general = await backend.call('config.general');
  expect(general['tun'], containsPair('enable', true));
  expect(general['ipv6'], isFalse);
  final rules = (await backend.call('rule.list'))['rules'] as List;
  expect(rules.map((rule) => (rule as Map)['payload']).take(2), [
    '::/0',
    '192.168.1.0/24',
  ]);
}

Future<void> _selection() async {
  final home = await Directory.systemTemp.createTemp('selector-');
  addTearDown(() => home.delete(recursive: true));
  final hits = <String>[];
  final target = await _origin(hits);
  final a = await _endpoint('A', hits, '127.0.0.1:${target.port}');
  final b = await _endpoint('B', hits, '127.0.0.1:${target.port}');
  final file = await File('${home.path}/nodes.yaml').writeAsString('''
proxies:
  - {name: A, type: http, server: 127.0.0.1, port: ${a.port}}
  - {name: B, type: http, server: 127.0.0.1, port: ${b.port}}
rules: ['MATCH,DIRECT']
''');
  const core = ConcordDesktop(String.fromEnvironment('CONCORD_CORE'));
  final profile = await core.load(file.path);
  addTearDown(profile.close);
  Future<String> request() async {
    final client = HttpClient()
      ..findProxy = (_) => 'PROXY 127.0.0.1:${profile.port}';
    try {
      final req = await client.get('127.0.0.1', target.port, '/local');
      final response = await req.close().timeout(const Duration(seconds: 5));
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}; hits=$hits');
      }
      return await utf8.decoder.bind(response).join();
    } finally {
      client.close(force: true);
    }
  }

  expect(profile.nodes, ['A', 'B']);
  expect(profile.selected, 'A');
  expect(await request(), 'A');
  await profile.select('B');
  expect(profile.selected, 'B');
  expect(await request(), 'B');
  await expectLater(profile.select('missing'), throwsStateError);
  expect(profile.selected, 'B');
  await b.close();
  try {
    await request();
    fail('Unavailable proxy returned a successful response');
  } on IOException {
    // Concord may close the connection before sending a response.
  }
  expect(profile.selected, 'B');
  expect(hits, ['A', 'B']);
  await profile.select('A');
  expect(await request(), 'A');
  await profile.close();
  await expectLater(request(), throwsA(isA<SocketException>()));
  expect(hits, ['A', 'B', 'A']);
}
