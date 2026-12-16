import 'dart:async';

import 'package:fl_clash/main_concord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a failed loopback check can be repeated without overlapping', (
    tester,
  ) async {
    final first = Completer<int>();
    var calls = 0;
    await tester.pumpWidget(
      ConcordApp(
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
