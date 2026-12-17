import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

extension ConcordSettings on UpdateParams {
  /// `routeConcordProfile` turns the mode into rules, so no mode here reaches
  /// Concord's own global or direct mode, which start at DIRECT.
  Mode _routing(bool savedProfile) =>
      savedProfile && mode != Mode.rule ? Mode.global : Mode.rule;

  Map<String, Object?> concordSettings({
    required bool savedProfile,
    bool patch = false,
  }) {
    final fields = [
      (
        'tun',
        'tun',
        {
          'enable': tun.enable,
          'device': tun.device,
          patch ? 'autoRoute' : 'auto-route': true,
        },
      ),
      ('mixed-port', 'mixedPort', mixedPort),
      ('allow-lan', 'allowLan', allowLan),
      ('find-process-mode', 'findProcessMode', findProcessMode.name),
      if (!patch) ('mode', 'mode', _routing(savedProfile).name),
      ('log-level', 'logLevel', logLevel.name),
      ('ipv6', 'ipv6', ipv6),
      ('tcp-concurrent', 'tcpConcurrent', tcpConcurrent),
      ('unified-delay', 'unifiedDelay', unifiedDelay),
      ('external-controller', 'externalController', externalController.value),
      ('secret', 'secret', secret),
      ('authentication', 'authentication', authentication),
      ('geo-auto-update', 'geoAutoUpdate', geoAutoUpdate),
    ];
    return {
      for (final (yamlKey, patchKey, value) in fields)
        (patch ? patchKey : yamlKey): ?value,
    };
  }
}
