import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/profiles/panel/activity_monitor.dart';
import 'package:flutter_test/flutter_test.dart';

PanelStatus _totals(int up, int down) => PanelStatus(
  lineCount: 0,
  clientCount: 0,
  activeClientCount: 0,
  totalUp: up,
  totalDown: down,
);

void main() {
  final start = DateTime.utc(2026, 12, 12, 9);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));

  test('a rate is the last change in the totals over the time since the one '
      'before, held between the panel\'s ticks', () {
    final rate = PanelTrafficRate()..add(_totals(0, 0), at(0));
    expect((rate.up, rate.down), (0, 0));

    rate.add(_totals(3000, 6000), at(2));
    expect((rate.up, rate.down), (100, 200));

    rate.add(_totals(3000, 6000), at(4));
    rate.add(_totals(3000, 6000), at(30));
    expect((rate.up, rate.down), (100, 200));

    rate.add(_totals(9000, 6000), at(32));
    expect((rate.up, rate.down), (200, 0));
  });

  test('totals that stay put past a tick and a half read as no traffic, and '
      'a reset counter reads as none rather than below zero', () {
    final rate = PanelTrafficRate()
      ..add(_totals(0, 0), at(0))
      ..add(_totals(3000, 3000), at(2));
    expect(rate.up, 100);

    rate.add(_totals(3000, 3000), at(60));
    expect(rate.up, 100);
    rate.add(_totals(3000, 3000), at(80));
    expect((rate.up, rate.down), (0, 0));

    rate.add(_totals(10, 20), at(110));
    expect((rate.up, rate.down), (0, 0));
  });
}
