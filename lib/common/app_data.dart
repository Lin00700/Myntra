import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/database/database.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:path/path.dart' show equals;

Future<void> clearAppData() async {
  await preferences.clearPreferences();
  try {
    await database.close();
  } catch (error) {
    // Drift rethrows a failed open from close; that file still has to go.
    commonPrint.log(
      'close database failed: $error',
      logLevel: LogLevel.warning,
    );
  }
  if (appPath.isConcord) {
    await clearConcordData(appPath);
    return;
  }
  final databasePath = await appPath.databasePath;
  await File(databasePath).safeDelete(recursive: true);
  await File('$databasePath-wal').safeDelete(recursive: true);
  await File('$databasePath-shm').safeDelete(recursive: true);
  await Directory(await appPath.profilesPath).safeDelete(recursive: true);
}

Future<void> clearConcordData(AppPath paths) async {
  if (!paths.isConcord) {
    throw ArgumentError('Expected Concord application paths');
  }
  final lock = await paths.lockFilePath;
  final root = Directory(await paths.homeDirPath);
  await for (final entry in root.list(followLinks: false)) {
    if (!equals(entry.path, lock)) await entry.safeDelete(recursive: true);
  }
}
