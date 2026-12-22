import 'dart:io';

import 'package:fl_clash/common/fingerprint_marks.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/views/fingerprint/labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a node is taken at its name for the country it leaves from', () {
    for (final (name, code, says) in [
      ('🇯🇵 01', 'JP', true),
      ('japan-02', 'JP', true),
      ('日本 03', 'JP', true),
      ('🇯🇵 01', 'KR', false),
      ('Backbone', 'JP', false),
    ]) {
      expect(namesCountry(name, code), says, reason: '$name $code');
    }
  });

  test('a language the match button cannot reach says where to change it', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final wording = FingerprintWording(l, hideAddresses: false);
    String? tipOf(
      FingerprintCheck check, {
      CheckVerdict fit = CheckVerdict.good,
      Set<FingerprintMark> marks = const {},
    }) => wording.tipOf(
      FingerprintItem(check: check, fit: fit, value: 'en-US', marks: marks),
    );

    expect(
      tipOf(FingerprintCheck.browserLanguage, fit: CheckVerdict.notice),
      contains(l.fingerprintBrowserLanguageTip),
    );
    expect(tipOf(FingerprintCheck.browserLanguage), isNull);
    expect(
      tipOf(FingerprintCheck.language, marks: const {FingerprintMark.china}),
      l.fingerprintChineseLanguageTip,
    );
  });

  test('every persona has a portrait', () {
    for (final persona in FingerprintPersona.values) {
      expect(File(persona.portrait).existsSync(), isTrue, reason: persona.name);
    }
  });
}
