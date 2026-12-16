import 'dart:async';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/main_concord.dart';
import 'package:flutter_test/flutter_test.dart';

class _Profile implements ConcordProfile {
  @override
  final port = 23456;
  @override
  final nodes = ['A', 'B'];
  @override
  String selected = 'A';
  final exit = Completer<int>();
  @override
  Future<int> get exitCode => exit.future;

  @override
  Future<void> select(String name) async {
    selected = name;
  }

  @override
  Future<void> close() async {
    if (!exit.isCompleted) exit.complete(0);
  }
}

void main() {
  testWidgets('import, select, stop and recover from an invalid profile', (
    tester,
  ) async {
    final profile = _Profile();
    var valid = false;
    var cancelled = false;
    await tester.pumpWidget(
      ConcordApp(
        check: () async => 1,
        pick: () async => cancelled ? null : 'test.yaml',
        load: (path) async {
          expect(path, 'test.yaml');
          if (!valid) throw const FormatException();
          return profile;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(
      find.text('This file is not a config that can be imported'),
      findsOneWidget,
    );
    valid = true;
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(find.text('Mixed port · 127.0.0.1:23456'), findsOneWidget);
    expect(find.text('Global · A'), findsOneWidget);
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('Global · B'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    cancelled = true;
    await tester.tap(find.text('Import from file'));
    await tester.pumpAndSettle();
    expect(find.text('Loading…'), findsNothing);
    expect(find.text('Stop'), findsNothing);
    expect(profile.exit.isCompleted, isTrue);
    expect(find.text('Import from file'), findsOneWidget);
  });

  testWidgets('a failed loopback check can be repeated without overlapping', (
    tester,
  ) async {
    final first = Completer<int>();
    var calls = 0;
    await tester.pumpWidget(
      ConcordApp(
        pick: () async => null,
        load: (_) => throw UnimplementedError(),
        check: () {
          calls++;
          return calls == 1 ? first.future : Future.value(12345);
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Not checked'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Loading…'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(calls, 1);
    first.completeError(StateError('missing core'));
    await tester.pumpAndSettle();
    expect(find.text('Check failed'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('HTTP · 127.0.0.1:12345'), findsOneWidget);
    expect(find.text('Concord Start · Connected'), findsOneWidget);
    expect(find.text('Concord Stop · Blocked'), findsOneWidget);
  });
}
