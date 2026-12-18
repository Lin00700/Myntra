import 'dart:async';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_diagnostics.dart';

abstract final class ConcordDevelopmentData {
  static const profilePath = 'concord-fixture.yaml';

  static Future<ConcordProfile> load(String path) async {
    if (path != profilePath) throw const FormatException();
    return _FixtureProfile();
  }
}

final class _FixtureProfile implements ConcordProfile {
  final _exit = Completer<int>();

  @override
  final port = 0;
  @override
  final nodes = const ['Fixture Alpha', 'Fixture Beta'];
  @override
  String selected = 'Fixture Alpha';
  @override
  Future<int> get exitCode => _exit.future;
  @override
  ConcordTelemetryBridge? get telemetry => null;

  @override
  Future<void> select(String name) async {
    if (_exit.isCompleted || !nodes.contains(name)) {
      throw StateError('Invalid fixture selection');
    }
    selected = name;
  }

  @override
  Future<void> close() async {
    if (!_exit.isCompleted) _exit.complete(0);
  }
}
