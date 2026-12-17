import 'dart:io';

import 'package:drift/drift.dart';
import 'package:fl_clash/common/app_data.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/database/database.dart' as db;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory home;

  setUpAll(() async {
    home = Directory.systemTemp.createTempSync('flclash-app-data-');
    await useAppPaths(home);
  });

  tearDownAll(() {
    if (home.existsSync()) home.deleteSync(recursive: true);
  });

  test(
    'Concord data stays within its root and clearing retains its lock',
    () async {
      final root = Directory(join(home.path, 'concord'));
      final paths = AppPath.concord(root);
      if (!Platform.isWindows) {
        await root.create();
        expect(
          (await Process.run('/bin/chmod', ['755', root.path])).exitCode,
          0,
        );
        await paths.tempFilePath;
        expect((await root.stat()).mode & 0x1ff, 0x1c0);
      }
      final ordinary = await File(
        await appPath.sharedPreferencesPath,
      ).writeAsString('ordinary');
      final lock = await File(await paths.lockFilePath).create();
      for (final file in [
        await paths.sharedPreferencesPath,
        await paths.databasePath,
        '${await paths.databasePath}-wal',
        await paths.configFilePath,
        await paths.getProfilePath('1'),
        await paths.tempFilePath,
        join((await paths.cacheDir).path, 'icon'),
      ]) {
        expect(isWithin(root.path, file), isTrue);
        await File(file).create(recursive: true);
      }
      await clearConcordData(paths);
      expect(await root.list().map((file) => file.path).toList(), [lock.path]);
      expect(await ordinary.readAsString(), 'ordinary');
      await ordinary.delete();
    },
  );

  test('clears what a startup failure left behind without the Core', () async {
    await mockPreferences();
    await preferences.setVersion(7);
    final databaseFile = File(await appPath.databasePath)
      ..writeAsStringSync('not a database');
    final profilesDir = Directory(join(await appPath.profilesPath, '1'))
      ..createSync(recursive: true);
    final broken = db.Database(
      LazyDatabase(() async => throw const FileSystemException('corrupt')),
    );
    final previous = db.database;
    db.database = broken;
    addTearDown(() => db.database = previous);
    await expectLater(broken.profilesDao.query().get(), throwsA(anything));

    await clearAppData();

    expect(await preferences.getVersion(), 0);
    expect(
      databaseFile.existsSync(),
      isFalse,
      reason:
          'a database that failed to open rethrows from close, and it is '
          'the file most likely to be why startup failed',
    );
    expect(profilesDir.parent.existsSync(), isFalse);
  });
}
