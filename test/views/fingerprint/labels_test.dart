import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/views/fingerprint/labels.dart';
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

  test('every persona has a portrait', () {
    for (final persona in FingerprintPersona.values) {
      expect(File(persona.portrait).existsSync(), isTrue, reason: persona.name);
    }
  });
}
