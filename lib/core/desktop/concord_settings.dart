import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

extension ConcordSettings on UpdateParams {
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
      ('mode', 'mode', (savedProfile ? mode : Mode.rule).name),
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
