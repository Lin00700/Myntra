import 'dart:io';

import 'package:fl_clash/core/desktop/concord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory home;
  late File profile;

  setUp(() async {
    home = await Directory.systemTemp.createTemp('profile-');
    profile = await File(
      '${home.path}/test.yaml',
    ).writeAsString('mode: rule\n');
  });

  tearDown(() => home.delete(recursive: true));

  test('launch failure is not a successful validation', () async {
    final validator = ConcordDesktop('${home.path}/missing');
    await expectLater(
      validator.validate(profile.path),
      throwsA(isA<ProcessException>()),
    );
  });
}
