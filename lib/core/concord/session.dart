import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:fl_clash/core/desktop/ipc_auth.dart';
import 'package:fl_clash/core/desktop/launcher.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';

import 'china_geodata.dart';
import 'models_adapter.dart';
import 'outbound_compat.dart';
import 'policy_builder.dart';
import 'udp_pair.dart';

const _rpcTimeout = Duration(seconds: 15);

final class ConcordRuleEntry {
  final String type;
  final String payload;
  final String target;

  const ConcordRuleEntry({
    required this.type,
    required this.payload,
    required this.target,
  });
}

final class ConcordPolicySession {
  final Socket _socket;
  final Directory home;
  final CoreProcessLease _lease;
  final Future<int> exitCode;
  final ChunkedStreamReader<int> _input;
  final int mixedPort;
  final String _sourceYaml;
  final ConcordPolicyOptions _baseOptions;

  int _id = 0;
  Future<void>? _closing;
  ConcordRoutingMode _routingMode;
  ConcordBuiltPolicy _policy;
  final Map<String, String> _selections;
  String? _activeUdpCarrier;

  ConcordPolicySession._({
    required Socket socket,
    required this.home,
    required CoreProcessLease lease,
    required this.exitCode,
    required this.mixedPort,
    required String sourceYaml,
    required ConcordPolicyOptions baseOptions,
    required ConcordBuiltPolicy policy,
  }) : _socket = socket,
       _lease = lease,
       _input = ChunkedStreamReader<int>(socket),
       _sourceYaml = sourceYaml,
       _baseOptions = baseOptions,
       _routingMode = baseOptions.routingMode,
       _policy = policy,
       _selections = Map<String, String>.from(policy.initialSelection),
       _activeUdpCarrier = policy.initialUdpCarrier;

  ConcordRoutingMode get routingMode => _routingMode;
  ConcordBuiltPolicy get policy => _policy;
  List<ConcordCompatibilityWarning> get warnings => _policy.warnings;
  String? get activeUdpCarrier => _activeUdpCarrier;
  Map<String, String> get selections =>
      Map<String, String>.unmodifiable(_selections);

  static Future<ConcordPolicySession> start({
    required String executable,
    required String sourceYaml,
    Directory? homeDir,
    ConcordRoutingMode routingMode = ConcordRoutingMode.global,
    bool includeLanRules = true,
    bool lanRejected = true,
    List<String> lanAllowList = const [],
    Directory? geodataSourceDir,
    Map<String, String> selectedGroups = const {},
    bool enableDns = false,
    @visibleForTesting
    Future<({CoreProcessLease lease, Future<int> exitCode})> Function(
      int port,
      String token,
    )?
    processLauncher,
  }) async {
    final home = await Directory.systemTemp.createTemp('myntra-concord-');
    CoreProcessLease? lease;
    Socket? socket;
    try {
      String? cnDomainPath;
      String? cnIpPath;
      if (geodataSourceDir != null) {
        final staged = await stageChinaGeodata(
          homeDir: home,
          sourceDir: geodataSourceDir,
        );
        cnDomainPath = staged.cnDomainPath;
        cnIpPath = staged.cnIpPath;
      }

      final port = await _reserveLoopbackPort();
      final baseOptions = ConcordPolicyOptions(
        mixedPort: port,
        routingMode: routingMode,
        includeLanRules: includeLanRules,
        lanRejected: lanRejected,
        lanAllowList: lanAllowList,
        cnDomainMrsPath: cnDomainPath,
        cnIpMrsPath: cnIpPath,
        selectedGroups: selectedGroups,
        enableDns: enableDns,
      );
      final built = buildConcordPolicy(sourceYaml, baseOptions);
      if (homeDir != null) {
        await _stageLocalProviders(
          built.config,
          sourceDir: homeDir,
          targetHome: home,
        );
      }

      final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      try {
        final token = createCoreSessionId();
        final Future<int> exitCodeFuture;
        if (processLauncher != null) {
          final launched = await processLauncher(listener.port, token);
          lease = launched.lease;
          exitCodeFuture = launched.exitCode;
        } else {
          final process = await Process.start(executable, ['${listener.port}']);
          lease = DirectCoreLease(sessionId: token, process: process);
          unawaited(process.stdout.drain<void>());
          unawaited(process.stderr.drain<void>());
          process.stdin.writeln(token);
          await process.stdin.close().timeout(_rpcTimeout);
          exitCodeFuture = process.exitCode;
        }
        socket = await listener.first.timeout(_rpcTimeout);

        final session = ConcordPolicySession._(
          socket: socket,
          home: home,
          lease: lease,
          exitCode: exitCodeFuture,
          mixedPort: port,
          sourceYaml: sourceYaml,
          baseOptions: baseOptions,
          policy: built,
        );
        await session._handshake(token);
        await session._applyCurrentPolicy();
        await session._call('engine.start', {});
        final hello = await session.hello();
        final engine = hello['engine'] as Map;
        if (engine['state'] != 'running' ||
            (engine['faults'] as List?)?.isNotEmpty == true) {
          throw StateError('Concord could not start its listener');
        }
        await session.syncUdpCarrier();
        return session;
      } finally {
        await listener.close();
      }
    } catch (_) {
      socket?.destroy();
      await _release(home, lease);
      rethrow;
    }
  }

  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    _socket.destroy();
    try {
      await _input.cancel();
    } finally {
      await _release(home, _lease);
    }
  }

  Future<void> _handshake(String token) async {
    final auth = IpcHandshake(token);
    await _send(auth.receive(await _read(16))!);
    auth.receive(await _read(32));
    if ((await hello())['protocol'] != 1) {
      throw const FormatException('Unsupported Concord protocol');
    }
    await _call('core.init', {'home': home.path});
  }

  Future<Map<String, dynamic>> hello() {
    return _call('core.hello', {
      'protocol': {'min': 1, 'max': 1},
      'client': {'name': 'Myntra', 'version': 'developer'},
    });
  }

  Future<Map<String, dynamic>> capabilities() {
    return _call('core.capabilities', {});
  }

  Future<List<Map<String, dynamic>>> lastWarnings() async {
    final result = await _call('core.lastWarnings', {});
    final items = result['warnings'];
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  Future<ProxiesData> getProxiesData() async {
    final groups = await _call('proxy.groups', {});
    final states = await _call('proxy.states', {});
    return concordGroupsToProxiesData(groups, statesResult: states);
  }

  Future<Map<String, dynamic>> getProxyDefinition(String name) async {
    final result = await _call('proxy.definition', {'name': name});
    final proxy = result['proxy'];
    return proxy is Map ? Map<String, dynamic>.from(proxy) : const {};
  }

  Future<void> selectProxy(String group, String proxy) async {
    if (group == concordUdpCarrierGroup) {
      throw ArgumentError('Myntra UDP carrier is managed automatically');
    }
    await _call('proxy.select', {'group': group, 'proxy': proxy});
    _selections[group] = proxy;
    await syncUdpCarrier();
  }

  Future<String?> syncUdpCarrier() async {
    final groupsResult = await _call('proxy.groups', {});
    final statesResult = await _call('proxy.states', {});
    final groupsByName = <String, Map<String, dynamic>>{};
    for (final item in (groupsResult['groups'] as List? ?? const [])) {
      if (item is Map && item['name'] is String) {
        groupsByName[item['name'] as String] = Map<String, dynamic>.from(item);
      }
    }
    final statesByName = <String, Map<String, dynamic>>{};
    for (final item in (statesResult['proxies'] as List? ?? const [])) {
      if (item is Map && item['name'] is String) {
        statesByName[item['name'] as String] = Map<String, dynamic>.from(item);
      }
    }

    final resolvedNodeName = _resolveTerminalNode(
      concordLockdownGroup,
      groupsByName,
    );

    final candidates = <ConcordOutboundCandidate>[];
    ConcordOutboundCandidate? selectedCandidate;
    for (final item in (groupsResult['nodes'] as List? ?? const [])) {
      if (item is! Map || item['name'] is! String) continue;
      final name = item['name'] as String;
      final type = ((item['type'] as String?) ?? '').toLowerCase();
      if (isConcordServerlessType(type) ||
          concordReservedProxyNames.contains(name)) {
        continue;
      }
      final state = statesByName[name];
      final supportUdp = (state?['udp'] as bool?) ?? false;
      Map<String, dynamic> def;
      try {
        def = await getProxyDefinition(name);
      } on StateError {
        def = const {};
      }
      final server = (def['server'] as String?) ?? '';
      final candidate = ConcordOutboundCandidate(
        name: name,
        type: type,
        server: server,
        supportUdp: supportUdp,
      );
      candidates.add(candidate);
      if (name == resolvedNodeName) {
        selectedCandidate = candidate;
      }
    }

    final carrier = pairUdpCarrier(selectedCandidate, candidates);
    final target = carrier ?? 'REJECT';
    await _call('proxy.select', {
      'group': concordUdpCarrierGroup,
      'proxy': target,
    });
    _selections[concordUdpCarrierGroup] = target;
    _activeUdpCarrier = carrier;
    return carrier;
  }

  Future<Delay> testDelay(
    String proxy, {
    required String url,
    int timeoutMs = 5000,
    String? expectedStatus,
  }) async {
    final result = await _call('delay.test', {
      'proxy': proxy,
      'url': url,
      'timeout': timeoutMs,
      'expected': ?expectedStatus,
    });
    return concordDelayToModel(result);
  }

  Future<List<ExternalProvider>> listProviders() async {
    final result = await _call('provider.list', {});
    return concordProviderListToModels(result);
  }

  Future<ExternalProvider> getProvider(String name) async {
    final result = await _call('provider.get', {'name': name});
    return concordProviderToModel(result);
  }

  Future<ExternalProvider> updateProvider(String name) async {
    await _call('provider.update', {'name': name});
    await syncUdpCarrier();
    return getProvider(name);
  }

  Future<ExternalProvider> sideLoadProvider(String name, String data) async {
    await _call('provider.sideLoad', {'name': name, 'data': data});
    await syncUdpCarrier();
    return getProvider(name);
  }

  Future<void> healthCheckProvider(String name) async {
    await _call('provider.healthCheck', {'name': name});
  }

  Future<List<ConcordRuleEntry>> listRules() async {
    final result = await _call('rule.list', {});
    final raw = result['rules'];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map)
          ConcordRuleEntry(
            type: (item['type'] as String?) ?? '',
            payload: (item['payload'] as String?) ?? '',
            target: (item['target'] as String?) ?? '',
          ),
    ];
  }

  Future<void> setRoutingMode(ConcordRoutingMode mode) async {
    if (_routingMode == mode) return;
    _routingMode = mode;
    final options = ConcordPolicyOptions(
      mixedPort: _baseOptions.mixedPort,
      routingMode: mode,
      includeLanRules: _baseOptions.includeLanRules,
      lanRejected: _baseOptions.lanRejected,
      lanAllowList: _baseOptions.lanAllowList,
      cnDomainMrsPath: _baseOptions.cnDomainMrsPath,
      cnIpMrsPath: _baseOptions.cnIpMrsPath,
      selectedGroups: _selections,
      enableDns: _baseOptions.enableDns,
    );
    _policy = buildConcordPolicy(_sourceYaml, options);
    await _applyCurrentPolicy();
    await syncUdpCarrier();
  }

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> lines,
  ) async {
    final result = await _call('convert.decodeLinks', {'lines': lines});
    final raw = result['results'];
    if (raw is! List) return const [];
    return [
      for (final entry in raw)
        if (entry is List)
          [
            for (final item in entry)
              if (item is Map) Map<String, dynamic>.from(item),
          ]
        else
          const [],
    ];
  }

  Future<List<String>> encodeShareLinks(
    List<Map<String, dynamic>> proxies,
  ) async {
    final result = await _call('convert.encodeLinks', {'proxies': proxies});
    final raw = result['links'];
    if (raw is! List) return const [];
    return [for (final item in raw) '$item'];
  }

  Future<void> _applyCurrentPolicy() async {
    final configFile = File('${home.path}/config.yaml');
    await configFile.writeAsString(_policy.content);
    final validateResult = await _call('config.validate', {
      'profile': {'path': configFile.path},
    });
    final issues = validateResult['issues'] as List? ?? const [];
    if (issues.isNotEmpty) {
      final msg = issues
          .map((item) => (item as Map)['message'] as String? ?? '$item')
          .join('\n');
      throw FormatException('Invalid Concord profile: $msg');
    }
    await _call('config.apply', {'selection': _policy.initialSelection});
  }

  String? _resolveTerminalNode(
    String startGroup,
    Map<String, Map<String, dynamic>> groupsByName,
  ) {
    final seen = <String>{};
    var current = startGroup;
    while (groupsByName.containsKey(current)) {
      if (!seen.add(current)) return null;
      final group = groupsByName[current]!;
      final now = group['now'];
      if (now is! String || now.isEmpty) return null;
      current = now;
    }
    return current;
  }

  Future<Map<String, dynamic>> _call(
    String method,
    Map<String, Object> params,
  ) async {
    final id = ++_id;
    await _send(
      utf8.encode(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': id,
          'method': method,
          'params': params,
        }),
      ),
    );
    final reply =
        jsonDecode(utf8.decode(await _read(4 << 20).timeout(_rpcTimeout)))
            as Map;
    if (reply['jsonrpc'] != '2.0' || reply['id'] != id) {
      throw const FormatException('Unexpected Concord response');
    }
    if (reply.containsKey('error')) {
      final err = reply['error'];
      throw StateError('Concord rejected $method: $err');
    }
    return (reply['result'] as Map?)?.cast<String, dynamic>() ?? const {};
  }

  Future<void> _send(List<int> body) {
    final header = ByteData(4)..setUint32(0, body.length, Endian.little);
    _socket.add(header.buffer.asUint8List());
    _socket.add(body);
    return _socket.flush();
  }

  Future<Uint8List> _read(int limit) async {
    final header = await _input.readBytes(4);
    if (header.length != 4) {
      throw const FormatException('Missing Concord frame header');
    }
    final length = ByteData.sublistView(header).getUint32(0, Endian.little);
    if (length == 0 || length > limit) {
      throw const FormatException('Invalid Concord frame length');
    }
    final body = await _input.readBytes(length);
    if (body.length != length) {
      throw const FormatException('Truncated Concord frame');
    }
    return body;
  }
}

Future<int> _reserveLoopbackPort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

Future<void> _stageLocalProviders(
  Map<String, dynamic> config, {
  required Directory sourceDir,
  required Directory targetHome,
}) async {
  final sourceRoot = sourceDir.absolute.uri;
  final targetRoot = targetHome.absolute.uri;
  for (final sectionKey in const ['proxy-providers', 'rule-providers']) {
    final section = config[sectionKey];
    if (section is! Map) continue;
    for (final value in section.values) {
      if (value is! Map) continue;
      final relPath = value['path'];
      if (relPath is! String || relPath.trim().isEmpty) continue;
      final normalized = relPath.replaceAll('\\', '/');
      if (normalized.startsWith('/') ||
          RegExp(r'^[A-Za-z]:').hasMatch(normalized)) {
        continue;
      }
      final srcUri = sourceRoot.resolve(normalized);
      if (!srcUri.path.startsWith(sourceRoot.path)) continue;
      final srcFile = File.fromUri(srcUri);
      if (!await srcFile.exists()) continue;
      final dstUri = targetRoot.resolve(normalized);
      if (!dstUri.path.startsWith(targetRoot.path)) continue;
      final dstFile = File.fromUri(dstUri);
      await dstFile.parent.create(recursive: true);
      await srcFile.copy(dstFile.path);
    }
  }
}

Future<void> _release(Directory home, CoreProcessLease? lease) async {
  try {
    if (lease != null && !(await lease.stop(_rpcTimeout)).exitConfirmed) {
      throw StateError('Concord did not stop');
    }
  } finally {
    if (await home.exists()) {
      await home.delete(recursive: true);
    }
  }
}
