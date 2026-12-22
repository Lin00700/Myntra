import 'package:fl_clash/views/node_region.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the country a node name gives away', () {
    for (final (name, country) in const [
      ('🇸🇬 东京', 'SG'),
      ('东京 01', 'JP'),
      ('洛杉矶 REALITY', 'US'),
      ('中国香港 03', 'HK'),
      ('台湾家宽', 'TW'),
      ('尼日利亚', 'NG'),
      ('Los Angeles 4', 'US'),
      ('los angeles', 'US'),
      ('Germany-2', 'DE'),
      ('US-West', 'US'),
      ('HK01', 'HK'),
      ('UK 5', 'GB'),
    ]) {
      expect(countryInName(name), country, reason: name);
    }
  });

  test('claims no country for a name that tells none', () {
    for (final name in const [
      'DMIT ATT66',
      'RACKNERD 直连',
      'BWH GALAXY',
      'ACEBPG WAVE67',
      'BUS',
      'us',
      'Parisian Lab',
      '国内直连',
      '中国',
      '',
    ]) {
      expect(countryInName(name), isNull, reason: name);
    }
  });
}
