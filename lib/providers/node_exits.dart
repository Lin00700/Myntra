import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'outbound_ip.dart';
import 'routed_probe.dart';

part 'generated/node_exits.g.dart';

final _countryCode = RegExp(r'^[A-Z]{2}$');

/// Whether traffic that went to [server] left from somewhere else. A server
/// may answer on one address and leave by a neighbour, which is no relay, and
/// a name or another address family tells nothing.
bool leavesElsewhere(String server, String exit) {
  final entry = InternetAddress.tryParse(server);
  final seen = InternetAddress.tryParse(exit);
  if (entry == null || seen == null || entry.type != seen.type) return false;
  final network = entry.type == InternetAddressType.IPv4 ? 3 : 8;
  return !listEquals(
    entry.rawAddress.sublist(0, network),
    seen.rawAddress.sublist(0, network),
  );
}

/// Where each node was last seen leaving from, kept across launches.
@Riverpod(keepAlive: true)
class NodeExits extends _$NodeExits with AutoDisposeNotifierMixin {
  late OutboundIpProbe _probe;
  final _asked = <String>{};
  var _wanted = const <String>[];
  String? _asking;
  var _restored = false;

  @override
  Map<String, NodeExit> build() {
    _probe = ref.read(outboundIpProbeProvider.notifier);
    ref.listen(outboundIpProbeProvider, (_, probes) => _onProbes(probes));
    unawaited(_restore());
    return const {};
  }

  Future<void> _restore() async {
    final saved = await preferences.getNodeExits();
    if (!ref.mounted) return;
    _restored = true;
    value = {...saved, ...state};
    _askNext();
  }

  /// Asks for the [nodes] not known yet, one after another and each once per
  /// launch, since a lookup goes out through the node it asks about. An empty
  /// list drops the lookup under way.
  void lookUp(List<String> nodes) {
    _wanted = nodes;
    final asking = _asking;
    if (asking != null && !nodes.contains(asking)) {
      _asking = null;
      _asked.remove(asking);
      _probe.unwatch(asking);
    }
    _askNext();
  }

  void _askNext() {
    if (!_restored || _asking != null) return;
    for (final node in _wanted) {
      if (state.containsKey(node) || !_asked.add(node)) continue;
      _asking = node;
      _probe.watch(node);
      return;
    }
  }

  void _onProbes(RoutedProbeState<String, IpInfo> probes) {
    final servers = ref.read(nodeServersProvider);
    final seen = <String, NodeExit>{};
    for (final MapEntry(key: node, value: entry) in probes.entries.entries) {
      final info = entry.value;
      if (node == routedOutbound || node == directOutbound || info == null) {
        continue;
      }
      final country = info.countryCode.toUpperCase();
      if (!_countryCode.hasMatch(country)) continue;
      final known = state[node];
      final exit = NodeExit(
        country: country,
        latitude: info.latitude,
        longitude: info.longitude,
        relayed: leavesElsewhere(servers[node] ?? '', info.ip),
      );
      // Not every source says where in the country an address is.
      final placed =
          exit.latitude == null &&
              known?.country == country &&
              known?.relayed == exit.relayed
          ? known!
          : exit;
      if (placed != known) seen[node] = placed;
    }
    if (seen.isNotEmpty) {
      value = {...state, ...seen};
      if (_restored) unawaited(preferences.saveNodeExits(state));
    }
    final asking = _asking;
    if (asking == null) return;
    final phase = probes.entryOf(asking).phase;
    if (phase != ProbePhase.fresh && phase != ProbePhase.failed) return;
    _asking = null;
    // The probe is still handing out the state this was read from.
    scheduleMicrotask(() {
      if (!ref.mounted) return;
      _probe.unwatch(asking);
      _askNext();
    });
  }
}
