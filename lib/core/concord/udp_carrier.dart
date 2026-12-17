import 'outbound_compat.dart';
import 'udp_pair.dart';

typedef ConcordCall =
    Future<Map<String, dynamic>> Function(
      String method,
      Map<String, Object> params,
    );

/// Points the carrier group at the node that takes UDP for the server picked
/// in [group], or at REJECT where none does, and returns that node.
Future<String?> syncConcordUdpCarrier(
  ConcordCall call, {
  required String group,
}) async {
  final snapshot = await call('proxy.groups', const {});
  final groups = _byName(snapshot['groups']);
  final current = groups[concordUdpCarrierGroup];
  if (current == null) return null;
  final states = _byName((await call('proxy.states', const {}))['proxies']);
  final nodes = <String, String>{
    for (final MapEntry(key: name, value: node) in _byName(
      snapshot['nodes'],
    ).entries)
      if ('${node['type'] ?? ''}'.toLowerCase() case final type
          when !isConcordServerlessType(type) &&
              !concordReservedProxyNames.contains(name))
        name: type,
  };
  final picked = _terminalNode(group, groups);
  final carrier = picked == null || !nodes.containsKey(picked)
      ? null
      : _carriesUdp(states[picked])
      ? picked
      : await _pairedCarrier(call, picked, nodes, states);
  final target = carrier ?? 'REJECT';
  if (current['now'] != target) {
    await call('proxy.select', {
      'group': concordUdpCarrierGroup,
      'proxy': target,
    });
  }
  return carrier;
}

Future<String?> _pairedCarrier(
  ConcordCall call,
  String picked,
  Map<String, String> nodes,
  Map<String, Map<String, dynamic>> states,
) async {
  Future<ConcordOutboundCandidate> candidate(String name) async =>
      ConcordOutboundCandidate(
        name: name,
        type: nodes[name]!,
        server: await _serverOf(call, name),
        supportUdp: _carriesUdp(states[name]),
      );
  return pairUdpCarrier(await candidate(picked), [
    for (final name in nodes.keys)
      if (_carriesUdp(states[name])) await candidate(name),
  ]);
}

/// Empty for a node that left between the snapshot and this call.
Future<String> _serverOf(ConcordCall call, String name) async {
  try {
    final result = await call('proxy.definition', {'name': name});
    return switch (result['proxy']) {
      {'server': final String server} => server,
      _ => '',
    };
  } catch (_) {
    return '';
  }
}

bool _carriesUdp(Map<String, dynamic>? state) => state?['udp'] == true;

Map<String, Map<String, dynamic>> _byName(Object? items) => {
  if (items is List)
    for (final item in items)
      if (item is Map && item['name'] is String)
        item['name'] as String: Map<String, dynamic>.from(item),
};

String? _terminalNode(String start, Map<String, Map<String, dynamic>> groups) {
  final seen = <String>{};
  var current = start;
  while (groups.containsKey(current)) {
    final now = groups[current]!['now'];
    if (!seen.add(current) || now is! String || now.isEmpty) return null;
    current = now;
  }
  return current;
}
