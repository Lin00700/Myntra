import 'dart:convert';

import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/models/models.dart';

import 'concord_diagnostics.dart';

const Set<CoreMethod> concordTelemetryMethods = {
  CoreMethod.coreGc,
  CoreMethod.coreMemory,
  CoreMethod.proxyList,
  CoreMethod.providerList,
  CoreMethod.providerGet,
  CoreMethod.providerUpdate,
  CoreMethod.providerSideLoad,
  CoreMethod.trafficCurrent,
  CoreMethod.trafficTotal,
  CoreMethod.trafficReset,
  CoreMethod.trafficNodes,
  CoreMethod.connectionList,
  CoreMethod.connectionCount,
  CoreMethod.connectionClose,
  CoreMethod.connectionCloseAll,
  CoreMethod.connectionReset,
  CoreMethod.dnsClearCache,
  CoreMethod.logStart,
  CoreMethod.logStop,
  CoreMethod.ruleList,
  CoreMethod.ruleSetDump,
  CoreMethod.ruleSetCompile,
  CoreMethod.geoUpdate,
  CoreMethod.routeWatch,
  CoreMethod.routeCheck,
  CoreMethod.probeOutboundIp,
  CoreMethod.probeServices,
};

/// Dispatches Unit G+H [CoreMethod] calls onto a live [ConcordTelemetryBridge].
Future<Object?> dispatchConcordTelemetryMethod(
  ConcordTelemetryBridge bridge, {
  required CoreMethod method,
  Object? arguments,
}) async {
  switch (method) {
    case CoreMethod.coreGc:
      await bridge.forceGc();
      return null;
    case CoreMethod.coreMemory:
      return (await bridge.getMemoryStats()).toJson();
    case CoreMethod.proxyList:
      return jsonDecode(jsonEncode((await bridge.getProxies()).toJson()));
    case CoreMethod.providerList:
      final providers = await bridge.getExternalProviders();
      return [for (final provider in providers) _providerToCoreJson(provider)];
    case CoreMethod.providerGet:
      final name = _argString(arguments, 'name') ?? arguments as String? ?? '';
      final provider = await bridge.getExternalProvider(name);
      return provider == null ? null : _providerToCoreJson(provider);
    case CoreMethod.providerUpdate:
      final name = _argString(arguments, 'name') ?? arguments as String? ?? '';
      await bridge.updateExternalProvider(name);
      return null;
    case CoreMethod.providerSideLoad:
      final name = _argString(arguments, 'name') ?? '';
      final data = _argString(arguments, 'data') ?? '';
      await bridge.sideLoadExternalProvider(name, data);
      return null;
    case CoreMethod.trafficCurrent:
      final onlyProxy = arguments == true;
      return bridge.getTraffic(onlyProxy).toJson();
    case CoreMethod.trafficTotal:
      final onlyProxy = arguments == true;
      return bridge.getTotalTraffic(onlyProxy).toJson();
    case CoreMethod.trafficReset:
      await bridge.resetTraffic();
      return null;
    case CoreMethod.trafficNodes:
      final nodes = await bridge.getNodeTraffic();
      return {
        for (final entry in nodes.entries) entry.key: entry.value.toJson(),
      };
    case CoreMethod.connectionList:
      return jsonDecode(
        jsonEncode({
          'connections': [
            for (final conn in bridge.getConnections()) conn.toJson(),
          ],
        }),
      );
    case CoreMethod.connectionCount:
      return bridge.getConnectionCount();
    case CoreMethod.connectionClose:
      final id = arguments is String
          ? arguments
          : _argString(arguments, 'id') ?? '';
      await bridge.closeConnection(id);
      return null;
    case CoreMethod.connectionCloseAll:
      await bridge.closeConnections();
      return null;
    case CoreMethod.connectionReset:
      await bridge.resetConnections();
      return null;
    case CoreMethod.dnsClearCache:
      await bridge.clearDnsCache();
      return null;
    case CoreMethod.logStart:
      await bridge.startLog();
      return null;
    case CoreMethod.logStop:
      await bridge.stopLog();
      return null;
    case CoreMethod.ruleList:
      return bridge.getRulesRaw();
    case CoreMethod.ruleSetDump:
      final path = arguments is String
          ? arguments
          : _argString(arguments, 'path') ?? '';
      return bridge.dumpRuleSet(path);
    case CoreMethod.ruleSetCompile:
      final name = _argString(arguments, 'name') ?? '';
      final url = _argString(arguments, 'url') ?? '';
      final info = await bridge.compileRuleSet(name, url: url);
      return {'behavior': info.behavior, 'format': info.format};
    case CoreMethod.geoUpdate:
      final type = arguments is String
          ? arguments
          : _argString(arguments, 'type') ?? '';
      await bridge.updateGeoData(type);
      return null;
    case CoreMethod.routeWatch:
      final watch = arguments == true;
      return (await bridge.watchRoute(watch)).toJson();
    case CoreMethod.routeCheck:
      final params = arguments is Map
          ? CheckRoutesParams.fromJson(Map<String, Object?>.from(arguments))
          : const CheckRoutesParams();
      return (await bridge.checkRoutes(params)).toJson();
    case CoreMethod.probeOutboundIp:
      final params = arguments is Map
          ? OutboundIpParams.fromJson(Map<String, Object?>.from(arguments))
          : const OutboundIpParams(timeout: 10000);
      return (await bridge.outboundIp(params)).toJson();
    case CoreMethod.probeServices:
      final params = arguments is Map
          ? ServiceCheckParams.fromJson(Map<String, Object?>.from(arguments))
          : const ServiceCheckParams(timeout: 10000);
      final items = await bridge.serviceCheck(params);
      return [for (final item in items) item.toJson()];
    default:
      throw UnsupportedError(
        '${method.wireName} is not a Concord telemetry/diagnostics method',
      );
  }
}

Map<String, Object?> _providerToCoreJson(ExternalProvider provider) {
  final sub = provider.subscriptionInfo;
  return {
    'name': provider.name,
    'type': provider.type,
    'path': provider.path,
    'count': provider.count,
    'subscription-info': sub == null
        ? null
        : {
            'Upload': sub.upload,
            'Download': sub.download,
            'Total': sub.total,
            'Expire': sub.expire,
          },
    'vehicle-type': provider.vehicleType,
    'update-at': provider.updateAt.toIso8601String(),
  };
}

String? _argString(Object? arguments, String key) {
  if (arguments is Map) {
    final value = arguments[key];
    return value is String ? value : null;
  }
  return null;
}
