import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'state.dart';

part 'generated/server_places.g.dart';

final _flag = RegExp(r'\p{RI}\p{RI}', unicode: true);

final _protocolWord = RegExp(
  r'(?<![a-z0-9])(?:naive(?:proxy)?|vless|reality|hysteria2?|hy2?|vmess|trojan'
  r'|tuic|anytls)(?![a-z0-9])',
  caseSensitive: false,
);

final _emptyBrackets = RegExp(r'\(\s*\)|\[\s*\]|（\s*）|【\s*】');
final _spaces = RegExp(r'\s+');
final _doubledMarks = RegExp(r'([-_|·/+])(?:\s*[-_|·/+])+');
final _edges = RegExp(r'^[-\s_|·/+]+|[-\s_|·/+]+$');

ServerProtocol? serverProtocolOf(Proxy proxy) {
  if (proxy.reality) return ServerProtocol.reality;
  return switch (proxy.type.toLowerCase()) {
    'naive' => ServerProtocol.naive,
    'hysteria' || 'hysteria2' => ServerProtocol.hysteria,
    _ => null,
  };
}

/// One server line a user picks, reached over any of its [nodes], which differ
/// only in protocol.
@immutable
class ServerPlace {
  ServerPlace({required this.label, required List<Proxy> nodes})
    : nodes = [
        for (final protocol in [...ServerProtocol.values, null])
          for (final node in nodes)
            if (serverProtocolOf(node) == protocol) node,
      ];

  final String label;
  final List<Proxy> nodes;

  String get host => nodes.first.server;

  String get warning => nodes
      .map((node) => node.warning)
      .firstWhere((warning) => warning.isNotEmpty, orElse: () => '');

  Proxy? nodeNamed(String? name) {
    for (final node in nodes) {
      if (node.name == name) return node;
    }
    return null;
  }

  /// The node to move to from [current], keeping its protocol where this
  /// place has it.
  Proxy nodeLike(Proxy? current) {
    final protocol = current == null ? null : serverProtocolOf(current);
    return nodes.firstWhere(
      (node) => protocol != null && serverProtocolOf(node) == protocol,
      orElse: () => nodes.first,
    );
  }

  String protocolLabel(Proxy node) {
    final label = _protocolLabel(node);
    return nodes.any((other) => other != node && _protocolLabel(other) == label)
        ? node.name
        : label;
  }

  static String _protocolLabel(Proxy node) => switch (serverProtocolOf(node)) {
    ServerProtocol.naive => 'Naive',
    ServerProtocol.reality => 'REALITY',
    ServerProtocol.hysteria => 'Hysteria',
    null => node.type,
  };

  @override
  bool operator ==(Object other) =>
      other is ServerPlace &&
      other.label == label &&
      listEquals(other.nodes, nodes);

  @override
  int get hashCode => Object.hash(label, Object.hashAll(nodes));
}

/// Gathers the nodes of one host whose names tell only their protocol apart:
/// by a word, as `Tokyo hy2`, or by its first letter, as `HTOKYO` beside
/// `RTOKYO`.
List<ServerPlace> gatherPlaces(List<Proxy> servers) {
  final bare = [for (final node in servers) _withoutProtocol(node.name)];
  final protocolsOf = <(String, String), Set<ServerProtocol>>{};
  for (final (index, node) in servers.indexed) {
    if (_withoutInitial(node, bare[index]) case final label?) {
      (protocolsOf[(node.server, label)] ??= {}).add(serverProtocolOf(node)!);
    }
  }
  final gathered = <(String, String), List<Proxy>>{};
  for (final (index, node) in servers.indexed) {
    final short = _withoutInitial(node, bare[index]);
    final initialed =
        short != null && protocolsOf[(node.server, short)]!.length > 1;
    final label = initialed ? short : bare[index];
    (gathered[(node.server, label)] ??= []).add(node);
  }
  return [
    for (final MapEntry(key: (_, label), value: nodes) in gathered.entries)
      ServerPlace(label: label, nodes: nodes),
  ];
}

String _withoutProtocol(String name) {
  final label = name
      .replaceAll(_flag, '')
      .replaceAll(_protocolWord, '')
      .replaceAll(_emptyBrackets, '')
      .replaceAllMapped(_doubledMarks, (marks) => marks[1]!)
      .replaceAll(_spaces, ' ')
      .replaceAll(_edges, '');
  return label.isEmpty ? name : label;
}

String? _withoutInitial(Proxy node, String name) {
  final protocol = serverProtocolOf(node);
  if (protocol == null || name.length < 2) return null;
  return name[0].toLowerCase() == protocol.name[0] ? name.substring(1) : null;
}

@riverpod
List<ServerPlace> serverPlaces(Ref ref) {
  final group = ref
      .watch(visibleGroupsStateProvider)
      .value
      .getGroup(ref.watch(serverGroupProvider));
  return gatherPlaces([
    for (final proxy in group?.all ?? const <Proxy>[])
      if (!builtinOutbounds.contains(proxy.name)) proxy,
  ]);
}

/// The place in use and its node, or null where the list shows neither.
@riverpod
({ServerPlace place, Proxy node})? selectedPlace(Ref ref) {
  final name = ref.watch(
    selectedProxyNameProvider(ref.watch(serverGroupProvider)),
  );
  for (final place in ref.watch(serverPlacesProvider)) {
    if (place.nodeNamed(name) case final node?) {
      return (place: place, node: node);
    }
  }
  return null;
}
