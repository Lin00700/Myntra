import 'package:fl_clash/models/models.dart';

String normalizeConcordGroupType(String raw) {
  switch (raw.toLowerCase()) {
    case 'select':
    case 'selector':
      return 'Selector';
    case 'url-test':
    case 'urltest':
      return 'URLTest';
    case 'fallback':
      return 'Fallback';
    case 'load-balance':
    case 'loadbalance':
      return 'LoadBalance';
    case 'relay':
      return 'Relay';
    default:
      return raw;
  }
}

ProxiesData concordGroupsToProxiesData(
  Map<String, dynamic> groupsResult, {
  Map<String, dynamic>? statesResult,
}) {
  final statesByName = <String, Map<String, dynamic>>{};
  final rawStates = statesResult?['proxies'];
  if (rawStates is List) {
    for (final item in rawStates) {
      if (item is Map && item['name'] is String) {
        statesByName[item['name'] as String] = Map<String, dynamic>.from(item);
      }
    }
  }

  final proxies = <String, dynamic>{};

  final rawNodes = groupsResult['nodes'];
  if (rawNodes is List) {
    for (final item in rawNodes) {
      if (item is! Map || item['name'] is! String) continue;
      final name = item['name'] as String;
      final state = statesByName[name];
      proxies[name] = <String, dynamic>{
        'name': name,
        'type': (item['type'] as String?) ?? '',
        if (item['provider'] is String) 'provider': item['provider'],
        'udp': (state?['udp'] as bool?) ?? false,
        'alive': (state?['alive'] as bool?) ?? true,
      };
    }
  }

  final rawGroups = groupsResult['groups'];
  if (rawGroups is List) {
    for (final item in rawGroups) {
      if (item is! Map || item['name'] is! String) continue;
      final name = item['name'] as String;
      final state = statesByName[name];
      final rawAll = item['all'];
      proxies[name] = <String, dynamic>{
        'name': name,
        'type': normalizeConcordGroupType((item['type'] as String?) ?? ''),
        if (item['now'] is String) 'now': item['now'],
        'all': rawAll is List
            ? [for (final m in rawAll) '$m']
            : const <String>[],
        'testUrl': (item['test_url'] as String?) ?? '',
        'hidden': (item['hidden'] as bool?) ?? false,
        'icon': (item['icon'] as String?) ?? '',
        'udp': (state?['udp'] as bool?) ?? false,
        'alive': (state?['alive'] as bool?) ?? true,
      };
    }
  }

  final rawOrder = groupsResult['order'];
  final order = rawOrder is List
      ? [for (final name in rawOrder) '$name']
      : <String>[];

  return ProxiesData(proxies: proxies, all: order);
}

Delay concordDelayToModel(Map<String, dynamic> raw) {
  final value = (raw['value'] as num?)?.toInt();
  return Delay(
    name: (raw['name'] as String?) ?? '',
    url: (raw['url'] as String?) ?? '',
    value: value != null && value > 0 ? value : -1,
  );
}

ExternalProvider concordProviderToModel(Map<String, dynamic> raw) {
  final rawType = ((raw['type'] as String?) ?? '').toLowerCase();
  final type = rawType == 'rule' ? 'Rule' : 'Proxy';
  final updatedMs = (raw['updated_at'] as num?)?.toInt();
  final updateAt = updatedMs != null && updatedMs > 0
      ? DateTime.fromMillisecondsSinceEpoch(updatedMs)
      : DateTime.fromMillisecondsSinceEpoch(0);
  final rawSub = raw['subscription_info'];
  SubscriptionInfo? subscriptionInfo;
  if (rawSub is Map) {
    subscriptionInfo = SubscriptionInfo(
      upload: (rawSub['upload'] as num?)?.toInt() ?? 0,
      download: (rawSub['download'] as num?)?.toInt() ?? 0,
      total: (rawSub['total'] as num?)?.toInt() ?? 0,
      expire: (rawSub['expire'] as num?)?.toInt() ?? 0,
    );
  }
  return ExternalProvider(
    name: (raw['name'] as String?) ?? '',
    type: type,
    path: raw['path'] as String?,
    count: (raw['count'] as num?)?.toInt() ?? 0,
    subscriptionInfo: subscriptionInfo,
    vehicleType: (raw['vehicle_type'] as String?) ?? 'File',
    updateAt: updateAt,
  );
}

List<ExternalProvider> concordProviderListToModels(Map<String, dynamic> raw) {
  final items = raw['providers'];
  if (items is! List) return const [];
  return [
    for (final item in items)
      if (item is Map) concordProviderToModel(Map<String, dynamic>.from(item)),
  ];
}
