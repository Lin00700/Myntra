import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/desktop/concord_links.dart';
import 'package:fl_clash/core/desktop/concord_service.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:yaml/yaml.dart' show YamlException;

/// Every [CoreHandlerInterface] method passes through unless redeclared here.
extension type CoreController._(CoreHandlerInterface _interface)
    implements CoreHandlerInterface {
  static CoreController? _instance;

  factory CoreController() {
    return _instance ??= CoreController._(
      system.isMobile ? coreLib! : coreService!,
    );
  }

  factory CoreController.concord(String executable) {
    return CoreController._(
      ConcordService(
        executable,
        helper: system.hasConcordHelper ? helperClient : null,
      ),
    );
  }

  bool get isConcord => _interface is ConcordService;

  /// Whether a run takes the whole machine through the TUN behind the kill
  /// switch. Concord needs its Helper for both and is a local proxy without.
  bool get guardsTraffic => switch (_interface) {
    ConcordService(:final guardsTraffic) => guardsTraffic,
    _ => true,
  };

  /// A failed Concord run that the block still stands for has not stopped.
  bool get concordStopped => switch (_interface) {
    ConcordService(:final readyMixedPort, :final holdsRun) =>
      readyMixedPort == null && !holdsRun,
    _ => false,
  };

  /// Stops a Concord run that lost its profile, behind its block if it has one.
  Future<void> failConcordRun() async {
    if (_interface case final ConcordService concord) await concord.failRun();
  }

  Future<void> setSshPorts(List<int> ports) async {
    if (_interface case final ConcordService concord) {
      await concord.setSshPorts(ports);
    }
  }

  CoreCapabilities? get concordCapabilities => switch (_interface) {
    ConcordService(:final capabilities) => capabilities?.core,
    _ => null,
  };

  int? get concordMixedPort => switch (_interface) {
    ConcordService(:final readyMixedPort) => readyMixedPort,
    _ => null,
  };

  @visibleForTesting
  factory CoreController.test(CoreHandlerInterface interface) {
    return _instance = CoreController._(interface);
  }

  @visibleForTesting
  CoreController.scoped(this._interface);

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  static Future<void> ensureHomeDir() async {
    final homePath = await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    final isExists = await homeDir.exists();
    if (!isExists) {
      await homeDir.create(recursive: true);
    }
    await system.grantHomeDirAccess(homePath);
  }

  Future<void> init(int version) async {
    if (!isConcord) await ensureHomeDir();
    final homeDirPath = await appPath.homeDirPath;
    await _interface.init(InitParams(homeDir: homeDirPath, version: version));
  }

  /// An age-encrypted config is rewritten in place into its plaintext, and a
  /// share-link list into a config of its proxies.
  Future<String?> validateProfile(
    String path, [
    String ageSecretKey = '',
  ]) async {
    final file = File(path);
    if (await file.isAgeEncrypted) {
      if (ageSecretKey.isEmpty) {
        throw const AgeSecretKeyRequiredException();
      }
      await file.safeWriteAsString(
        await _interface.decryptConfig(path, ageSecretKey),
      );
    }
    final issue = await _interface.validateConfig(path);
    if (issue == null) {
      return null;
    }
    if (isConcord && await _isStructuredYaml(file)) return issue;
    final List<Map<String, dynamic>> proxies;
    try {
      proxies = await _interface.convertProxies(path);
    } on Exception {
      return issue;
    }
    if (proxies.isEmpty) {
      return issue;
    }
    await file.safeWriteAsString(
      await encodeYamlTask(
        isConcord ? concordSubscriptionProfile(proxies) : {'proxies': proxies},
      ),
    );
    return _interface.validateConfig(path);
  }

  Future<bool> _isStructuredYaml(File file) async {
    try {
      final yaml = loadPlainYaml(await file.readAsString());
      return yaml is Map || yaml is List;
    } on YamlException {
      return false;
    } on FormatException {
      return false;
    }
  }

  Future<Map<int, String>> validateProxies(List<Map<String, dynamic>> proxies) {
    if (proxies.isEmpty) {
      return Future.value(const {});
    }
    return _interface.validateProxies(proxies);
  }

  Future<Map<int, String>> validateFilters(List<String> filters) {
    if (filters.isEmpty) {
      return Future.value(const {});
    }
    return _interface.validateFilters(filters);
  }

  Future<List<String>> encodeShareLinks(List<Map<String, dynamic>> proxies) {
    if (proxies.isEmpty) {
      return Future.value(const []);
    }
    return _interface.encodeShareLinks(proxies);
  }

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> lines,
  ) {
    if (lines.isEmpty) {
      return Future.value(const []);
    }
    return _interface.decodeShareLinks(lines);
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    final path = await appPath.tempFilePath;
    final file = File(path);
    await file.safeWriteAsBytes(data);
    try {
      return await _interface.validateConfig(path);
    } finally {
      await file.safeDelete();
    }
  }

  Future<void> setupConfig({
    required SetupParams params,
    Future<void> Function()? preloadInvoke,
  }) async {
    if (preloadInvoke == null || isConcord) {
      await _interface.setupConfig(params);
      await preloadInvoke?.call();
      return;
    }
    await (_interface.setupConfig(params), preloadInvoke()).wait;
  }

  String? get concordMatchTarget => switch (_interface) {
    ConcordService(:final matchTarget) => matchTarget,
    _ => null,
  };

  Stream<Object?>? concordProxyChanges() => switch (_interface) {
    final ConcordService concord => concord.proxyChanges(),
    _ => null,
  };

  Future<Map<String, String>?> concordProfileSelections(int id) async {
    if (_interface case final ConcordService concord) {
      return concord.profileSelections(await appPath.getProfilePath('$id'));
    }
    return null;
  }

  Future<ChangeProxyResult> selectConcordProfileProxy(
    int id,
    ChangeProxyParams params,
  ) async => (_interface as ConcordService).selectProfileProxy(
    await appPath.getProfilePath('$id'),
    params,
  );

  Future<List<Group>> getProxiesGroups({
    required ProxiesSortType sortType,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String defaultTestUrl,
  }) async {
    final proxiesData = await _interface.getProxies();
    return toGroupsTask(
      ComputeGroupsState(
        proxiesData: proxiesData,
        sortType: sortType,
        delayMap: delayMap,
        selectedMap: selectedMap,
        defaultTestUrl: defaultTestUrl,
      ),
    );
  }

  Future<Map<String, dynamic>> readConfig(int id) async {
    final path = await appPath.getProfilePath(id.toString());
    final data = await _interface.readConfig(path);
    if (!isConcord) data['rules'] = data['rule'];
    data.remove('rule');
    return data;
  }

  Future<Map<String, dynamic>> getProfileOutbounds(int id) async {
    return _interface.getProfileOutbounds(
      await appPath.getProfilePath(id.toString()),
    );
  }

  Future<String> buildProfile(SetupBase base) async {
    final result = await _interface.buildProfile(base);
    return isConcord ? result : readSpilledText(result);
  }

  Future<String?> getProfileMatchTarget(int id) async {
    final path = await appPath.getProfilePath(id.toString());
    return lastMatchTarget((await _interface.getProfileBase(path)).matchRules);
  }

  Future<({ProfileBase base, String path})> getProfileBase(int id) async {
    final path = await appPath.getProfilePath(id.toString());
    final base = await _interface.getProfileBase(path);
    final config = Map<String, dynamic>.from(base.config)..remove('rule');
    return (base: base.copyWith(config: config), path: path);
  }
}

final coreController = CoreController();
