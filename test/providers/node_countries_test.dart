import 'dart:convert';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_countries.dart';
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

  void answer(String target, String? country) => state = RoutedProbeState({
    ...state.entries,
    target: ProbeEntry(
      phase: country == null ? ProbePhase.failed : ProbePhase.fresh,
      value: country == null
          ? null
          : IpInfo(ip: '203.0.113.8', countryCode: country),
    ),
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Probe probe;

  ProviderContainer build() {
    probe = _Probe();
    final container = ProviderContainer(
      overrides: [outboundIpProbeProvider.overrideWith(() => probe)],
    );
    addTearDown(container.dispose);
    container.listen(nodeCountriesProvider, (_, _) {});
    return container;
  }

  Future<Object?> saved() async =>
      json.decode(json.encode(await preferences.getNodeCountries()));

  test(
    'asks for one node at a time, each once, and keeps the answers',
    () async {
      await mockPreferences();
      final container = build();
      final countries = container.read(nodeCountriesProvider.notifier)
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
      expect(container.read(nodeCountriesProvider), {'A': 'US', 'C': 'JP'});
      expect(await saved(), {'A': 'US', 'C': 'JP'});

      countries.lookUp(const ['A', 'B', 'C']);
      await pumpEventQueue();
      expect(probe.watched, ['A', 'B', 'C']);
    },
  );

  test('starts from what an earlier launch learned', () async {
    await mockPreferences({
      nodeCountriesKey: json.encode({'A': 'US'}),
    });
    final container = build();
    container.read(nodeCountriesProvider.notifier).lookUp(const ['A', 'B']);
    await pumpEventQueue();
    expect(container.read(nodeCountriesProvider), {'A': 'US'});
    expect(probe.watched, ['B']);
  });

  test('drops the lookup under way once nothing is wanted, and asks again '
      'later', () async {
    await mockPreferences();
    final container = build();
    final countries = container.read(nodeCountriesProvider.notifier)
      ..lookUp(const ['A']);
    await pumpEventQueue();
    countries.lookUp(const []);
    expect(probe.unwatched, ['A']);
    countries.lookUp(const ['A']);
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
    expect(container.read(nodeCountriesProvider), {'A': 'US'});
  });
}
