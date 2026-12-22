import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_exits.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/preferences.dart';

class _Probe extends OutboundIpProbe {
  final watched = <String>[];
  final unwatched = <String>[];

  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState();

  @override
  void watch(String target) => watched.add(target);

  @override
  void unwatch(String target) => unwatched.add(target);

  void answer(
    String target,
    String? country, {
    String ip = '203.0.113.8',
    double? latitude,
    double? longitude,
  }) => state = RoutedProbeState({
    ...state.entries,
    target: ProbeEntry(
      phase: country == null ? ProbePhase.failed : ProbePhase.fresh,
      value: country == null
          ? null
          : IpInfo(
              ip: ip,
              countryCode: country,
              latitude: latitude,
              longitude: longitude,
            ),
    ),
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Probe probe;

  ProviderContainer build() {
    probe = _Probe();
    final container = ProviderContainer(
      overrides: [
        outboundIpProbeProvider.overrideWith(() => probe),
        nodeServersProvider.overrideWithValue(const {
          'Relay': '192.0.2.1',
          'Straight': '203.0.113.9',
        }),
      ],
    );
    addTearDown(container.dispose);
    container.listen(nodeExitsProvider, (_, _) {});
    return container;
  }

  Future<Map<String, NodeExit>> saved() => preferences.getNodeExits();

  test(
    'asks for one node at a time, each once, and keeps the answers',
    () async {
      await mockPreferences();
      final container = build();
      final exits = container.read(nodeExitsProvider.notifier)
        ..lookUp(const ['A', 'B', 'C']);
      await pumpEventQueue();
      expect(probe.watched, ['A']);

      probe.answer('A', 'US');
      await pumpEventQueue();
      expect(probe.unwatched, ['A']);
      expect(probe.watched, ['A', 'B']);

      probe.answer('B', null);
      await pumpEventQueue();
      probe.answer('C', 'JP');
      await pumpEventQueue();
      expect(probe.watched, ['A', 'B', 'C']);
      expect(container.read(nodeExitsProvider), {
        'A': const NodeExit(country: 'US'),
        'C': const NodeExit(country: 'JP'),
      });
      expect((await saved()).keys, ['A', 'C']);

      exits.lookUp(const ['A', 'B', 'C']);
      await pumpEventQueue();
      expect(probe.watched, ['A', 'B', 'C']);
    },
  );

  test('starts from what an earlier launch learned', () async {
    await mockPreferences({
      nodeExitsKey: json.encode({'A': const NodeExit(country: 'US')}),
    });
    final container = build();
    container.read(nodeExitsProvider.notifier).lookUp(const ['A', 'B']);
    await pumpEventQueue();
    expect(container.read(nodeExitsProvider), {
      'A': const NodeExit(country: 'US'),
    });
    expect(probe.watched, ['B']);
  });

  test('drops the lookup under way once nothing is wanted, and asks again '
      'later', () async {
    await mockPreferences();
    final container = build();
    final exits = container.read(nodeExitsProvider.notifier)
      ..lookUp(const ['A']);
    await pumpEventQueue();
    exits.lookUp(const []);
    expect(probe.unwatched, ['A']);
    exits.lookUp(const ['A']);
    expect(probe.watched, ['A', 'A']);
  });

  test('learns from a node named as the exit of the current route, not from '
      'the route itself', () async {
    await mockPreferences();
    final container = build();
    await pumpEventQueue();
    probe
      ..answer(routedOutbound, 'SG')
      ..answer(directOutbound, 'CN')
      ..answer('A', 'US')
      ..answer('B', 'T1');
    await pumpEventQueue();
    expect(container.read(nodeExitsProvider), {
      'A': const NodeExit(country: 'US'),
    });
  });

  test('tells a server that hands the traffic on from one that lets it out, '
      'and keeps the place a source named', () async {
    await mockPreferences();
    final container = build();
    await pumpEventQueue();
    probe
      ..answer('Relay', 'US', latitude: 37.8, longitude: -122.4)
      ..answer('Straight', 'US');
    await pumpEventQueue();
    const relay = NodeExit(
      country: 'US',
      latitude: 37.8,
      longitude: -122.4,
      relayed: true,
    );
    expect(container.read(nodeExitsProvider), {
      'Relay': relay,
      'Straight': const NodeExit(country: 'US'),
    });

    // Another source answers next time, with a country alone.
    probe.answer('Relay', 'US');
    await pumpEventQueue();
    expect(container.read(nodeExitsProvider)['Relay'], relay);
    probe.answer('Relay', 'JP');
    await pumpEventQueue();
    expect(
      container.read(nodeExitsProvider)['Relay'],
      const NodeExit(country: 'JP', relayed: true),
    );
  });

  test('takes a neighbouring address for the same server, and a name or '
      'another family for no answer', () {
    expect(leavesElsewhere('192.0.2.1', '198.51.100.7'), isTrue);
    expect(leavesElsewhere('192.0.2.1', '192.0.2.200'), isFalse);
    expect(leavesElsewhere('2001:db8:1::1', '2001:db8:2::1'), isTrue);
    expect(leavesElsewhere('2001:db8:1::1', '2001:db8:1::9'), isFalse);
    expect(leavesElsewhere('192.0.2.1', '2001:db8:1::9'), isFalse);
    expect(leavesElsewhere('la.example.com', '192.0.2.1'), isFalse);
    expect(leavesElsewhere('', '192.0.2.1'), isFalse);
  });
}
