import 'package:fl_clash/common/world_map.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_exits.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/views/node_region.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One server the traffic passes on its way out.
@immutable
class RouteStop {
  const RouteStop({this.label = '', this.country, this.spot});

  final String label;

  /// Null where nothing tells yet where the server is.
  final String? country;
  final GeoSpot? spot;

  @override
  bool operator ==(Object other) =>
      other is RouteStop &&
      other.label == label &&
      other.country == country &&
      other.spot == spot;

  @override
  int get hashCode => Object.hash(label, country, spot);

  @override
  String toString() => 'RouteStop($label, $country, $spot)';
}

extension NodeExitSpot on NodeExit {
  GeoSpot? get spot => switch ((latitude, longitude)) {
    (final north?, final east?) => (latitude: north, longitude: east),
    _ => countrySpot(country),
  };
}

/// The country to fly over a place: the one its name gives away, else where
/// one of its nodes was seen leaving.
String? placeCountry(ServerPlace place, Map<String, NodeExit> exits) {
  for (final node in place.nodes) {
    if (countryInName(node.name) case final country?) return country;
  }
  for (final node in place.nodes) {
    if (exits[node.name] case final exit?) return exit.country;
  }
  return null;
}

final _words = RegExp(r'[^\s|·/_-]+');

/// What the places of one host share at the start of their names, which names
/// the host, and what is left of [place]'s own name, which names its exit:
/// `DMIT` and `ATT66` for `DMIT ATT66` beside `DMIT Direct`.
({String host, String exit}) splitPlaceLabel(
  ServerPlace place,
  Iterable<ServerPlace> places,
) {
  final whole = (host: place.label, exit: '');
  if (place.host.isEmpty) return whole;
  final own = _words.allMatches(place.label).toList();
  var shared = own.length - 1;
  var siblings = 0;
  for (final other in places) {
    if (other == place || other.host != place.host) continue;
    siblings++;
    final words = _words.allMatches(other.label).toList();
    var same = 0;
    while (same < shared &&
        same < words.length &&
        words[same][0] == own[same][0]) {
      same++;
    }
    shared = same;
  }
  if (siblings == 0 || shared < 1) return whole;
  return (
    host: place.label.substring(0, own[shared - 1].end),
    exit: place.label.substring(own[shared].start),
  );
}

/// The servers a connection over [node] passes, nearest first: those it is
/// dialled through, its own, and one more where it is known to leave from
/// another address than its server's.
List<RouteStop> routeStops(
  Proxy node, {
  required List<ServerPlace> places,
  required Map<String, NodeExit> exits,
  required Proxy? Function(String name) resolve,
}) {
  final chain = [node];
  for (
    var next = resolve(node.dialer);
    next != null && !chain.any((hop) => hop.name == next!.name);
    next = resolve(next.dialer)
  ) {
    chain.insert(0, next);
  }
  return [
    for (final hop in chain)
      ..._stopsOf(hop, places, exits, leaves: identical(hop, node)),
  ];
}

/// The server of [node], and where it hands the traffic on if it [leaves]
/// there.
List<RouteStop> _stopsOf(
  Proxy node,
  List<ServerPlace> places,
  Map<String, NodeExit> exits, {
  required bool leaves,
}) {
  ServerPlace? place;
  NodeExit? host;
  for (final other in places) {
    if (other.nodeNamed(node.name) != null) place = other;
    if (node.server.isEmpty || other.host != node.server) continue;
    for (final sibling in other.nodes) {
      final exit = exits[sibling.name];
      if (exit != null && !exit.relayed) host ??= exit;
    }
  }
  // One protocol of a place is asked about, and the others leave the same way.
  final exit =
      exits[node.name] ??
      place?.nodes.map((node) => exits[node.name]).nonNulls.firstOrNull;
  final relayed = exit?.relayed ?? false;
  final names = relayed && place != null
      ? splitPlaceLabel(place, places)
      : (host: place?.label ?? node.name, exit: '');
  // A relay is named for where it leaves, unless its host has a name apart.
  final country =
      host?.country ??
      (!relayed
          ? exit?.country ?? countryInName(node.name)
          : names.exit.isEmpty
          ? null
          : countryInName(names.host));
  return [
    RouteStop(
      label: names.host,
      country: country,
      spot: host?.spot ?? (relayed ? null : exit?.spot) ?? countrySpot(country),
    ),
    if (relayed && leaves)
      RouteStop(label: names.exit, country: exit!.country, spot: exit.spot),
  ];
}

List<RouteStop> watchRoute(WidgetRef ref) {
  final node = ref.watch(
    selectedPlaceProvider.select((selected) => selected?.node),
  );
  if (node == null) return const [];
  final groups = ref.watch(groupsProvider);
  Proxy? resolve(String name) {
    final seen = <String>{};
    var target = name;
    while (target.isNotEmpty && seen.add(target)) {
      final group = groups.getGroup(target);
      if (group == null) break;
      target = group.realNow;
    }
    for (final group in groups) {
      for (final proxy in group.all) {
        if (proxy.name == target) return proxy;
      }
    }
    return null;
  }

  return routeStops(
    node,
    places: ref.watch(serverPlacesProvider),
    exits: ref.watch(nodeExitsProvider),
    resolve: resolve,
  );
}
