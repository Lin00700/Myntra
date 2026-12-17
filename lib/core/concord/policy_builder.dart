import 'dart:convert';

import 'package:fl_clash/common/yaml.dart';
import 'package:yaml/yaml.dart' show YamlException;

import 'china_geodata.dart';
import 'outbound_compat.dart';
import 'udp_pair.dart';

const concordLockdownGroup = 'Myntra';
const concordSafeguardGroup = 'Safeguard';

const concordSafeguardedDomains = <String>[
  'anthropic.com',
  'claude.ai',
  'claude.com',
  'claudeusercontent.com',
  'sentry.io',
];

const concordSafeguardedProcesses = <String>['claude*'];

const _serverlessAdapters = 'Direct|Compatible|Pass|PassRule|Dns|Rematch|Pair';

const _allMemberKeys = <String>[
  'include-all',
  'include-all-proxies',
  'include-all-providers',
];

const _ipv4LocalPrefixes = <String>[
  '0.0.0.0/8',
  '10.0.0.0/8',
  '127.0.0.0/8',
  '169.254.0.0/16',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '224.0.0.0/4',
  '255.255.255.255/32',
];

const _killswitchLocalPrefixes = <String>{
  '0.0.0.0/8',
  '10.0.0.0/8',
  '169.254.0.0/16',
  '172.16.0.0/12',
  '192.168.0.0/16',
  '224.0.0.0/4',
  '255.255.255.255/32',
};

enum ConcordRoutingMode { global, chinaDirect }

final class ConcordPolicyOptions {
  final int mixedPort;
  final ConcordRoutingMode routingMode;
  final bool includeLanRules;
  final bool lanRejected;
  final List<String> lanAllowList;
  final String? cnDomainMrsPath;
  final String? cnIpMrsPath;
  final Map<String, String> selectedGroups;
  final bool enableDns;

  const ConcordPolicyOptions({
    required this.mixedPort,
    this.routingMode = ConcordRoutingMode.global,
    this.includeLanRules = true,
    this.lanRejected = true,
    this.lanAllowList = const [],
    this.cnDomainMrsPath,
    this.cnIpMrsPath,
    this.selectedGroups = const {},
    this.enableDns = false,
  });
}

final class ConcordBuiltPolicy {
  final String content;
  final Map<String, dynamic> config;
  final List<String> selectableNodes;
  final List<String> allNodes;
  final Map<String, String> initialSelection;
  final String? initialUdpCarrier;
  final List<String> pinnedRules;
  final List<ConcordCompatibilityWarning> warnings;

  const ConcordBuiltPolicy({
    required this.content,
    required this.config,
    required this.selectableNodes,
    required this.allNodes,
    required this.initialSelection,
    required this.initialUdpCarrier,
    required this.pinnedRules,
    required this.warnings,
  });
}

List<String> buildSafeguardRuleLines() {
  return [
    for (final domain in concordSafeguardedDomains)
      'DOMAIN-SUFFIX,$domain,$concordSafeguardGroup',
    for (final pattern in concordSafeguardedProcesses)
      'PROCESS-NAME-WILDCARD,$pattern,$concordSafeguardGroup',
  ];
}

List<String> buildLockdownLanRules({
  bool lanRejected = true,
  List<String> lanAllowList = const [],
}) {
  return [
    'IP-CIDR6,::/0,REJECT,no-resolve',
    for (final prefix in lanAllowList)
      if (!prefix.contains(':')) 'IP-CIDR,$prefix,DIRECT,no-resolve',
    for (final prefix in _ipv4LocalPrefixes)
      'IP-CIDR,$prefix,${lanRejected && _killswitchLocalPrefixes.contains(prefix) ? 'REJECT' : 'DIRECT'},no-resolve',
  ];
}

ConcordBuiltPolicy buildConcordPolicy(
  String source,
  ConcordPolicyOptions options,
) {
  final Object? document;
  try {
    document = loadPlainYaml(source);
  } on YamlException {
    throw const FormatException('Invalid YAML');
  }
  if (document is! Map) {
    throw const FormatException('Profile must be a YAML mapping');
  }

  final rawProxies = _extractMapList(document['proxies']);
  final rawGroups = _extractMapList(document['proxy-groups']);
  final rawProxyProviders = _extractNamedMap(document['proxy-providers']);
  final rawRuleProviders = _extractNamedMap(document['rule-providers']);
  final rawRules = _extractStringList(document['rules']);

  if (rawProxies.isEmpty && rawProxyProviders.isEmpty) {
    throw const FormatException('No inline proxies or proxy providers');
  }

  final validProxies = <Map<String, dynamic>>[];
  final proxyNames = <String>{};
  for (final node in rawProxies) {
    final type = node['type'];
    final server = node['server'];
    final name = node['name'];
    if (type is! String ||
        type.trim().isEmpty ||
        server is! String ||
        server.trim().isEmpty ||
        isConcordServerlessType(type)) {
      throw const FormatException('Invalid proxy');
    }
    if (name is! String ||
        name.trim().isEmpty ||
        !proxyNames.add(name) ||
        concordReservedProxyNames.contains(name)) {
      throw const FormatException('Invalid proxy name');
    }
    validProxies.add(Map<String, dynamic>.from(node));
  }

  final warnings = analyzeOutboundCompatibility(validProxies);

  final proxyProviders = validProxies.isNotEmpty
      ? _downloadThroughServer(rawProxyProviders)
      : {
          for (final entry in rawProxyProviders.entries)
            entry.key: Map<String, dynamic>.from(entry.value),
        };
  final ruleProviders = _downloadThroughServer(rawRuleProviders);

  final pinResult = _pinProfileRules(
    proxies: validProxies,
    rawGroups: rawGroups,
    rawRules: rawRules,
    ruleProviders: ruleProviders,
  );

  final naiveServers = <String>{};
  for (final proxy in validProxies) {
    if (((proxy['type'] as String?) ?? '').toLowerCase() == 'naive') {
      naiveServers.add(normalizeServerHost(proxy['server'] as String));
    }
  }

  final selectableNodes = <String>[];
  final allNodes = <String>[];
  final candidates = <ConcordOutboundCandidate>[];
  for (final proxy in validProxies) {
    final name = proxy['name'] as String;
    final type = (proxy['type'] as String).toLowerCase();
    final server = proxy['server'] as String;
    allNodes.add(name);
    candidates.add(
      ConcordOutboundCandidate(
        name: name,
        type: type,
        server: server,
        supportUdp: proxySupportsUdpByConfig(proxy),
      ),
    );
    if (!isPairedUdpNode(proxy, naiveServers)) {
      selectableNodes.add(name);
    }
  }

  final myntraGroup = _buildLockdownGroup(
    name: concordLockdownGroup,
    members: selectableNodes,
    hasProviders: proxyProviders.isNotEmpty,
  );
  final safeguardGroup = _buildLockdownGroup(
    name: concordSafeguardGroup,
    members: [concordLockdownGroup, ...selectableNodes],
    hasProviders: proxyProviders.isNotEmpty,
  );
  final udpGroup = _buildUdpGroup(
    allNodes,
    hasProviders: proxyProviders.isNotEmpty,
  );

  final profileGroups = <Map<String, dynamic>>[
    for (final group in pinResult.groups)
      if (!const {
        concordLockdownGroup,
        concordSafeguardGroup,
        concordUdpCarrierGroup,
      }.contains(group['name']))
        group,
  ];

  final mergedRuleProviders = <String, Map<String, dynamic>>{
    ...pinResult.ruleProviders,
  };
  final chinaDirectRules = <String>[];
  if (options.routingMode == ConcordRoutingMode.chinaDirect) {
    final chinaProviders = buildChinaDirectRuleProviders(
      cnDomainMrsPath: options.cnDomainMrsPath,
      cnIpMrsPath: options.cnIpMrsPath,
    );
    mergedRuleProviders.addAll(chinaProviders);
    chinaDirectRules.addAll(
      buildChinaDirectRuleLines(
        hasCnDomain: chinaProviders.containsKey(concordCnDomainProvider),
        hasCnIp: chinaProviders.containsKey(concordCnIpProvider),
      ),
    );
  }

  final rules = <String>[
    if (options.includeLanRules)
      ...buildLockdownLanRules(
        lanRejected: options.lanRejected,
        lanAllowList: options.lanAllowList,
      )
    else
      'IP-CIDR6,::/0,REJECT,no-resolve',
    ...buildSafeguardRuleLines(),
    ...chinaDirectRules,
    ...pinResult.pinnedRules,
    'NETWORK,UDP,$concordUdpCarrierGroup',
    'NETWORK,TCP,$concordLockdownGroup',
    'MATCH,REJECT',
  ];

  final requestedMain = options.selectedGroups[concordLockdownGroup];
  final canPreserveProviderSelection =
      proxyProviders.isNotEmpty &&
      requestedMain != null &&
      requestedMain.isNotEmpty &&
      !concordReservedProxyNames.contains(requestedMain);
  final initialMain =
      (requestedMain != null &&
          (selectableNodes.contains(requestedMain) ||
              canPreserveProviderSelection))
      ? requestedMain
      : (selectableNodes.isNotEmpty ? selectableNodes.first : null);
  final selectedCandidate = initialMain == null
      ? null
      : candidates.cast<ConcordOutboundCandidate?>().firstWhere(
          (item) => item?.name == initialMain,
          orElse: () => null,
        );
  final initialUdpCarrier = pairUdpCarrier(selectedCandidate, candidates);

  final initialSelection = <String, String>{
    for (final entry in options.selectedGroups.entries)
      if (entry.key != concordUdpCarrierGroup) entry.key: entry.value,
    concordLockdownGroup: ?initialMain,
    concordUdpCarrierGroup: initialUdpCarrier ?? 'REJECT',
  };

  final config = <String, dynamic>{
    'mode': 'rule',
    'ipv6': false,
    'mixed-port': options.mixedPort,
    'bind-address': '127.0.0.1',
    'allow-lan': false,
    if (validProxies.isNotEmpty) 'proxies': validProxies,
    if (proxyProviders.isNotEmpty) 'proxy-providers': proxyProviders,
    'proxy-groups': [myntraGroup, safeguardGroup, udpGroup, ...profileGroups],
    if (mergedRuleProviders.isNotEmpty) 'rule-providers': mergedRuleProviders,
    'rules': rules,
    if (options.enableDns) 'dns': buildLockdownDns(),
  };

  return ConcordBuiltPolicy(
    content: jsonEncode(config),
    config: config,
    selectableNodes: List<String>.unmodifiable(selectableNodes),
    allNodes: List<String>.unmodifiable(allNodes),
    initialSelection: Map<String, String>.unmodifiable(initialSelection),
    initialUdpCarrier: initialUdpCarrier,
    pinnedRules: List<String>.unmodifiable(pinResult.pinnedRules),
    warnings: List<ConcordCompatibilityWarning>.unmodifiable(warnings),
  );
}

/// Routes a merged profile the way the app's mode asks. Global mode, a server
/// list with no rules of its own and a [guarded] run leave through the server
/// picked on Home as the standard edition does, since a guarded run promises
/// that nothing leaves directly; any other profile keeps its rules.
Map<String, dynamic> routeConcordProfile(
  Map<String, dynamic> config, {
  bool guarded = false,
  List<String> lanRules = const [],
  ({String? cnDomainPath, String? cnIpPath}) geodata = (
    cnDomainPath: null,
    cnIpPath: null,
  ),
}) {
  final proxies = [
    for (final proxy in _extractMapList(config['proxies']))
      if (proxy['name'] != concordUdpCarrierGroup) proxy,
  ];
  final groups = [
    for (final group in _extractMapList(config['proxy-groups']))
      if (group['name'] != concordUdpCarrierGroup) group,
  ];
  final rules = _extractStringList(config['rules']);
  final providers = _extractNamedMap(config['proxy-providers']);
  final global = config['mode'] == 'global';
  final ownGroups = _appGroups(
    proxies,
    hasProviders: providers.isNotEmpty,
    hasLockdownGroup: [
      ...proxies,
      ...groups,
    ].any((item) => item['name'] == concordLockdownGroup),
  );
  if (!global && !guarded && !_sendsAllToLockdownGroup(rules)) {
    return {
      ...config,
      'mode': 'rule',
      'proxy-groups': [...ownGroups, ...groups],
      'rules': [...lanRules, ...rules],
    };
  }
  final pins = _pinProfileRules(
    proxies: proxies,
    rawGroups: groups,
    rawRules: rules,
    ruleProviders: _downloadThroughServer(
      _extractNamedMap(config['rule-providers']),
    ),
  );
  final china = global
      ? const <String, Map<String, dynamic>>{}
      : buildChinaDirectRuleProviders(
          cnDomainMrsPath: geodata.cnDomainPath,
          cnIpMrsPath: geodata.cnIpPath,
        );
  return {
    for (final MapEntry(:key, :value) in config.entries)
      if (key != 'sub-rules') key: value,
    'mode': 'rule',
    if (proxies.isNotEmpty && providers.isNotEmpty)
      'proxy-providers': _downloadThroughServer(providers),
    'proxy-groups': [...ownGroups, ...pins.groups],
    'rule-providers': {...pins.ruleProviders, ...china},
    'rules': [
      ...lanRules,
      if (china.isNotEmpty)
        ...buildChinaDirectRuleLines(
          hasCnDomain: china.containsKey(concordCnDomainProvider),
          hasCnIp: china.containsKey(concordCnIpProvider),
        ),
      ...pins.pinnedRules,
      'NETWORK,UDP,$concordUdpCarrierGroup',
      'NETWORK,TCP,$concordLockdownGroup',
      'MATCH,REJECT',
    ],
  };
}

bool _sendsAllToLockdownGroup(List<String> rules) => rules
    .map(_parseRule)
    .any((rule) => rule.type == 'MATCH' && rule.target == concordLockdownGroup);

List<Map<String, dynamic>> _appGroups(
  List<Map<String, dynamic>> proxies, {
  required bool hasProviders,
  required bool hasLockdownGroup,
}) {
  final servers = [
    for (final proxy in proxies)
      if (!isConcordServerlessType('${proxy['type'] ?? ''}')) proxy,
  ];
  final naiveServers = {
    for (final proxy in servers)
      if ('${proxy['type']}'.toLowerCase() == 'naive')
        normalizeServerHost('${proxy['server'] ?? ''}'),
  };
  return [
    if (!hasLockdownGroup)
      _buildLockdownGroup(
        name: concordLockdownGroup,
        members: [
          for (final proxy in servers)
            if (!isPairedUdpNode(proxy, naiveServers)) '${proxy['name']}',
        ],
        hasProviders: hasProviders,
      ),
    _buildUdpGroup([
      for (final proxy in servers) '${proxy['name']}',
    ], hasProviders: hasProviders),
  ];
}

Map<String, dynamic> _buildUdpGroup(
  List<String> nodes, {
  required bool hasProviders,
}) => {
  'name': concordUdpCarrierGroup,
  'type': 'select',
  'hidden': true,
  'empty-fallback': 'REJECT',
  'proxies': ['REJECT', ...nodes],
  if (hasProviders) ...{
    'include-all-providers': true,
    'exclude-type': _serverlessAdapters,
  },
};

Map<String, dynamic> _buildLockdownGroup({
  required String name,
  required List<String> members,
  required bool hasProviders,
}) {
  final group = <String, dynamic>{
    'name': name,
    'type': 'select',
    'empty-fallback': 'REJECT',
  };
  if (hasProviders) {
    group['include-all-providers'] = true;
    group['exclude-type'] = _serverlessAdapters;
    if (members.isNotEmpty) {
      group['proxies'] = members;
    }
  } else {
    group['proxies'] = members.isNotEmpty ? members : ['REJECT'];
  }
  return group;
}

Map<String, dynamic> buildLockdownDns() {
  const remoteNameservers = [
    'https://1.1.1.1/dns-query',
    'https://8.8.8.8/dns-query',
  ];
  const chinaNameservers = [
    'https://223.5.5.5/dns-query',
    'https://1.12.12.12/dns-query',
  ];
  return {
    'enable': true,
    'ipv6': false,
    'enhanced-mode': 'fake-ip',
    'fake-ip-range': '198.18.0.1/16',
    'fake-ip-filter': [
      '+.lan',
      '+.local',
      '+.localdomain',
      '+.home.arpa',
      '+.msftconnecttest.com',
      '+.msftncsi.com',
    ],
    'respect-rules': true,
    'nameserver': remoteNameservers,
    'default-nameserver': ['223.5.5.5', '119.29.29.29'],
    'proxy-server-nameserver': chinaNameservers,
    'direct-nameserver': chinaNameservers,
    'nameserver-policy': {
      for (final domain in concordSafeguardedDomains)
        '+.$domain': remoteNameservers,
    },
  };
}

Map<String, Map<String, dynamic>> _downloadThroughServer(
  Map<String, Map<String, dynamic>> providers,
) {
  final result = <String, Map<String, dynamic>>{};
  for (final entry in providers.entries) {
    final copy = Map<String, dynamic>.from(entry.value);
    if (copy['type'] == 'http') {
      copy['proxy'] = concordLockdownGroup;
    }
    result[entry.key] = copy;
  }
  return result;
}

enum _Reach { nothing, reject, server }

final class _PinResult {
  final List<String> pinnedRules;
  final List<Map<String, dynamic>> groups;
  final Map<String, Map<String, dynamic>> ruleProviders;

  const _PinResult({
    required this.pinnedRules,
    required this.groups,
    required this.ruleProviders,
  });
}

_PinResult _pinProfileRules({
  required List<Map<String, dynamic>> proxies,
  required List<Map<String, dynamic>> rawGroups,
  required List<String> rawRules,
  required Map<String, Map<String, dynamic>> ruleProviders,
}) {
  final nodes = <String, _Reach>{
    'REJECT': _Reach.reject,
    'REJECT-DROP': _Reach.reject,
  };
  for (final proxy in proxies) {
    final name = (proxy['name'] as String?) ?? '';
    final type = ((proxy['type'] as String?) ?? '').toLowerCase();
    if (type == 'reject') {
      nodes[name] = _Reach.reject;
    } else if (!isConcordServerlessType(type)) {
      nodes[name] = _Reach.server;
    }
  }
  final groupsByName = <String, Map<String, dynamic>>{};
  for (final group in rawGroups) {
    final name = group['name'];
    if (name is String && name.isNotEmpty) {
      groupsByName[name] = Map<String, dynamic>.from(group);
    }
  }

  var rules = rawRules;
  var catchAll = <String>[];
  final matchIndex = rules.indexWhere(
    (line) => _parseRule(line).type == 'MATCH',
  );
  if (matchIndex >= 0) {
    final parsed = _parseRule(rules[matchIndex]);
    catchAll = _defaultPath(parsed.target, groupsByName);
    rules = rules.sublist(0, matchIndex);
  }

  final pinned = <String>[];
  final usedProviders = <String>{};
  final reachedGroups = <String>{};

  for (final line in rules) {
    final parsed = _parseRule(line);
    if (parsed.type.isEmpty ||
        parsed.type == 'SUB-RULE' ||
        _usesExternalGeoRule(parsed.type, parsed.payload) ||
        !_keepsTarget(parsed.target, catchAll, nodes, groupsByName)) {
      continue;
    }
    final referencedSets = _extractRuleSetRefs(parsed.type, parsed.payload);
    if (referencedSets.any((name) => !ruleProviders.containsKey(name))) {
      continue;
    }
    usedProviders.addAll(referencedSets);
    _collectGroups(parsed.target, groupsByName, reachedGroups);
    pinned.add(line);
  }

  final filteredRuleProviders = <String, Map<String, dynamic>>{
    for (final entry in ruleProviders.entries)
      if (usedProviders.contains(entry.key)) entry.key: entry.value,
  };

  final updatedGroups = <Map<String, dynamic>>[];
  for (final group in rawGroups) {
    final name = group['name'] as String?;
    if (name != null && reachedGroups.contains(name)) {
      updatedGroups.add(_serverOnlyGroup(group, nodes, groupsByName));
    } else {
      updatedGroups.add(Map<String, dynamic>.from(group));
    }
  }

  return _PinResult(
    pinnedRules: pinned,
    groups: updatedGroups,
    ruleProviders: filteredRuleProviders,
  );
}

bool _takesMembersAtRuntime(Map<String, dynamic> group) {
  if (_extractStringList(group['use']).isNotEmpty) {
    return true;
  }
  for (final key in _allMemberKeys) {
    if (group[key] == true || '${group[key]}' == 'true') {
      return true;
    }
  }
  return false;
}

bool _excludesMembers(Map<String, dynamic> group) {
  final filter = group['exclude-filter'];
  final types = group['exclude-type'];
  return (filter is String && filter.isNotEmpty) ||
      (types is String && types.isNotEmpty);
}

_Reach _reachOf(
  String name,
  Map<String, _Reach> nodes,
  Map<String, Map<String, dynamic>> groups,
  Set<String> seen,
) {
  final group = groups[name];
  if (group == null) {
    return nodes[name] ?? _Reach.nothing;
  }
  if (_takesMembersAtRuntime(group)) {
    return _Reach.server;
  }
  if (!seen.add(name)) {
    return _Reach.nothing;
  }
  var best = _Reach.nothing;
  for (final member in _extractStringList(group['proxies'])) {
    final r = _reachOf(member, nodes, groups, Set<String>.from(seen));
    if (r.index > best.index) {
      best = r;
    }
  }
  return best;
}

List<String> _defaultPath(
  String start,
  Map<String, Map<String, dynamic>> groups,
) {
  final path = <String>[start];
  var current = start;
  while (true) {
    final group = groups[current];
    if (group == null) return path;
    final members = _extractStringList(group['proxies']);
    if (group['type'] != 'select' ||
        members.isEmpty ||
        _excludesMembers(group)) {
      return path;
    }
    current = members.first;
    if (path.contains(current)) {
      return path;
    }
    path.add(current);
  }
}

bool _keepsTarget(
  String target,
  List<String> catchAll,
  Map<String, _Reach> nodes,
  Map<String, Map<String, dynamic>> groups,
) {
  final path = _defaultPath(target, groups);
  final reach = _reachOf(path.last, nodes, groups, <String>{});
  if (reach == _Reach.reject) {
    return true;
  }
  if (reach == _Reach.server) {
    return !path.any(catchAll.contains);
  }
  return false;
}

Map<String, dynamic> _serverOnlyGroup(
  Map<String, dynamic> group,
  Map<String, _Reach> nodes,
  Map<String, Map<String, dynamic>> groups,
) {
  final copy = Map<String, dynamic>.from(group);
  final members = _extractStringList(copy['proxies']).where((name) {
    if (groups.containsKey(name)) return true;
    return (nodes[name] ?? _Reach.nothing) != _Reach.nothing;
  }).toList();
  if (members.isEmpty && !_takesMembersAtRuntime(copy)) {
    members.add('REJECT');
  }
  final existingExclude = (copy['exclude-type'] as String?) ?? '';
  final combinedExclude = existingExclude.isEmpty
      ? _serverlessAdapters
      : '$existingExclude|$_serverlessAdapters';
  copy['proxies'] = members;
  copy['exclude-type'] = combinedExclude;
  copy['empty-fallback'] = 'REJECT';
  return copy;
}

void _collectGroups(
  String name,
  Map<String, Map<String, dynamic>> groups,
  Set<String> into,
) {
  final group = groups[name];
  if (group == null || !into.add(name)) {
    return;
  }
  for (final member in _extractStringList(group['proxies'])) {
    _collectGroups(member, groups, into);
  }
}

bool _usesExternalGeoRule(String type, String payload) {
  switch (type) {
    case 'GEOSITE':
    case 'IP-ASN':
    case 'SRC-IP-ASN':
      return true;
    case 'GEOIP':
    case 'SRC-GEOIP':
      return payload.trim().toLowerCase() != 'lan';
    case 'AND':
    case 'OR':
    case 'NOT':
      final upper = payload.toUpperCase();
      if (upper.contains('GEOSITE,') ||
          upper.contains('IP-ASN,') ||
          upper.contains('SRC-IP-ASN,')) {
        return true;
      }
      final geoMatches = RegExp(
        r'(?:^|[(,])\s*(?:SRC-)?GEOIP\s*,\s*([^,)]+)',
      ).allMatches(upper);
      for (final match in geoMatches) {
        final code = (match.group(1) ?? '').trim();
        if (code.isNotEmpty && code != 'LAN') {
          return true;
        }
      }
      return false;
    default:
      return false;
  }
}

List<String> _extractRuleSetRefs(String type, String payload) {
  if (type == 'RULE-SET') {
    final name = payload.trim();
    return name.isEmpty ? const [] : [name];
  }
  if (type != 'AND' && type != 'OR' && type != 'NOT') {
    return const [];
  }
  final matches = RegExp(
    r'\(\s*RULE-SET\s*,\s*([^,)]+)',
    caseSensitive: false,
  ).allMatches(payload);
  return [
    for (final match in matches)
      if ((match.group(1) ?? '').trim().isNotEmpty) match.group(1)!.trim(),
  ];
}

({String type, String payload, String target}) _parseRule(String line) {
  final trimmed = line.trim();
  if (trimmed.isEmpty) {
    return (type: '', payload: '', target: '');
  }
  final firstComma = trimmed.indexOf(',');
  if (firstComma < 0) {
    return (type: trimmed.toUpperCase(), payload: '', target: '');
  }
  final type = trimmed.substring(0, firstComma).trim().toUpperCase();
  final rest = trimmed.substring(firstComma + 1).trim();
  if (type == 'MATCH') {
    return (type: type, payload: '', target: rest.split(',').first.trim());
  }
  if (type == 'AND' || type == 'OR' || type == 'NOT') {
    final lastComma = rest.lastIndexOf(',');
    if (lastComma < 0) {
      return (type: type, payload: rest, target: '');
    }
    return (
      type: type,
      payload: rest.substring(0, lastComma).trim(),
      target: rest.substring(lastComma + 1).trim(),
    );
  }
  final parts = rest.split(',');
  if (parts.length < 2) {
    return (type: type, payload: rest, target: '');
  }
  return (type: type, payload: parts[0].trim(), target: parts[1].trim());
}

List<Map<String, dynamic>> _extractMapList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

Map<String, Map<String, dynamic>> _extractNamedMap(Object? value) {
  if (value is! Map) return const {};
  final result = <String, Map<String, dynamic>>{};
  for (final entry in value.entries) {
    if (entry.key is String && entry.value is Map) {
      result[entry.key as String] = Map<String, dynamic>.from(
        entry.value as Map,
      );
    }
  }
  return result;
}

List<String> _extractStringList(Object? value) {
  if (value is! List) return const [];
  return [for (final item in value) '$item'];
}
