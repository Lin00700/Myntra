import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'outbound_ip.dart';
import 'routed_probe.dart';

part 'generated/node_countries.g.dart';

final _countryCode = RegExp(r'^[A-Z]{2}$');

/// The country each node was last seen leaving from, kept across launches.
@Riverpod(keepAlive: true)
class NodeCountries extends _$NodeCountries with AutoDisposeNotifierMixin {
  late OutboundIpProbe _probe;
  final _asked = <String>{};
  var _wanted = const <String>[];
  String? _asking;
  var _restored = false;

  @override
  Map<String, String> build() {
    _probe = ref.read(outboundIpProbeProvider.notifier);
    ref.listen(outboundIpProbeProvider, (_, probes) => _onProbes(probes));
    unawaited(_restore());
    return const {};
  }

  Future<void> _restore() async {
    final saved = await preferences.getNodeCountries();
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
    final seen = {
      for (final MapEntry(key: node, value: entry) in probes.entries.entries)
        if (node != routedOutbound && node != directOutbound)
          if (entry.value?.countryCode.toUpperCase() case final code?
              when _countryCode.hasMatch(code) && state[node] != code)
            node: code,
    };
    if (seen.isNotEmpty) {
      value = {...state, ...seen};
      if (_restored) unawaited(preferences.saveNodeCountries(state));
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
