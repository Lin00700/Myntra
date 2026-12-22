import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

import '../concord/udp_pair.dart' show normalizeServerHost;

int _asInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

int? _asNullableInt(Object? value) => value is num ? value.toInt() : null;

String _asString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

List<String> _asStringList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return [for (final item in value) item.toString()];
}

List<int> _asIntList(Object? value) {
  if (value is! List) {
    return const [];
  }
  return [for (final item in value.whereType<num>()) item.toInt()];
}

DateTime _fromUnixMillis(Object? value) {
  final ms = _asNullableInt(value);
  if (ms == null || ms <= 0) {
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
  return DateTime.fromMillisecondsSinceEpoch(ms);
}

Traffic concordTrafficToSpeed(Map<String, Object?> json) =>
    Traffic(up: _asInt(json['up']), down: _asInt(json['down']));

Traffic concordTrafficToTotal(Map<String, Object?> json) =>
    Traffic(up: _asInt(json['totalUp']), down: _asInt(json['totalDown']));

CoreMemoryStats concordCoreStatsToMemory(Map<String, Object?> json) =>
    CoreMemoryStats(rss: _asInt(json['rss']));

/// What Home reads off a node that Concord's node list leaves out, taken
/// from its definition as the Go core's `proxyView` took it from the outbound.
Map<String, Object?> concordNodeFacts(Map<Object?, Object?> definition) {
  final reality = definition['reality-opts'];
  return {
    'reality':
        _asString(definition['type']).toLowerCase() == 'vless' &&
        reality is Map &&
        _asString(reality['public-key']).isNotEmpty,
    'server': normalizeServerHost(_asString(definition['server'])),
    'warning': _asString(definition['myntra-warning']).trim(),
    'dialer': _asString(definition['dialer-proxy']),
  };
}

Map<String, NodeTraffic> concordUsageBatchToNodeTraffic(
  Map<String, Object?> batch, {
  Duration? elapsed,
}) {
  int rateOf(int bytes) => elapsed == null || elapsed <= Duration.zero
      ? 0
      : bytes * Duration.microsecondsPerSecond ~/ elapsed.inMicroseconds;
  final rawEntries = batch['entries'];
  final entries = rawEntries is List
      ? rawEntries.whereType<Map>()
      : const <Map>[];
  final uploadByNode = <String, int>{};
  final downloadByNode = <String, int>{};
  final slotsByNode = <String, Map<int, int>>{};
  for (final raw in entries) {
    final node = _asString(raw['node']);
    if (node.isEmpty) {
      continue;
    }
    final up = _asInt(raw['up']);
    final down = _asInt(raw['down']);
    uploadByNode[node] = (uploadByNode[node] ?? 0) + up;
    downloadByNode[node] = (downloadByNode[node] ?? 0) + down;
    final slotMs = _asNullableInt(raw['slot']);
    if (slotMs != null && slotMs > 0) {
      final slotSec = slotMs ~/ 1000;
      final slots = slotsByNode[node] ??= <int, int>{};
      slots[slotSec] = (slots[slotSec] ?? 0) + up + down;
    }
  }
  return {
    for (final node in uploadByNode.keys)
      node: NodeTraffic(
        up: rateOf(uploadByNode[node]!),
        down: rateOf(downloadByNode[node]!),
        upload: uploadByNode[node] ?? 0,
        download: downloadByNode[node] ?? 0,
        quarterHours: Map<int, int>.unmodifiable(slotsByNode[node] ?? const {}),
      ),
  };
}

RouteSnapshot concordRouteStampToSnapshot(Map<String, Object?> json) =>
    RouteSnapshot(
      coreEpoch: _asInt(json['epoch']),
      routeVersion: _asInt(json['version']),
      running: json['running'] == true,
    );

OutboundIpResult concordOutboundIpToResult(Map<String, Object?> json) =>
    OutboundIpResult(
      url: _asString(json['url']),
      body: _asString(json['body']),
      delay: _asInt(json['delay']),
      chains: _asStringList(json['chains']),
      error: json['error'] as String?,
      coreEpoch: _asInt(json['epoch']),
      routeVersion: _asInt(json['version']),
    );

List<ServiceCheckItem> concordServiceListToItems(Map<String, Object?> json) {
  final raw = json['items'];
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw.whereType<Map>())
      ServiceCheckItem(
        name: _asString(item['name']),
        status: _asString(item['status']),
        region: _asString(item['region']),
        ip: _asString(item['ip']),
        delay: _asInt(item['delay']),
        chains: _asStringList(item['chains']),
        checkedAt: _asInt(item['checkedAt']),
        coreEpoch: _asInt(item['epoch']),
        routeVersion: _asInt(item['version']),
      ),
  ];
}

DnsMode? _parseDnsMode(Object? raw) => switch (raw) {
  'normal' => DnsMode.normal,
  'fake-ip' => DnsMode.fakeIp,
  'redir-host' => DnsMode.redirHost,
  'hosts' => DnsMode.hosts,
  _ => null,
};

ConnectionFailure? _parseFailure(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final kind = ConnectionFailureKind.values.firstWhere(
    (value) => value.name == raw['kind'],
    orElse: () => ConnectionFailureKind.other,
  );
  return ConnectionFailure(kind: kind, message: _asString(raw['message']));
}

ConnectionTiming? _parseTiming(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  return ConnectionTiming(
    accepted: _fromUnixMillis(raw['accepted']),
    dnsStart: _asNullableInt(raw['dnsStart']),
    dnsEnd: _asNullableInt(raw['dnsEnd']),
    routed: _asNullableInt(raw['routed']),
    dialStart: _asNullableInt(raw['dialStart']),
    connected: _asNullableInt(raw['connected']),
    tls: _asNullableInt(raw['tls']),
    dialEnd: _asNullableInt(raw['dialEnd']),
    decrypted: _asNullableInt(raw['decrypted']),
  );
}

ConnectionEnd concordConnectionEndToModel(Map<String, Object?> json) {
  final reason = ConnectionEndReason.values.firstWhere(
    (value) => value.name == json['reason'],
    orElse: () => ConnectionEndReason.error,
  );
  return ConnectionEnd(
    reason: reason,
    endedAt: _fromUnixMillis(json['endedAt']),
    message: _asString(json['message']),
  );
}

TrackerInfo concordConnectionToTrackerInfo(
  Map<String, Object?> json, {
  ConnectionEnd? end,
  DateTime? closedAt,
}) {
  final host = _asString(json['host']);
  final sniffHost = _asString(json['sniffHost']);
  final effectiveHost = host.isNotEmpty ? host : sniffHost;
  final sourcePort = _asNullableInt(json['sourcePort']);
  final destinationPort = _asNullableInt(json['destinationPort']);
  final failure = _parseFailure(json['failure']);
  final start = _fromUnixMillis(json['start']);
  final effectiveClosedAt = closedAt ?? (failure != null ? start : null);
  return TrackerInfo(
    id: '${json['id'] ?? ''}',
    upload: _asInt(json['upload']),
    download: _asInt(json['download']),
    start: start,
    metadata: Metadata(
      uid: _asInt(json['uid']),
      network: _asString(json['network']),
      sourceIP: _asString(json['sourceIp']),
      sourcePort: sourcePort != null ? '$sourcePort' : '',
      destinationIP: _asString(json['destinationIp']),
      destinationPort: destinationPort != null ? '$destinationPort' : '',
      host: effectiveHost,
      dnsMode: _parseDnsMode(json['dnsMode']),
      process: _asString(json['process']),
      processPath: _asString(json['processPath']),
      remoteDestination: _asString(json['remoteDestination']),
      sourceGeoIP: _asStringList(json['sourceGeoIp']),
      destinationGeoIP: _asStringList(json['destinationGeoIp']),
      sourceIPASN: _asString(json['sourceAsn']),
      destinationIPASN: _asString(json['destinationAsn']),
      specialRules: _asString(json['specialRules']),
      specialProxy: _asString(json['specialProxy']),
      mitm: json['mitm'] == true,
      mitmRefused: json['mitmRefused'] == true,
    ),
    chains: _asStringList(json['chains']),
    rule: _asString(json['rule']),
    rulePayload: _asString(json['rulePayload']),
    ruleIndex: _asNullableInt(json['ruleIndex']),
    dnsQueries: _asIntList(json['dnsQueries']),
    failure: failure,
    timing: _parseTiming(json['timing']),
    end: end,
    closedAt: effectiveClosedAt,
  );
}

DnsQueryInitiator? _parseDnsInitiator(Object? raw) {
  if (raw is! String) {
    return null;
  }
  for (final value in DnsQueryInitiator.values) {
    if (value.name == raw) {
      return value;
    }
  }
  return null;
}

DnsQuery concordDnsEntryToQuery(Map<String, Object?> json) => DnsQuery(
  id: _asNullableInt(json['id']),
  domain: _asString(json['domain']),
  type: _asString(json['type']),
  initiator: _parseDnsInitiator(json['initiator']),
  upstream: _asString(json['upstream']),
  cached: json['cached'] == true,
  answers: _asStringList(json['answers']),
  rcode: _asString(json['rcode']),
  error: _asString(json['error']),
  delay: _asInt(json['delay']),
  time: _fromUnixMillis(json['time']),
);

LogLevel _parseLogLevel(Object? raw) {
  final name = _asString(raw, 'info').toLowerCase();
  return switch (name) {
    'debug' || 'trace' => LogLevel.debug,
    'warn' || 'warning' => LogLevel.warning,
    'error' => LogLevel.error,
    'silent' => LogLevel.silent,
    _ => LogLevel.info,
  };
}

Log concordLogEntryToLog(Map<String, Object?> json) {
  final rawTime = _asNullableInt(json['time']);
  final timestamp = rawTime != null && rawTime > 0
      ? DateTime.fromMillisecondsSinceEpoch(rawTime)
      : DateTime.now();
  return Log(
    logLevel: _parseLogLevel(json['level']),
    payload: redactPanelTokens(_asString(json['text'])),
    dateTime: timestamp.showFull,
  );
}

ExternalProvider concordProviderInfoToExternal(Map<String, Object?> json) {
  final rawSub = json['subscriptionInfo'];
  SubscriptionInfo? subscriptionInfo;
  if (rawSub is Map) {
    subscriptionInfo = SubscriptionInfo(
      upload: _asInt(rawSub['upload']),
      download: _asInt(rawSub['download']),
      total: _asInt(rawSub['total']),
      expire: _asInt(rawSub['expire']),
    );
  }
  final path = _asString(json['path']);
  return ExternalProvider(
    name: _asString(json['name']),
    type: switch (json['type']) {
      'proxy' => 'Proxy',
      'rule' => 'Rule',
      _ => _asString(json['type']),
    },
    path: path.isEmpty ? null : path,
    count: _asInt(json['count']),
    subscriptionInfo: subscriptionInfo,
    vehicleType: _asString(json['vehicleType']),
    updateAt: _fromUnixMillis(json['updatedAt']),
  );
}

Map<String, Object?> concordProviderToCoreJson(ExternalProvider provider) {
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

List<ExternalProvider> concordProviderListToExternal(
  Map<String, Object?> json,
) {
  final raw = json['providers'];
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw.whereType<Map>())
      concordProviderInfoToExternal(Map<String, Object?>.from(item)),
  ];
}

/// The app's counters, as a route or a probe answer carries them.
Map<String, Object?> concordRouteStamp(Map<String, Object?> json) => {
  'core-epoch': _asInt(json['epoch']),
  'route-version': _asInt(json['version']),
};

Map<String, Object?> concordRouteSnapshot(Map<String, Object?> json) => {
  ...concordRouteStamp(json),
  'running': json['running'] == true,
};

/// No answer names the exits it took, so every one of them is asked again once
/// the route has changed.
Map<String, Object?> concordProbeAnswer(Map<String, Object?> json) => {
  ...json,
  ...concordRouteStamp(json),
  'checked-at': ?json['checkedAt'],
};

List<CoreEvent> concordCoreEventToEvents(Map<String, Object?> json) {
  switch (json['type']) {
    case 'resourceUpdate':
      final kind = _asString(json['kind']);
      final name = _asString(json['name']);
      final phase = _asString(json['phase']);
      if (kind == 'geo') {
        return [
          CoreEvent(
            type: CoreEventType.geoUpdate,
            data: <String, Object?>{
              'type': name,
              'updating': phase == 'updating',
              'skipped': phase == 'unchanged',
              'error': phase == 'failed' ? _asString(json['error']) : null,
            },
          ),
        ];
      }
      if ((kind == 'proxyProvider' || kind == 'ruleProvider') &&
          (phase == 'updated' || phase == 'unchanged')) {
        return [CoreEvent(type: CoreEventType.loaded, data: name)];
      }
      return const [];
    case 'dialerLoop':
      final name = _asString(json['name']);
      if (name.isEmpty) {
        return const [];
      }
      return [CoreEvent(type: CoreEventType.dialerLoop, data: name)];
    case 'delay':
      return [
        CoreEvent(
          type: CoreEventType.delay,
          data: <String, Object?>{
            'name': _asString(json['name']),
            'url': _asString(json['url']),
            'value': _asInt(json['value']),
          },
        ),
      ];
    default:
      return const [];
  }
}
