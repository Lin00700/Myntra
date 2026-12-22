import 'dart:io';

import 'package:fl_clash/common/icu.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final icu = Icu.instance;

  test('knows every country by its zones and language', () {
    expect(icu!.timeZonesOf('kr'), ['Asia/Seoul']);
    expect(
      icu.timeZonesOf('US'),
      containsAll(['America/New_York', 'America/Los_Angeles']),
    );
    expect(icu.timeZonesOf('ZZ'), isEmpty);
    expect(icu.languageOf('US'), 'en-US');
    expect(icu.languageOf('TW'), 'zh-Hant-TW');
    expect(icu.languageOf('jp'), 'ja-JP');
    expect(icu.displayNameOf('ja-JP', inLanguage: 'en'), contains('Japan'));
  }, skip: icu == null);

  test('a clock follows its zone through the year', () {
    Duration? losAngeles(int month) =>
        icu!.offsetOf('America/Los_Angeles', DateTime.utc(2026, month));

    expect(losAngeles(1), const Duration(hours: -8));
    expect(losAngeles(7), const Duration(hours: -7));
    expect(
      icu!.offsetOf('Asia/Kolkata', DateTime.utc(2026)),
      const Duration(hours: 5, minutes: 30),
    );
  }, skip: icu == null);

  test('a zone has a Windows name and back', () {
    expect(icu!.windowsTimeZoneOf('Asia/Seoul'), 'Korea Standard Time');
    expect(icu.windowsTimeZoneOf('Mars/Base'), isNull);
    expect(icu.timeZoneOfWindows('Pacific Standard Time'), contains('/'));
  }, skip: icu == null);

  test('a zone goes by its city', () {
    expect(icu!.cityOf('America/Los_Angeles', inLanguage: 'zh'), '洛杉矶');
    expect(icu.cityOf('Asia/Seoul', inLanguage: 'en'), 'Seoul');
    expect(icu.cityOf('Etc/UTC', inLanguage: 'en'), isNull);
    expect(icu.cityOf('Mars/Base', inLanguage: 'en'), isNull);
  }, skip: icu == null);

  test('macOS always has it', () {
    expect(icu, isNotNull);
  }, skip: !Platform.isMacOS);
}
