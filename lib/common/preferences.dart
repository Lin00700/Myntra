import 'dart:async';
import 'dart:convert';

import 'package:fl_clash/common/boot_record.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/system_dns.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Preferences {
  static Preferences? _instance;
  var _store = ResolveOnce(_open);

  Future<bool> get isInit async => await _store.value != null;

  Preferences._internal();

  static Future<SharedPreferences?> _open() async {
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  Future<void> rebind() async {
    _store = ResolveOnce(_open);
    await _store.value;
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<int> getVersion() async {
    final preferences = await _store.value;
    return preferences?.getInt('version') ?? 0;
  }

  Future<void> setVersion(int version) async {
    final preferences = await _store.value;
    await preferences?.setInt('version', version);
  }

  Future<int> getUpgradeVersion() async {
    final preferences = await _store.value;
    return preferences?.getInt('upgradeVersion') ?? 0;
  }

  Future<void> setUpgradeVersion(int version) async {
    final preferences = await _store.value;
    await preferences?.setInt('upgradeVersion', version);
  }

  Future<Map<String, Traffic>> getNodeUsage() async {
    try {
      final preferences = await _store.value;
      final usage = preferences?.getString(nodeUsageKey);
      if (usage == null) return const {};
      return {
        for (final MapEntry(:key, :value)
            in (json.decode(usage) as Map<String, dynamic>).entries)
          key: Traffic.fromJson(value as Map<String, Object?>),
      };
    } catch (e) {
      commonPrint.log('getNodeUsage error $e', logLevel: LogLevel.warning);
      return const {};
    }
  }

  Future<void> saveNodeUsage(Map<String, Traffic> usage) async {
    final preferences = await _store.value;
    await preferences?.setString(nodeUsageKey, json.encode(usage));
  }

  Future<Map<String, NodeExit>> getNodeExits() async {
    try {
      final preferences = await _store.value;
      final exits = preferences?.getString(nodeExitsKey);
      if (exits == null) return const {};
      return {
        for (final MapEntry(:key, :value)
            in (json.decode(exits) as Map<String, dynamic>).entries)
          key: NodeExit.fromJson(value as Map<String, Object?>),
      };
    } catch (e) {
      commonPrint.log('getNodeExits error $e', logLevel: LogLevel.warning);
      return const {};
    }
  }

  Future<void> saveNodeExits(Map<String, NodeExit> exits) async {
    final preferences = await _store.value;
    await preferences?.setString(nodeExitsKey, json.encode(exits));
  }

  Future<Map<String, ServerQuota>> getServerQuotas() async {
    try {
      final preferences = await _store.value;
      final quotas = preferences?.getString(serverQuotasKey);
      if (quotas == null) return const {};
      return {
        for (final MapEntry(:key, :value)
            in (json.decode(quotas) as Map<String, dynamic>).entries)
          key: ServerQuota.fromJson(value as Map<String, Object?>),
      };
    } catch (e) {
      commonPrint.log('getServerQuotas error $e', logLevel: LogLevel.warning);
      return const {};
    }
  }

  Future<void> saveServerQuotas(Map<String, ServerQuota> quotas) async {
    final preferences = await _store.value;
    await preferences?.setString(serverQuotasKey, json.encode(quotas));
  }

  Future<List<PanelServer>> getPanelServers() async =>
      (await _panelServerRecords()).servers;

  /// The ids of the records [getPanelServers] leaves out, still in use.
  Future<Set<String>> getUnreadPanelServerIds() async => {
    for (final item in (await _panelServerRecords()).unread)
      if (item case {'id': final String id}) id,
  };

  /// Records this version cannot read, perhaps a newer one's, go back as is.
  Future<bool> savePanelServers(List<PanelServer> servers) async {
    final unread = (await _panelServerRecords()).unread;
    final preferences = await _store.value;
    return await preferences?.setString(
          panelServersKey,
          json.encode([...servers, ...unread]),
        ) ??
        false;
  }

  Future<({List<PanelServer> servers, List<Object?> unread})>
  _panelServerRecords() async {
    const none = (servers: <PanelServer>[], unread: <Object?>[]);
    final preferences = await _store.value;
    final saved = preferences?.getString(panelServersKey);
    if (saved == null) {
      return none;
    }
    final Object? decoded;
    try {
      decoded = json.decode(saved);
    } on FormatException catch (e) {
      commonPrint.log('getPanelServers error $e', logLevel: LogLevel.warning);
      return none;
    }
    if (decoded is! List) {
      return none;
    }
    final servers = <PanelServer>[];
    final unread = <Object?>[];
    for (final item in decoded) {
      try {
        servers.add(PanelServer.fromJson(item as Map<String, Object?>));
      } catch (e) {
        commonPrint.log('panel server unread: $e', logLevel: LogLevel.warning);
        unread.add(item);
      }
    }
    return (servers: servers, unread: unread);
  }

  /// The server region last picked for [serverId]'s new REALITY lines; ""
  /// stands for automatic, null for never picked.
  Future<String?> getPanelLineRegion(String serverId) async {
    final preferences = await _store.value;
    return preferences?.getString('$panelLineRegionKey.$serverId');
  }

  Future<void> savePanelLineRegion(String serverId, String region) async {
    final preferences = await _store.value;
    await preferences?.setString('$panelLineRegionKey.$serverId', region);
  }

  Future<void> clearPanelLineRegion(String serverId) async {
    final preferences = await _store.value;
    await preferences?.remove('$panelLineRegionKey.$serverId');
  }

  /// The clock mode saved for [serverId], null until its menu bar picks one.
  Future<PanelClockMode?> getPanelClockMode(String serverId) async {
    final preferences = await _store.value;
    final saved = preferences?.getString('$panelClockModeKey.$serverId');
    for (final mode in PanelClockMode.values) {
      if (mode.name == saved) return mode;
    }
    return null;
  }

  Future<void> savePanelClockMode(String serverId, PanelClockMode mode) async {
    final preferences = await _store.value;
    await preferences?.setString('$panelClockModeKey.$serverId', mode.name);
  }

  /// Whether [serverId]'s clock uses twelve hours, null for the system's.
  Future<bool?> getPanelClockHour12(String serverId) async {
    final preferences = await _store.value;
    return preferences?.getBool('$panelClockHour12Key.$serverId');
  }

  Future<void> savePanelClockHour12(String serverId, bool? hour12) async {
    final preferences = await _store.value;
    final key = '$panelClockHour12Key.$serverId';
    if (hour12 == null) {
      await preferences?.remove(key);
    } else {
      await preferences?.setBool(key, hour12);
    }
  }

  Future<void> clearPanelClock(String serverId) async {
    final preferences = await _store.value;
    await preferences?.remove('$panelClockModeKey.$serverId');
    await preferences?.remove('$panelClockHour12Key.$serverId');
  }

  /// The saved window layout of [serverId]'s desktop, already decoded but not
  /// yet interpreted; corrupt or newer entries come back empty.
  Future<List<Map<String, Object?>>> getPanelWindowLayout(
    String serverId,
  ) async {
    final preferences = await _store.value;
    final saved = preferences?.getString('$panelWindowLayoutKey.$serverId');
    if (saved == null) {
      return const [];
    }
    try {
      final decoded = json.decode(saved);
      if (decoded is! List) {
        return const [];
      }
      return [
        for (final item in decoded)
          if (item is Map) Map<String, Object?>.from(item),
      ];
    } on FormatException catch (e) {
      commonPrint.log(
        'getPanelWindowLayout error $e',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  Future<void> savePanelWindowLayout(
    String serverId,
    List<Map<String, Object?>> layout,
  ) async {
    final preferences = await _store.value;
    final key = '$panelWindowLayoutKey.$serverId';
    if (layout.isEmpty) {
      await preferences?.remove(key);
    } else {
      await preferences?.setString(key, json.encode(layout));
    }
  }

  Future<void> clearPanelWindowLayout(String serverId) async {
    final preferences = await _store.value;
    await preferences?.remove('$panelWindowLayoutKey.$serverId');
  }

  Future<void> saveShareState(SharedState shareState) async {
    final preferences = await _store.value;
    await preferences?.setString('sharedState', json.encode(shareState));
  }

  /// The md5 of the config.yaml the Core last accepted, which is also what
  /// the Android service applies when it starts without Flutter.
  Future<String?> getAppliedConfigMd5() async {
    final preferences = await _store.value;
    return preferences?.getString(appliedConfigMd5Key);
  }

  Future<void> saveAppliedConfigMd5(String? md5) async {
    final preferences = await _store.value;
    if (md5 == null) {
      await preferences?.remove(appliedConfigMd5Key);
    } else {
      await preferences?.setString(appliedConfigMd5Key, md5);
    }
  }

  Future<void> saveResumeAfterUpdate() async {
    final preferences = await _store.value;
    await preferences?.setBool(resumeAfterUpdateKey, true);
  }

  Future<bool> hasResumeAfterUpdate() async {
    final preferences = await _store.value;
    return preferences?.getBool(resumeAfterUpdateKey) ?? false;
  }

  Future<void> clearResumeAfterUpdate() async {
    final preferences = await _store.value;
    await preferences?.remove(resumeAfterUpdateKey);
  }

  Future<void> saveRelaunchHidden() async {
    final preferences = await _store.value;
    await preferences?.setBool(relaunchHiddenKey, true);
  }

  Future<bool> takeRelaunchHidden() async {
    final preferences = await _store.value;
    final hidden = preferences?.getBool(relaunchHiddenKey) ?? false;
    await preferences?.remove(relaunchHiddenKey);
    return hidden;
  }

  /// The tag of the release a rollback left.
  Future<String?> getSkippedUpdate() async {
    final preferences = await _store.value;
    return preferences?.getString(skippedUpdateKey);
  }

  Future<void> saveSkippedUpdate(String tag) async {
    final preferences = await _store.value;
    await preferences?.setString(skippedUpdateKey, tag);
  }

  /// The release the Windows Concord edition's last update replaced.
  Future<String?> getPreviousRelease() async {
    final preferences = await _store.value;
    return preferences?.getString(previousReleaseKey);
  }

  Future<void> savePreviousRelease(String tag) async {
    final preferences = await _store.value;
    await preferences?.setString(previousReleaseKey, tag);
  }

  /// The release the Windows Concord edition last ran as.
  Future<String?> getInstalledRelease() async {
    final preferences = await _store.value;
    return preferences?.getString(installedReleaseKey);
  }

  Future<void> saveInstalledRelease(String tag) async {
    final preferences = await _store.value;
    await preferences?.setString(installedReleaseKey, tag);
  }

  Future<Map<String, Object?>?> getConfigMap() async {
    try {
      final preferences = await _store.value;
      final configString = preferences?.getString(configKey);
      if (configString == null) return null;
      final Map<String, Object?>? configMap = json.decode(configString);
      return configMap;
    } catch (e) {
      commonPrint.log(
        'getConfigMap error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<Map<String, Object?>?> getClashConfigMap() async {
    try {
      final preferences = await _store.value;
      final clashConfigString = preferences?.getString(clashConfigKey);
      if (clashConfigString == null) return null;
      return json.decode(clashConfigString);
    } catch (e) {
      commonPrint.log(
        'getClashConfigMap error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> clearClashConfig() async {
    try {
      final preferences = await _store.value;
      await preferences?.remove(clashConfigKey);
      return;
    } catch (e) {
      commonPrint.log(
        'clearClashConfig error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return;
    }
  }

  Future<Config?> getConfig() async {
    final configMap = await getConfigMap();
    if (configMap == null) {
      return null;
    }
    return Config.fromJson(configMap);
  }

  Future<bool> saveConfig(Config config) async {
    final preferences = await _store.value;
    return preferences?.setString(configKey, json.encode(config)) ?? false;
  }

  Future<SystemDnsRecord?> getSystemDnsRecord() async {
    try {
      final sharedPreferencesIns = await _store.value;
      final raw = sharedPreferencesIns?.getString(systemDnsRecordKey);
      if (raw == null) {
        return null;
      }
      return SystemDnsRecord.fromJson(json.decode(raw));
    } catch (e) {
      commonPrint.log(
        'getSystemDnsRecord error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> clearSystemDnsRecord() async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.remove(systemDnsRecordKey);
  }

  Future<BootRecord?> getBootRecord() async {
    try {
      final sharedPreferencesIns = await _store.value;
      final raw = sharedPreferencesIns?.getString(bootRecordKey);
      if (raw == null) {
        return null;
      }
      return BootRecord.fromJson(json.decode(raw));
    } catch (e) {
      commonPrint.log(
        'getBootRecord error ${e.toString()}',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> saveBootRecord(BootRecord record) async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.setString(bootRecordKey, json.encode(record));
  }

  Future<void> clearPreferences() async {
    final sharedPreferencesIns = await _store.value;
    await sharedPreferencesIns?.clear();
  }
}

final preferences = Preferences();
