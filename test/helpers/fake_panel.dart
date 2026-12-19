import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dartssh2/dartssh2.dart';
import 'package:fl_clash/common/login_key.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;

const fakePanelToken = 'mtx_Q2hhbmdlTWVJbkNsZWFyVGV4dE5ldmVyX0V2ZXI';
const fakePanelCertificate =
    '953b97fe2f80a558c7ef912af0fd44f1d9f87c43185b6c5f5ac11b9ebb180051';

Uint8List _hex(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

// RFC 8032 section 7.1 public test vectors (vectors 1 and 2).
({String privateKeyPem, String publicKeyAuthorized, OpenSSHEd25519KeyPair pair})
fakeEd25519Key({bool second = false}) {
  final seed = _hex(
    second
        ? '4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb'
        : '9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60',
  );
  final pub = _hex(
    second
        ? '3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c'
        : 'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a',
  );
  final pair = OpenSSHEd25519KeyPair(
    pub,
    Uint8List.fromList([...seed, ...pub]),
    'test',
  );
  final blob = pair.toPublicKey().encode();
  return (
    privateKeyPem: pair.toPem(),
    publicKeyAuthorized: 'ssh-ed25519 ${base64.encode(blob)}',
    pair: pair,
  );
}

final _clientKey = fakeEd25519Key();
final _hostKey = fakeEd25519Key(second: true);
final fakeSshPrivateKey = _clientKey.privateKeyPem;
final fakeSshHostKey = _hostKey.publicKeyAuthorized;
final fakeSshOtherPrivateKey = _hostKey.privateKeyPem;

class FakeSecretStore implements SecretStore {
  final secrets = <String, String>{};
  var failWrites = false;

  /// How many more writes go through before [failWrites] turns on.
  int? writesBeforeFailure;

  /// The accounts read, in order; each read could raise a system prompt.
  final reads = <String>[];

  /// Accounts whose read fails as a declined system prompt does.
  final declined = <String>{};

  @override
  Future<String?> read(String account) async {
    reads.add(account);
    if (declined.contains(account)) {
      throw const SecretStoreException('SecItemCopyMatching', -25293);
    }
    return secrets[account];
  }

  @override
  Future<void> write(String account, String secret) async {
    if (writesBeforeFailure case final left?) {
      failWrites = left <= 0;
      writesBeforeFailure = left - 1;
    }
    if (failWrites) {
      throw const SecretStoreException('write', 1);
    }
    secrets[account] = secret;
  }

  @override
  Future<void> delete(String account) async {
    secrets.remove(account);
  }
}

/// Panels behind [fakePanelCertificate] (direct) or [fakeSshHostKey] (SSH).
class FakePanels {
  /// Fails a server's answers, by name or as `<name> <call>`.
  final failures = <String, Exception>{};

  /// Fails the next call of each name here before it reaches the panel.
  final callFailures = <String, Exception>{};
  final calls = <String>[];
  final apis = <FakePanelApi>[];
  var status = const PanelStatus(
    lineCount: 2,
    clientCount: 5,
    activeClientCount: 4,
    totalUp: 1024,
    totalDown: 0,
  );
  var engine = const PanelEngine(running: true, version: '25.10.15');
  var lines = const <PanelLine>[];
  var visitors = const <PanelVisitor>[];
  var settings = const PanelSettings();
  var lineFirewall = 'ufw';
  var trafficPolicy = const PanelTrafficPolicy();
  var connectionPolicy = const PanelConnectionPolicy();
  var engineLogs = const <String>[];
  var sshPasswordLogin = 'off';
  var shares = <int, PanelShare>{};
  var remoteLines = <int, List<PanelRemoteLine>>{};
  var exits = const <PanelExit>[];
  var latencies = const PanelExitLatencies();
  var rules = const PanelRules();
  var reachConfig = const PanelReachConfig();
  var reachStatus = const PanelReachStatus();
  var testEmail = const PanelTestEmail(sent: true);
  var attackSummary = const PanelAttackSummary();
  var attackers = const <PanelAttacker>[];
  var attackReports = <String, PanelAttackReport>{};
  var audit = const <PanelAuditEntry>[];
  var apps = const PanelApps(supported: true);
  var hermes = const PanelHermes(supported: true);

  /// Each Hermes Agent's persona and each gateway's log, by account and by
  /// `<account>/<unit>`.
  final hermesSouls = <String, PanelHermesSoul>{};
  final gatewayLogs = <String, List<String>>{};

  PanelHostHealth? hostHealth;

  /// What a server, by name, answers in place of the shared value.
  final statuses = <String, PanelStatus>{};
  final engines = <String, PanelEngine>{};
  final visitorLists = <String, List<PanelVisitor>>{};
  final reachStatuses = <String, PanelReachStatus>{};
  final hostHealths = <String, PanelHostHealth>{};

  final requests = <String>[];

  /// Holds a server's answers, by name or as `<name> <call>`, until completed.
  final gates = <String, Completer<void>>{};

  /// The body of each change, by the call it was recorded under.
  final bodies = <String, Object?>{};

  /// Answers a change with this instead of making it, once.
  Exception? nextChangeFailure;

  /// Fails the first change of each call named here with its exception.
  final changeFailures = <String, Exception>{};

  /// Makes the next change, then fails as if its answer never came.
  Exception? nextAnswerLost;

  /// Makes the first change of each call named here, then loses its answer.
  final answersLost = <String, Exception>{};
  var _nextId = 100;

  int nextId() => _nextId++;

  PanelLineInput Function(String protocol, String? region) draftLine =
      (protocol, region) => PanelLineInput(
        name: protocol,
        protocol: protocol,
        port: protocol == PanelProtocols.reality ? 443 : 8443,
        reality: protocol == PanelProtocols.reality
            ? const PanelReality(
                serverName: 'www.example.com',
                serverNames: ['www.example.com'],
                target: 'www.example.com:443',
              )
            : null,
        xhttp: protocol == PanelProtocols.xhttp ? const PanelXhttp() : null,
        hysteria2: protocol == PanelProtocols.hysteria2
            ? const PanelHysteria2()
            : null,
        naive: protocol == PanelProtocols.naive ? const PanelNaive() : null,
        forward: protocol == PanelProtocols.forward
            ? const PanelForward()
            : null,
      );
  String? rawShareUrlOverride;

  final subTokens = <int, String>{};

  String subToken(int visitorId) => subTokens[visitorId] ?? 't$visitorId';

  final deletedVisitors = <int>{};
  var subscriptionBody = 'proxies:\n  - name: Tokyo\n    type: vless\n';
  String? subscriptionUserInfo;
  Uri? browserUri;

  PanelApi create(PanelServer server, PanelSecrets secrets) {
    final api = FakePanelApi._(this, server, secrets);
    apis.add(api);
    return api;
  }

  /// Null leaves login keys out, as on a platform without them.
  LoginKeys? loginKeys;

  List<Override> overrides(SecretStore store) => [
    secretStoreProvider.overrideWithValue(store),
    panelApiFactoryProvider.overrideWithValue(create),
    loginKeysProvider.overrideWithValue(loginKeys),
  ];
}

class FakePanelApi extends Fake implements PanelApi {
  FakePanelApi._(this._panels, this.server, this.secrets);

  final FakePanels _panels;
  final PanelServer server;
  final PanelSecrets secrets;
  var closed = false;

  String get token => secrets.token;

  String get privateKey => secrets.privateKey;

  @override
  String get url => server.isSsh ? 'http://${server.panelAddress}' : server.url;

  Future<T> _answer<T>(String call, T Function() value) async {
    final request = '${server.name} $call';
    _panels.requests.add(request);
    if (_panels.gates[server.name] case final gate?) await gate.future;
    if (_panels.gates[request] case final gate?) await gate.future;
    if (_panels.failures[server.name] ?? _panels.failures[request]
        case final failure?) {
      throw failure;
    }
    if (_panels.callFailures.remove(call.split(' ').first)
        case final failure?) {
      throw failure;
    }
    if (server.isSsh) {
      if (server.sshHostKey != fakeSshHostKey) {
        throw const PanelSshException(PanelSshIssue.hostKeyMismatch);
      }
      if (secrets.privateKey.isEmpty) {
        throw const PanelSshException(PanelSshIssue.invalidKey);
      }
    } else {
      if (server.fingerprint.isEmpty) {
        throw const PanelCertificateException(presented: fakePanelCertificate);
      }
      if (server.fingerprint != fakePanelCertificate) {
        throw PanelCertificateException(
          presented: fakePanelCertificate,
          pinned: server.fingerprint,
        );
      }
    }
    _panels.calls.add(call);
    return value();
  }

  @override
  Future<PanelStatus> status() =>
      _answer('status', () => _panels.statuses[server.name] ?? _panels.status);

  @override
  Future<PanelEngine> engine() =>
      _answer('engine', () => _panels.engines[server.name] ?? _panels.engine);

  @override
  Future<void> restartEngine() => _answer('restart', () {});

  @override
  Future<List<PanelLine>> lines() => _answer('lines', () => _panels.lines);

  @override
  Future<void> setLineEnabled(int id, bool enabled) =>
      _change('line $id $enabled', null, () {
        _panels.lines = [
          for (final item in _panels.lines)
            item.id == id ? item.copyWith(enabled: enabled) : item,
        ];
      });

  @override
  Future<List<PanelVisitor>> visitors() => _answer(
    'visitors',
    () => _panels.visitorLists[server.name] ?? _panels.visitors,
  );

  @override
  Future<void> setVisitorEnabled(int id, bool enabled) =>
      _answer('visitor $id $enabled', () {});

  @override
  Future<PanelSettings> settings() =>
      _answer('settings', () => _panels.settings);

  @override
  Future<String> rawShareSubscriptionUrl(int visitorId) =>
      _answer('rawShare $visitorId', () {
        if (_panels.deletedVisitors.contains(visitorId)) {
          throw const PanelException(
            status: 404,
            code: 'not_found',
            message: 'not found',
          );
        }
        return _panels.rawShareUrlOverride ??
            '$url/sub/${_panels.subToken(visitorId)}?format=myntra';
      });

  @override
  Future<String> subscriptionUrl(int visitorId) => _answer(
    'share $visitorId',
    () => '${server.url}/sub/${_panels.subToken(visitorId)}?format=myntra',
  );

  @override
  Future<PanelSubscriptionPayload> fetchSubscription(String pathAndQuery) =>
      _answer(
        'fetchSub $pathAndQuery',
        () => (
          bytes: Uint8List.fromList(utf8.encode(_panels.subscriptionBody)),
          subscriptionUserInfo: _panels.subscriptionUserInfo,
        ),
      );

  @override
  Future<Uri> openBrowserUrl() => _answer(
    'openBrowser',
    () =>
        _panels.browserUri ??
        Uri.parse(server.isSsh ? 'http://127.0.0.1:45678/' : server.url),
  );

  @override
  void close() => closed = true;

  Future<T> _change<T>(String call, Object? body, T Function() apply) =>
      _answer(call, () {
        _panels.bodies[call] = body;
        final failure = _panels.changeFailures.remove(call.split(' ').first);
        if (failure != null) {
          throw failure;
        }
        if (_panels.nextChangeFailure case final failure?) {
          _panels.nextChangeFailure = null;
          throw failure;
        }
        final result = apply();
        if (_panels.answersLost.remove(call.split(' ').first)
            case final lost?) {
          throw lost;
        }
        if (_panels.nextAnswerLost case final lost?) {
          _panels.nextAnswerLost = null;
          throw lost;
        }
        return result;
      });

  @override
  Future<PanelLineList> lineList() => _answer(
    'lines',
    () => (lines: _panels.lines, firewall: _panels.lineFirewall),
  );

  @override
  Future<PanelSettings> updateSettings(PanelSettings settings) =>
      _change('updateSettings', settings.toJson(), () {
        return _panels.settings = settings;
      });

  @override
  Future<PanelTrafficPolicy> trafficPolicy() =>
      _answer('trafficPolicy', () => _panels.trafficPolicy);

  @override
  Future<PanelTrafficPolicy> updateTrafficPolicy(PanelTrafficPolicy policy) =>
      _change('updateTrafficPolicy', policy.toJson(), () {
        return _panels.trafficPolicy = policy;
      });

  @override
  Future<PanelConnectionPolicy> connectionPolicy() =>
      _answer('connectionPolicy', () => _panels.connectionPolicy);

  @override
  Future<PanelConnectionPolicy> updateConnectionPolicy(
    PanelConnectionPolicy policy,
  ) => _change('updateConnectionPolicy', policy.toJson(), () {
    return _panels.connectionPolicy = policy;
  });

  @override
  Future<List<String>> engineLogs() =>
      _answer('engineLogs', () => _panels.engineLogs);

  @override
  Future<String> sshPasswordLogin() =>
      _answer('sshPasswordLogin', () => _panels.sshPasswordLogin);

  @override
  Future<PanelLineInput> draftLine(String protocol, {String? region}) =>
      _answer(
        'draftLine $protocol ${region ?? ''}'.trim(),
        () => _panels.draftLine(protocol, region),
      );

  PanelLine _lineFrom(int id, PanelLineInput input) => PanelLine(
    id: id,
    name: input.name,
    protocol: input.protocol,
    port: input.port,
    enabled: input.enabled,
    host: input.host,
    listen: input.listen,
    reality: input.reality,
    xhttp: input.xhttp,
    hysteria2: input.hysteria2,
    naive: input.naive,
    forward: input.forward,
  );

  @override
  Future<PanelLineSaved> createLine(PanelLineInput line) =>
      _change('createLine', line.onlyOwnBlock.toJson(), () {
        final saved = _lineFrom(_panels.nextId(), line.onlyOwnBlock);
        _panels.lines = [..._panels.lines, saved];
        return PanelLineSaved(line: saved);
      });

  @override
  Future<PanelLineSaved> updateLine(int id, PanelLineInput line) =>
      _change('updateLine $id', line.onlyOwnBlock.toJson(), () {
        final saved = _lineFrom(id, line.onlyOwnBlock);
        _panels.lines = [
          for (final item in _panels.lines) item.id == id ? saved : item,
        ];
        return PanelLineSaved(line: saved);
      });

  @override
  Future<void> deleteLine(int id) => _change('deleteLine $id', null, () {
    _panels
      ..lines = [
        for (final item in _panels.lines)
          if (item.id != id) item,
      ]
      ..visitors = [
        for (final item in _panels.visitors)
          item.copyWith(lineIds: _without(item.lineIds, id)),
      ]
      ..rules = _panels.rules.copyWith(
        rules: [
          for (final item in _panels.rules.rules)
            item.copyWith(lineIds: _without(item.lineIds, id)),
        ],
      );
  });

  static List<int>? _without(List<int>? ids, int id) => ids == null
      ? null
      : [
          for (final item in ids)
            if (item != id) item,
        ];

  PanelVisitor _visitorFrom(int id, PanelVisitorInput input) =>
      (_panels.visitors.where((item) => item.id == id).firstOrNull ??
              PanelVisitor(id: id))
          .copyWith(
            name: input.name,
            quotaBytes: input.quotaBytes,
            expiresAt: input.expiresAt,
            quotaResetDay: input.quotaResetDay,
            exitId: input.exitId,
            lineIds: input.lineIds,
          );

  @override
  Future<PanelVisitor?> createVisitor(PanelVisitorInput visitor) =>
      _change('createVisitor', visitor.toJson(), () {
        final saved = _visitorFrom(_panels.nextId(), visitor);
        _panels.visitors = [..._panels.visitors, saved];
        return saved;
      });

  @override
  Future<void> updateVisitor(int id, PanelVisitorInput visitor) =>
      _change('updateVisitor $id', visitor.toJson(), () {
        final saved = _visitorFrom(id, visitor);
        _panels.visitors = [
          for (final item in _panels.visitors) item.id == id ? saved : item,
        ];
      });

  @override
  Future<void> deleteVisitor(int id) => _change('deleteVisitor $id', null, () {
    _panels.deletedVisitors.add(id);
    _panels
      ..visitors = [
        for (final item in _panels.visitors)
          if (item.id != id) item,
      ]
      ..rules = _panels.rules.copyWith(
        rules: [
          for (final item in _panels.rules.rules)
            item.copyWith(clientIds: _without(item.clientIds, id)),
        ],
      );
  });

  @override
  Future<void> resetVisitorTraffic(int id) =>
      _change('resetVisitorTraffic $id', null, () {
        _panels.visitors = [
          for (final item in _panels.visitors)
            item.id == id ? item.copyWith(usedUp: 0, usedDown: 0) : item,
        ];
      });

  @override
  Future<void> rotateVisitor(int id) => _change('rotateVisitor $id', null, () {
    _panels.subTokens[id] = '${_panels.subToken(id)}r';
  });

  @override
  Future<PanelShare> share(int visitorId) => _answer(
    'share $visitorId',
    () => _panels.shares[visitorId] ?? const PanelShare(),
  );

  @override
  Future<List<PanelRemoteLine>> remoteLines(int visitorId) => _answer(
    'remoteLines $visitorId',
    () => _panels.remoteLines[visitorId] ?? const [],
  );

  @override
  Future<void> createRemoteLine(
    int visitorId, {
    required String name,
    required String link,
  }) =>
      _change('createRemoteLine $visitorId', {'name': name, 'link': link}, () {
        _panels.remoteLines[visitorId] = [
          ...?_panels.remoteLines[visitorId],
          PanelRemoteLine(id: _panels.nextId(), name: name),
        ];
      });

  @override
  Future<void> updateRemoteLine(
    int visitorId,
    int remoteLineId, {
    required String name,
    String link = '',
  }) => _change(
    'updateRemoteLine $visitorId $remoteLineId',
    {'name': name, 'link': link},
    () {
      _panels.remoteLines[visitorId] = [
        for (final item in _panels.remoteLines[visitorId] ?? const [])
          item.id == remoteLineId ? item.copyWith(name: name) : item,
      ];
    },
  );

  @override
  Future<void> deleteRemoteLine(int visitorId, int remoteLineId) =>
      _change('deleteRemoteLine $visitorId $remoteLineId', null, () {
        _panels.remoteLines[visitorId] = [
          for (final item in _panels.remoteLines[visitorId] ?? const [])
            if (item.id != remoteLineId) item,
        ];
      });

  @override
  Future<List<PanelExit>> exits() => _answer('exits', () => _panels.exits);

  @override
  Future<PanelExitPreview> parseExit(String link) => _answer(
    'parseExit',
    () => PanelExitPreview(
      name: Uri.tryParse(link)?.fragment ?? '',
      summary: PanelExitSummary(protocol: Uri.tryParse(link)?.scheme ?? ''),
    ),
  );

  @override
  Future<void> createExit(PanelExitInput exit) =>
      _change('createExit', exit.toJson(), () {
        _panels.exits = [
          ..._panels.exits,
          PanelExit(id: _panels.nextId(), name: exit.name, region: exit.region),
        ];
      });

  @override
  Future<void> updateExit(int id, PanelExitInput exit) =>
      _change('updateExit $id', exit.toJson(), () {
        _panels.exits = [
          for (final item in _panels.exits)
            item.id == id
                ? item.copyWith(
                    name: exit.name,
                    region: exit.region,
                    sockopt: exit.sockopt ?? item.sockopt,
                  )
                : item,
        ];
      });

  @override
  Future<PanelExit> copyExit(int id) => _change('copyExit $id', null, () {
    final source = _panels.exits.firstWhere((item) => item.id == id);
    final copy = source.copyWith(
      id: _panels.nextId(),
      name: '${source.name} (2)',
      nextId: null,
    );
    _panels.exits = [..._panels.exits, copy];
    return copy;
  });

  @override
  Future<void> deleteExit(int id, {bool unlink = false}) =>
      _change('deleteExit $id${unlink ? ' unlink' : ''}', null, () {
        _panels
          ..exits = [
            for (final item in _panels.exits)
              if (item.id != id)
                item.nextId == id ? item.copyWith(nextId: null) : item,
          ]
          ..lines = [
            for (final item in _panels.lines)
              item.exitId == id ? item.copyWith(exitId: null) : item,
          ]
          ..visitors = [
            for (final item in _panels.visitors)
              item.exitId == id ? item.copyWith(exitId: null) : item,
          ]
          ..rules = PanelRules(
            rules: [
              for (final item in _panels.rules.rules)
                item.exitId == id
                    ? item.copyWith(
                        enabled: false,
                        action: 'direct',
                        exitId: null,
                      )
                    : item,
            ],
            fallbackExitId: _panels.rules.fallbackExitId == id
                ? null
                : _panels.rules.fallbackExitId,
          );
      });

  PanelRouting get _routing => PanelRouting(
    lines: [
      for (final line in _panels.lines)
        if (!line.isForward) PanelLineRoute(id: line.id, exitId: line.exitId),
    ],
    exits: [
      for (final exit in _panels.exits)
        PanelExitRoute(id: exit.id, nextId: exit.nextId),
    ],
  );

  @override
  Future<PanelRouting> routing() => _answer('routing', () => _routing);

  @override
  Future<PanelRouting> updateRouting(PanelRouting changes) =>
      _change('updateRouting', changes.toJson(), () {
        final lineExits = {
          for (final route in changes.lines) route.id: route.exitId,
        };
        final nextHops = {
          for (final route in changes.exits) route.id: route.nextId,
        };
        _panels
          ..lines = [
            for (final line in _panels.lines)
              lineExits.containsKey(line.id)
                  ? line.copyWith(exitId: lineExits[line.id])
                  : line,
          ]
          ..exits = [
            for (final exit in _panels.exits)
              nextHops.containsKey(exit.id)
                  ? exit.copyWith(nextId: nextHops[exit.id])
                  : exit,
          ];
        return _routing;
      });

  @override
  Future<PanelExitLatencies> exitLatencies({bool measure = false}) => measure
      ? _change('measureExitLatencies', null, () => _panels.latencies)
      : _answer('exitLatencies', () => _panels.latencies);

  @override
  Future<PanelRules> rules() => _answer('rules', () => _panels.rules);

  PanelRule _ruleFrom(int id, PanelRuleInput input) => PanelRule(
    id: id,
    name: input.name,
    enabled: input.enabled,
    clientIds: input.clientIds,
    lineIds: input.lineIds,
    domains: input.domains,
    ips: input.ips,
    network: input.network,
    protocols: input.protocols,
    sources: input.sources,
    action: input.action,
    exitId: input.exitId,
  );

  @override
  Future<void> createRule(PanelRuleInput rule) =>
      _change('createRule', rule.toJson(), () {
        _panels.rules = _panels.rules.copyWith(
          rules: [..._panels.rules.rules, _ruleFrom(_panels.nextId(), rule)],
        );
      });

  @override
  Future<void> updateRule(int id, PanelRuleInput rule) =>
      _change('updateRule $id', rule.toJson(), () {
        _panels.rules = _panels.rules.copyWith(
          rules: [
            for (final item in _panels.rules.rules)
              item.id == id ? _ruleFrom(id, rule) : item,
          ],
        );
      });

  @override
  Future<void> deleteRule(int id) => _change('deleteRule $id', null, () {
    _panels.rules = _panels.rules.copyWith(
      rules: [
        for (final item in _panels.rules.rules)
          if (item.id != id) item,
      ],
    );
  });

  @override
  Future<PanelRules> reorderRules(List<int> ids) =>
      _change('reorderRules', {'ids': ids}, () {
        final byId = {for (final rule in _panels.rules.rules) rule.id: rule};
        return _panels.rules = _panels.rules.copyWith(
          rules: [for (final id in ids) byId[id]!],
        );
      });

  @override
  Future<PanelRules> setFallbackExit(int? exitId) =>
      _change('setFallbackExit', {'exitId': exitId}, () {
        return _panels.rules = _panels.rules.copyWith(fallbackExitId: exitId);
      });

  @override
  Future<PanelReachConfig> reachConfig() =>
      _answer('reachConfig', () => _panels.reachConfig);

  @override
  Future<PanelReachConfig> updateReachConfig(PanelReachConfig config) =>
      _change('updateReachConfig', config.toJson(), () {
        return _panels.reachConfig = config.copyWith(
          smtp: config.smtp.copyWith(
            password: '',
            passwordSet:
                config.smtp.password.isNotEmpty ||
                _panels.reachConfig.smtp.passwordSet,
          ),
        );
      });

  @override
  Future<PanelReachStatus> reachStatus() => _answer(
    'reachStatus',
    () => _panels.reachStatuses[server.name] ?? _panels.reachStatus,
  );

  @override
  Future<PanelReachStatus> checkReach() =>
      _change('checkReach', null, () => _panels.reachStatus);

  @override
  Future<PanelTestEmail> sendReachTestEmail(PanelSmtp smtp) =>
      _change('sendReachTestEmail', smtp.toJson(), () => _panels.testEmail);

  @override
  Future<PanelAttackSummary> attackSummary() =>
      _answer('attackSummary', () => _panels.attackSummary);

  @override
  Future<PanelAttackers> attackers({
    String kind = '',
    String country = '',
    int limit = 50,
    int offset = 0,
  }) => _answer('attackers $kind $country $limit $offset', () {
    final matching = [
      for (final attacker in _panels.attackers)
        if ((kind.isEmpty ||
                attacker.kinds.any((count) => count.kind == kind)) &&
            (country.isEmpty || attacker.country == country))
          attacker,
    ];
    return PanelAttackers(
      attackers: matching.skip(offset).take(limit).toList(),
      total: matching.length,
    );
  });

  @override
  Future<PanelAttackReport> attackReport(String ip) => _answer(
    'attackReport $ip',
    () =>
        _panels.attackReports[ip] ??
        (throw const PanelException(status: 404, code: 'not_found')),
  );

  @override
  Future<void> clearAttacks() => _change('clearAttacks', null, () {
    _panels
      ..attackers = const []
      ..attackSummary = const PanelAttackSummary();
  });

  @override
  Future<bool> setAttackLookup(bool lookup) =>
      _change('setAttackLookup', {'lookup': lookup}, () {
        _panels.attackSummary = _panels.attackSummary.copyWith(
          lookup: _panels.attackSummary.lookup.copyWith(enabled: lookup),
        );
        return lookup;
      });

  @override
  Future<List<PanelAuditEntry>> audit({int limit = 50, int? before}) => _answer(
    'audit $limit ${before ?? ''}'.trim(),
    () => _panels.audit
        .where((entry) => before == null || entry.id < before)
        .take(limit)
        .toList(),
  );

  @override
  Future<PanelApps> apps() => _answer('apps', () => _panels.apps);

  @override
  Future<void> runAppAction(String appId, String action) =>
      _change('app $appId $action', null, () {});

  @override
  Future<PanelHermes> hermes() => _answer('hermes', () => _panels.hermes);

  PanelHermesAgent _setAgent(
    String account,
    PanelHermesAgent Function(PanelHermesAgent agent) change,
  ) {
    final agents = [
      for (final agent in _panels.hermes.agents)
        agent.account == account ? change(agent) : agent,
    ];
    _panels.hermes = _panels.hermes.copyWith(agents: agents);
    return agents.firstWhere((agent) => agent.account == account);
  }

  @override
  Future<PanelHermesAgent> pauseHermes(String account, String reason) =>
      _change(
        'hermes-pause $account $reason'.trim(),
        {'reason': reason},
        () => _setAgent(
          account,
          (agent) => agent.copyWith(paused: true, pauseReason: reason),
        ),
      );

  @override
  Future<PanelHermesAgent> resumeHermes(String account) => _change(
    'hermes-resume $account',
    null,
    () => _setAgent(
      account,
      (agent) => agent.copyWith(paused: false, pauseReason: ''),
    ),
  );

  @override
  Future<PanelHermesAgent> setHermesModel(String account, String model) =>
      _change('hermes-model $account $model', {
        'model': model,
      }, () => _setAgent(account, (agent) => agent.copyWith(model: model)));

  @override
  Future<PanelHermesSoul> hermesSoul(String account) => _answer(
    'hermes-soul $account',
    () => _panels.hermesSouls[account] ?? const PanelHermesSoul(),
  );

  @override
  Future<void> setHermesSoul(String account, String text) => _change(
    'hermes-soul-save $account',
    {'text': text},
    () {
      _panels.hermesSouls[account] = PanelHermesSoul(text: text, exists: true);
      _setAgent(account, (agent) => agent.copyWith(soul: true));
    },
  );

  @override
  Future<void> runGatewayAction(String account, String unit, String action) =>
      _change('gateway $account $unit $action', null, () {});

  @override
  Future<List<String>> gatewayLog(String account, String unit) => _answer(
    'gateway-log $account $unit',
    () => _panels.gatewayLogs['$account/$unit'] ?? const [],
  );

  /// What the panel answers a wrong admin password with.
  static void _confirm(FakePanelAccount account, String password) {
    if (password != account.password) {
      throw const PanelException(
        status: 400,
        code: 'invalid',
        field: 'password',
      );
    }
  }

  FakePanelAccount _signedIn(PanelSession session) {
    final account = _panels.account;
    if (!account.sessions.contains(session.cookie)) {
      throw const PanelSessionEndedException();
    }
    return account;
  }

  @override
  Future<PanelLogin> login(String username, String password) =>
      _answer('login', () {
        final account = _panels.account;
        if (username != account.username || password != account.password) {
          throw const PanelException(status: 401, code: 'unauthorized');
        }
        return account.totp
            ? PanelTotpRequired(account.challenge)
            : PanelSignedIn(account._open(username));
      });

  @override
  Future<PanelSession> loginTotp(
    String username, {
    required String challenge,
    required String code,
  }) => _answer('loginTotp', () {
    final account = _panels.account;
    if (challenge != account.challenge) {
      throw const PanelException(
        status: 401,
        code: 'unauthorized',
        field: 'challenge',
      );
    }
    if (code != account.code) {
      throw const PanelException(
        status: 401,
        code: 'unauthorized',
        field: 'code',
      );
    }
    return account._open(username);
  });

  @override
  Future<void> logout(PanelSession session) => _answer('logout', () {
    _panels.account.sessions.remove(session.cookie);
  });

  @override
  Future<void> changePassword(
    PanelSession session, {
    required String current,
    required String next,
  }) => _change('changePassword', {'current': current, 'new': next}, () {
    final account = _signedIn(session);
    if (current != account.password) {
      throw const PanelException(
        status: 400,
        code: 'invalid',
        field: 'current',
        message: 'the current password is wrong',
      );
    }
    account
      ..password = next
      .._endOthers(session);
    if (account.keySessions.contains(session.cookie)) {
      account.sessions.remove(session.cookie);
    }
  });

  @override
  Future<bool> totpEnabled(PanelSession session) =>
      _answer('totpEnabled', () => _signedIn(session).totp);

  @override
  Future<PanelTotpSetup> setupTotp(PanelSession session) =>
      _change('setupTotp', null, () {
        final account = _signedIn(session);
        if (account.totp) {
          throw const PanelException(status: 409, code: 'conflict');
        }
        account._pendingTotp = true;
        return PanelTotpSetup(
          secret: account.totpSecret,
          uri:
              'otpauth://totp/Mintyx:${account.username}'
              '?secret=${account.totpSecret}&issuer=Mintyx',
        );
      });

  @override
  Future<void> enableTotp(
    PanelSession session, {
    required String password,
    required String code,
  }) => _change('enableTotp', {'password': password, 'code': code}, () {
    final account = _signedIn(session);
    if (account.totp) {
      throw const PanelException(status: 409, code: 'conflict');
    }
    if (password != account.password) {
      throw const PanelException(
        status: 400,
        code: 'invalid',
        field: 'password',
      );
    }
    if (!account._pendingTotp) {
      throw const PanelException(status: 409, code: 'conflict');
    }
    if (code != account.code) {
      throw const PanelException(status: 400, code: 'invalid', field: 'code');
    }
    account
      ..totp = true
      .._pendingTotp = false
      .._endOthers(session);
  });

  @override
  Future<void> disableTotp(
    PanelSession session, {
    required String password,
    required String code,
  }) => _change('disableTotp', {'password': password, 'code': code}, () {
    final account = _signedIn(session);
    if (!account.totp) {
      throw const PanelException(status: 409, code: 'conflict');
    }
    if (password != account.password) {
      throw const PanelException(
        status: 400,
        code: 'invalid',
        field: 'password',
      );
    }
    if (code != account.code) {
      throw const PanelException(status: 400, code: 'invalid', field: 'code');
    }
    account.totp = false;
  });

  @override
  Future<List<PanelToken>> tokens(PanelSession session) =>
      _answer('tokens', () => _signedIn(session).tokens);

  @override
  Future<PanelNewToken> createToken(
    PanelSession session, {
    required String name,
    required String scope,
    required String password,
    bool pairing = false,
  }) => _change(
    'createToken $name',
    {
      'name': name,
      'scope': scope,
      if (pairing) 'pairing': true,
      'password': password,
    },
    () {
      final account = _signedIn(session);
      _confirm(account, password);
      if (account.tokens.any((token) => token.name == name)) {
        throw const PanelException(
          status: 409,
          code: 'conflict',
          field: 'name',
        );
      }
      if (account.tokens.length >= 50) {
        throw const PanelException(
          status: 400,
          code: 'invalid',
          field: 'name',
          message: 'there are already 50 tokens; revoke some first',
        );
      }
      final token = PanelToken(
        id: _panels.nextId(),
        name: name,
        scope: scope,
        createdAt: DateTime.now(),
      );
      account.tokens = [...account.tokens, token];
      final secret = 'mtx_FakeNewToken${token.id}abcdefghijklmnop';
      if (pairing) {
        account.pairingTokens.add(secret);
      }
      return PanelNewToken(token: token, secret: secret);
    },
  );

  @override
  Future<List<PanelLoginKey>> exchangeToken(List<PanelNewLoginKey> keys) =>
      _change('exchangeToken', [for (final key in keys) key.scope], () {
        final account = _panels.account;
        if (token.isEmpty || account.revokedTokens.contains(token)) {
          throw const PanelException(status: 401, code: 'unauthorized');
        }
        if (!account.pairingTokens.contains(token)) {
          throw const PanelException(
            status: 403,
            code: 'forbidden',
            field: 'pairing',
          );
        }
        account.revokedTokens.add(token);
        final added = [for (final key in keys) account._addKey(_panels, key)];
        return added;
      });

  @override
  Future<PanelSession> keySession({bool write = true}) async {
    final key = write
        ? secrets.hardwareKey ?? secrets.loginKey
        : secrets.loginKey;
    if (key == null) {
      throw const PanelTokenMissingException();
    }
    if (_panels.loginKeys case final keys?) {
      await signWithDeviceKey(
        keys,
        key,
        hardware: identical(key, secrets.hardwareKey),
        message: PanelApi.loginKeyMessage,
        reason: server.name,
      );
    }
    return _answer('keySession', () {
      final account = _panels.account;
      final known = account.loginKeys
          .where((k) => k.publicKey == key.publicKey)
          .firstOrNull;
      if (known == null) {
        throw const PanelKeyRejectedException();
      }
      if (write && known.scope != PanelTokenScope.write) {
        throw const PanelException(
          status: 403,
          code: 'forbidden',
          field: 'scope',
        );
      }
      if (known.hardware) {
        account.touchIdPrompts++;
      }
      final session = account._open(account.username);
      account.keySessions.add(session.cookie);
      return session;
    });
  }

  @override
  Future<List<PanelLoginKey>> loginKeys(PanelSession session) => _answer(
    'loginKeys',
    () => [
      for (final key in _signedIn(session).loginKeys)
        _panels.account.listsPublicKeys ? key : key.copyWith(publicKey: ''),
    ],
  );

  @override
  Future<PanelLoginKey> addLoginKey(
    PanelSession session,
    PanelNewLoginKey key, {
    required String password,
  }) => _change('addLoginKey', key.scope, () {
    final account = _signedIn(session);
    _confirm(account, password);
    return account._addKey(_panels, key);
  });

  @override
  Future<void> setLoginKeyScope(PanelSession session, int id, String scope) =>
      _change('setLoginKeyScope $id', scope, () {
        final account = _signedIn(session);
        account.loginKeys = [
          for (final key in account.loginKeys)
            key.id == id ? key.copyWith(scope: scope) : key,
        ];
      });

  @override
  Future<void> deleteLoginKey(PanelSession session, int id) =>
      _change('deleteLoginKey $id', null, () {
        final account = _signedIn(session);
        account.loginKeys = [
          for (final key in account.loginKeys)
            if (key.id != id) key,
        ];
      });

  @override
  Future<void> deleteToken(PanelSession session, int id) =>
      _change('deleteToken $id', null, () {
        final account = _signedIn(session);
        if (!account.tokens.any((token) => token.id == id)) {
          throw const PanelException(
            status: 404,
            code: 'not_found',
            message: 'not found',
          );
        }
        account.tokens = [
          for (final token in account.tokens)
            if (token.id != id) token,
        ];
      });

  @override
  Future<String?> tlsFingerprint() =>
      _answer('tls', () => _panels.account.fingerprint);

  @override
  Future<PanelHostHealth> hostHealth() => _answer(
    'hostHealth',
    () =>
        _panels.hostHealths[server.name] ??
        _panels.hostHealth ??
        (throw const PanelException(
          status: 404,
          code: 'not_found',
          message: 'no such endpoint',
        )),
  );
}

/// The one admin of a [FakePanels]' panel; its two-step code never changes.
class FakePanelAccount {
  var username = 'admin';
  var password = 'correct horse battery';
  var totp = false;
  var code = '123456';
  var totpSecret = 'JBSWY3DPEHPK3PXP';
  var challenge = 'totp-challenge';
  String? fingerprint = fakePanelCertificate;
  var tokens = <PanelToken>[];
  var loginKeys = <PanelLoginKey>[];

  /// Tokens the panel no longer takes, such as one traded for login keys.
  final revokedTokens = <String>{};

  /// Tokens made for pairing, the only ones that may be traded for keys.
  final pairingTokens = {fakePanelToken};
  var touchIdPrompts = 0;

  /// False lists login keys as a panel too old to show their public keys.
  var listsPublicKeys = true;

  PanelLoginKey _addKey(FakePanels panels, PanelNewLoginKey key) {
    final added = PanelLoginKey(
      id: panels.nextId(),
      name: key.name,
      algorithm: key.hardware ? 'p256' : 'ed25519',
      hardware: key.hardware,
      scope: key.scope,
      publicKey: key.publicKey,
    );
    loginKeys = [...loginKeys, added];
    return added;
  }

  /// The cookies of the sessions the panel still knows.
  final sessions = <String>{};

  final keySessions = <String>{};
  var _pendingTotp = false;
  var _nextCookie = 1;

  PanelSession _open(String username) {
    final cookie = 'session-${_nextCookie++}';
    sessions.add(cookie);
    return PanelSession(username: username, cookie: cookie);
  }

  void _endOthers(PanelSession session) =>
      sessions.retainWhere((cookie) => cookie == session.cookie);
}

final _accounts = Expando<FakePanelAccount>();

extension FakePanelsAccount on FakePanels {
  FakePanelAccount get account => _accounts[this] ??= FakePanelAccount();
}

/// Makes keys named for their kind and count, and signs anything.
class FakeLoginKeys implements LoginKeys {
  var hardware = true;
  var made = 0;
  Exception? hardwareSignFailure;

  @override
  Future<bool> hardwareAvailable() async => hardware;

  @override
  Future<LoginKeyPair> create({required bool hardware}) async {
    made++;
    final kind = hardware ? 'hardware' : 'software';
    return (publicKey: '$kind-public-$made', privateKey: '$kind-private-$made');
  }

  @override
  Future<String> sign({
    required bool hardware,
    required String privateKey,
    required String message,
    required String reason,
  }) async {
    if (hardwareSignFailure case final failure? when hardware) {
      throw failure;
    }
    return 'signed';
  }
}
