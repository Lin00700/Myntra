import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

import 'concord_home.dart';

class AppPath {
  static AppPath? _instance;
  final Directory? _concordRoot;
  late ResolveOnce<Directory> _dataDir;
  late ResolveOnce<Directory> _privateDir;
  late ResolveOnce<Directory?> _downloadDir;
  late ResolveOnce<Directory> _tempDir;
  late ResolveOnce<Directory> _cacheDir;

  @visibleForTesting
  static Future<Directory> Function() supportDirectory = _supportDirectory;

  @visibleForTesting
  static Future<Directory> Function() privateDirectory =
      getApplicationSupportDirectory;

  @visibleForTesting
  static Future<Directory> Function() temporaryDirectory =
      getTemporaryDirectory;

  @visibleForTesting
  static Future<Directory> Function() cacheDirectory =
      getApplicationCacheDirectory;

  @visibleForTesting
  static Future<Directory?> Function() downloadDirectory =
      getDownloadsDirectory;

  AppPath._internal([this._concordRoot]) {
    _bind();
  }

  static void configureConcord(Directory root) {
    if (_instance != null) {
      throw StateError('Configure Concord before opening application paths');
    }
    _instance = AppPath._internal(root);
  }

  @visibleForTesting
  AppPath.concord(Directory root) : this._internal(root);

  bool get isConcord => _concordRoot != null;
  Future<Directory> get cacheDir => _cacheDir.value;

  @visibleForTesting
  Future<void> rebind() async {
    _bind();
    await Future.wait([_dataDir.value, _downloadDir.value, _tempDir.value]);
  }

  void _bind() {
    final root = _concordRoot;
    if (root != null) {
      _dataDir = ResolveOnce(() async {
        await root.create(recursive: true);
        await protectConcordHome(root);
        return root;
      });
      _privateDir = _dataDir;
      _tempDir = ResolveOnce(
        () async =>
            Directory(join((await _dataDir.value).path, 'tmp')).create(),
      );
      _downloadDir = ResolveOnce(() async => null);
      _cacheDir = ResolveOnce(
        () async =>
            Directory(join((await _dataDir.value).path, 'cache')).create(),
      );
      return;
    }
    _dataDir = ResolveOnce(supportDirectory);
    _privateDir = ResolveOnce(privateDirectory);
    _downloadDir = ResolveOnce(downloadDirectory);
    _tempDir = ResolveOnce(temporaryDirectory);
    _cacheDir = ResolveOnce(cacheDirectory);
  }

  factory AppPath() {
    _instance ??= AppPath._internal();
    return _instance!;
  }

  String get executableExtension {
    return system.isWindows ? '.exe' : '';
  }

  String get executableDirPath {
    final currentExecutablePath = Platform.resolvedExecutable;
    return dirname(currentExecutablePath);
  }

  String get corePath {
    final name = isConcord ? 'concord' : 'MyntraCore';
    return join(executableDirPath, '$name$executableExtension');
  }

  /// The China-direct rule sets a Concord package ships beside its Core.
  String get concordGeodataPath => Platform.isMacOS
      ? join(dirname(executableDirPath), 'Resources', 'geodata')
      : join(executableDirPath, 'geodata');

  String get helperPath {
    final name = isConcord ? concordHelperService : appHelperService;
    return join(executableDirPath, '$name$executableExtension');
  }

  Future<String> get downloadDirPath async {
    final directory = await _downloadDir.value;
    return directory?.path ?? await homeDirPath;
  }

  Future<String> get homeDirPath async {
    final directory = await _dataDir.value;
    return directory.path;
  }

  /// iOS ends a suspended app that holds a lock in the App Group container,
  /// as an open SQLite database does, so there it stays in the app's own.
  Future<String> get databasePath async {
    final directory = system.isIOS
        ? (await _privateDir.value).path
        : await homeDirPath;
    return join(directory, 'database.sqlite');
  }

  Future<String> get tempFilePath async {
    final mTempDir = await _tempDir.value;
    return join(mTempDir.path, 'temp$uniqueId');
  }

  /// On Android the app's external downloads directory, the one the system
  /// download manager can write to.
  Future<String> get updateDirPath async {
    final directory = system.isAndroid
        ? await downloadDirPath
        : (await cacheDir).path;
    return join(directory, 'update');
  }

  Future<String> get lockFilePath async {
    return join(await homeDirPath, 'Myntra.lock');
  }

  Future<String> get configFilePath async {
    final mHomeDirPath = await homeDirPath;
    return join(mHomeDirPath, 'config.yaml');
  }

  Future<String> get sharedPreferencesPath async {
    final directory = await _dataDir.value;
    return join(directory.path, 'shared_preferences.json');
  }

  Future<String> get profilesPath async {
    final directory = await _dataDir.value;
    return join(directory.path, profilesDirectoryName);
  }

  Future<String> getProfilePath(String fileName) async {
    return join(await profilesPath, '$fileName.yaml');
  }

  Future<String> get scriptsDirPath async {
    final path = await homeDirPath;
    return join(path, 'scripts');
  }

  Future<String> getScriptPath(String fileName) async {
    return scriptPathIn(await scriptsDirPath, fileName);
  }

  static String scriptPathIn(String scriptsDir, String fileName) {
    return join(scriptsDir, '$fileName.js');
  }

  Future<String> get mitmModulesDirPath async {
    return join(await homeDirPath, mitmDirectoryName, mitmModulesDirectoryName);
  }

  Future<String> get mitmResourcesDirPath async {
    return join(
      await homeDirPath,
      mitmDirectoryName,
      mitmResourcesDirectoryName,
    );
  }

  Future<String> get providerCacheRootPath async {
    final directory = await homeDirPath;
    return join(directory, providersDirectoryName);
  }

  Future<String> get ruleProviderCacheDirPath async {
    return join(await providerCacheRootPath, rulesProviderDirectoryName);
  }

  Future<String> getProviderCachePath(String fileName) async {
    return join(await ruleProviderCacheDirPath, fileName);
  }

  Future<String> getProvidersRootPath() async {
    final directory = await profilesPath;
    return join(directory, providersDirectoryName);
  }

  Future<String> getProviderDirPath(int profileId, String type) async {
    final directory = await getProvidersRootPath();
    return join(directory, profileId.toString(), type);
  }

  Future<void> ensureProviderDirs(int profileId) async {
    for (final type in const [
      proxiesProviderDirectoryName,
      rulesProviderDirectoryName,
    ]) {
      final directory = Directory(await getProviderDirPath(profileId, type));
      if (await directory.exists()) {
        continue;
      }
      await directory.create(recursive: true);
    }
  }

  Future<String> get tempPath async {
    final directory = await _tempDir.value;
    return directory.path;
  }
}

AppPath get appPath => AppPath();

const _appGroupChannel = MethodChannel('$packageName/app_group');

/// The iOS tunnel reads the profiles, their providers and the Core's files
/// from the App Group container it shares with the app.
Future<Directory> _supportDirectory() async {
  if (!system.isIOS) {
    return getApplicationSupportDirectory();
  }
  final path = await _appGroupChannel.invokeMethod<String>('homeDirectory');
  if (path == null) {
    throw StateError('The App Group container is unavailable');
  }
  return Directory(path);
}

String getBackupFileName() {
  return '${appName}_backup_${DateTime.now().show}.zip';
}

String get logFileName {
  return '${appName}_${DateTime.now().show}.log';
}
