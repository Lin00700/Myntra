import 'dart:io';

import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('main builds the core before it sets the data folder', () async {
    final core = CoreController.concord('concord');
    addTearDown(core.close);
    final root = Directory.systemTemp.createTempSync('concord-startup');
    addTearDown(() => root.deleteSync(recursive: true));

    AppPath.configureConcord(root);

    expect(appPath.isConcord, isTrue);
  });
}
