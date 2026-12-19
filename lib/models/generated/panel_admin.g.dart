// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../panel_admin.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PanelExitWireGuard _$PanelExitWireGuardFromJson(Map<String, dynamic> json) =>
    _PanelExitWireGuard(
      addresses:
          (json['addresses'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      peerPublicKey: json['peerPublicKey'] as String? ?? '',
      preSharedKey: json['preSharedKey'] as bool? ?? false,
      reserved:
          (json['reserved'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      mtu: (json['mtu'] as num?)?.toInt() ?? 0,
      keepAlive: (json['keepAlive'] as num?)?.toInt() ?? 0,
      endpointName: json['endpointName'] as String? ?? '',
    );

Map<String, dynamic> _$PanelExitWireGuardToJson(_PanelExitWireGuard instance) =>
    <String, dynamic>{
      'addresses': instance.addresses,
      'peerPublicKey': instance.peerPublicKey,
      'preSharedKey': instance.preSharedKey,
      'reserved': instance.reserved,
      'mtu': instance.mtu,
      'keepAlive': instance.keepAlive,
      'endpointName': instance.endpointName,
    };

_PanelExitFreedom _$PanelExitFreedomFromJson(Map<String, dynamic> json) =>
    _PanelExitFreedom(
      sendThrough: json['sendThrough'] as String? ?? '',
      interface: json['interface'] as String? ?? '',
      domainStrategy: json['domainStrategy'] as String? ?? '',
    );

Map<String, dynamic> _$PanelExitFreedomToJson(_PanelExitFreedom instance) =>
    <String, dynamic>{
      'sendThrough': instance.sendThrough,
      'interface': instance.interface,
      'domainStrategy': instance.domainStrategy,
    };

_PanelExitSummary _$PanelExitSummaryFromJson(Map<String, dynamic> json) =>
    _PanelExitSummary(
      protocol: json['protocol'] as String? ?? '',
      host: json['host'] as String? ?? '',
      port: (json['port'] as num?)?.toInt() ?? 0,
      network: json['network'] as String? ?? '',
      security: json['security'] as String? ?? '',
      serverName: json['serverName'] as String? ?? '',
      flow: json['flow'] as String? ?? '',
      method: json['method'] as String? ?? '',
      auth: json['auth'] as bool? ?? false,
      obfs: json['obfs'] as bool? ?? false,
      pinned: json['pinned'] as bool? ?? false,
      plaintext: json['plaintext'] as bool? ?? false,
      udp: json['udp'] as bool? ?? false,
      wireguard: json['wireguard'] == null
          ? null
          : PanelExitWireGuard.fromJson(
              json['wireguard'] as Map<String, dynamic>,
            ),
      freedom: json['freedom'] == null
          ? null
          : PanelExitFreedom.fromJson(json['freedom'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PanelExitSummaryToJson(_PanelExitSummary instance) =>
    <String, dynamic>{
      'protocol': instance.protocol,
      'host': instance.host,
      'port': instance.port,
      'network': instance.network,
      'security': instance.security,
      'serverName': instance.serverName,
      'flow': instance.flow,
      'method': instance.method,
      'auth': instance.auth,
      'obfs': instance.obfs,
      'pinned': instance.pinned,
      'plaintext': instance.plaintext,
      'udp': instance.udp,
      'wireguard': instance.wireguard,
      'freedom': instance.freedom,
    };

_PanelSockopt _$PanelSockoptFromJson(Map<String, dynamic> json) =>
    _PanelSockopt(
      tcpFastOpen: json['tcpFastOpen'] as bool? ?? false,
      keepAliveIdle: (json['keepAliveIdle'] as num?)?.toInt() ?? 0,
      keepAliveInterval: (json['keepAliveInterval'] as num?)?.toInt() ?? 0,
      congestion: json['congestion'] as String? ?? '',
    );

Map<String, dynamic> _$PanelSockoptToJson(_PanelSockopt instance) =>
    <String, dynamic>{
      'tcpFastOpen': instance.tcpFastOpen,
      'keepAliveIdle': instance.keepAliveIdle,
      'keepAliveInterval': instance.keepAliveInterval,
      'congestion': instance.congestion,
    };

_PanelExit _$PanelExitFromJson(Map<String, dynamic> json) => _PanelExit(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String? ?? '',
  region: json['region'] as String? ?? '',
  nextId: (json['nextId'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  summary: json['summary'] == null
      ? const PanelExitSummary()
      : PanelExitSummary.fromJson(json['summary'] as Map<String, dynamic>),
  sockopt: json['sockopt'] == null
      ? const PanelSockopt()
      : PanelSockopt.fromJson(json['sockopt'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PanelExitToJson(_PanelExit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'region': instance.region,
      'nextId': instance.nextId,
      'createdAt': instance.createdAt?.toIso8601String(),
      'summary': instance.summary,
      'sockopt': instance.sockopt,
    };

_PanelExitPreview _$PanelExitPreviewFromJson(Map<String, dynamic> json) =>
    _PanelExitPreview(
      name: json['name'] as String? ?? '',
      summary: json['summary'] == null
          ? const PanelExitSummary()
          : PanelExitSummary.fromJson(json['summary'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PanelExitPreviewToJson(_PanelExitPreview instance) =>
    <String, dynamic>{'name': instance.name, 'summary': instance.summary};

_PanelWireGuardInput _$PanelWireGuardInputFromJson(Map<String, dynamic> json) =>
    _PanelWireGuardInput(
      privateKey: json['privateKey'] as String? ?? '',
      preSharedKey: json['preSharedKey'] as String?,
      addresses:
          (json['addresses'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      peerPublicKey: json['peerPublicKey'] as String? ?? '',
      endpoint: json['endpoint'] as String? ?? '',
      reserved:
          (json['reserved'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      mtu: (json['mtu'] as num?)?.toInt() ?? 0,
      keepAlive: (json['keepAlive'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelWireGuardInputToJson(
  _PanelWireGuardInput instance,
) => <String, dynamic>{
  'privateKey': instance.privateKey,
  'preSharedKey': ?instance.preSharedKey,
  'addresses': instance.addresses,
  'peerPublicKey': instance.peerPublicKey,
  'endpoint': instance.endpoint,
  'reserved': instance.reserved,
  'mtu': instance.mtu,
  'keepAlive': instance.keepAlive,
};

_PanelExitInput _$PanelExitInputFromJson(Map<String, dynamic> json) =>
    _PanelExitInput(
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      link: json['link'] as String?,
      wireguard: json['wireguard'] == null
          ? null
          : PanelWireGuardInput.fromJson(
              json['wireguard'] as Map<String, dynamic>,
            ),
      freedom: json['freedom'] == null
          ? null
          : PanelExitFreedom.fromJson(json['freedom'] as Map<String, dynamic>),
      sockopt: json['sockopt'] == null
          ? null
          : PanelSockopt.fromJson(json['sockopt'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PanelExitInputToJson(_PanelExitInput instance) =>
    <String, dynamic>{
      'name': instance.name,
      'region': instance.region,
      'link': ?instance.link,
      'wireguard': ?instance.wireguard?.toJson(),
      'freedom': ?instance.freedom?.toJson(),
      'sockopt': ?instance.sockopt?.toJson(),
    };

_PanelLineRoute _$PanelLineRouteFromJson(Map<String, dynamic> json) =>
    _PanelLineRoute(
      id: (json['id'] as num).toInt(),
      exitId: (json['exitId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PanelLineRouteToJson(_PanelLineRoute instance) =>
    <String, dynamic>{'id': instance.id, 'exitId': instance.exitId};

_PanelExitRoute _$PanelExitRouteFromJson(Map<String, dynamic> json) =>
    _PanelExitRoute(
      id: (json['id'] as num).toInt(),
      nextId: (json['nextId'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PanelExitRouteToJson(_PanelExitRoute instance) =>
    <String, dynamic>{'id': instance.id, 'nextId': instance.nextId};

_PanelRouting _$PanelRoutingFromJson(Map<String, dynamic> json) =>
    _PanelRouting(
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((e) => PanelLineRoute.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      exits:
          (json['exits'] as List<dynamic>?)
              ?.map((e) => PanelExitRoute.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PanelRoutingToJson(_PanelRouting instance) =>
    <String, dynamic>{
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'exits': instance.exits.map((e) => e.toJson()).toList(),
    };

_PanelExitLatency _$PanelExitLatencyFromJson(Map<String, dynamic> json) =>
    _PanelExitLatency(
      id: (json['id'] as num).toInt(),
      rttMs: (json['rttMs'] as num?)?.toDouble(),
      measuredAt: json['measuredAt'] == null
          ? null
          : DateTime.parse(json['measuredAt'] as String),
      unmeasured: json['unmeasured'] as String? ?? '',
      error: json['error'] as String? ?? '',
    );

Map<String, dynamic> _$PanelExitLatencyToJson(_PanelExitLatency instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rttMs': instance.rttMs,
      'measuredAt': instance.measuredAt?.toIso8601String(),
      'unmeasured': instance.unmeasured,
      'error': instance.error,
    };

_PanelExitLatencies _$PanelExitLatenciesFromJson(Map<String, dynamic> json) =>
    _PanelExitLatencies(
      refreshing: json['refreshing'] as bool? ?? false,
      exits:
          (json['exits'] as List<dynamic>?)
              ?.map((e) => PanelExitLatency.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PanelExitLatenciesToJson(_PanelExitLatencies instance) =>
    <String, dynamic>{
      'refreshing': instance.refreshing,
      'exits': instance.exits,
    };

_PanelRule _$PanelRuleFromJson(Map<String, dynamic> json) => _PanelRule(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String? ?? '',
  enabled: json['enabled'] as bool? ?? true,
  clientIds: (json['clientIds'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  lineIds: (json['lineIds'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  domains:
      (json['domains'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  ips:
      (json['ips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  network: json['network'] as String? ?? '',
  protocols:
      (json['protocols'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  sources:
      (json['sources'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  action: json['action'] as String? ?? 'direct',
  exitId: (json['exitId'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PanelRuleToJson(_PanelRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'enabled': instance.enabled,
      'clientIds': instance.clientIds,
      'lineIds': instance.lineIds,
      'domains': instance.domains,
      'ips': instance.ips,
      'network': instance.network,
      'protocols': instance.protocols,
      'sources': instance.sources,
      'action': instance.action,
      'exitId': instance.exitId,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

_PanelRuleInput _$PanelRuleInputFromJson(
  Map<String, dynamic> json,
) => _PanelRuleInput(
  name: json['name'] as String? ?? '',
  enabled: json['enabled'] as bool? ?? true,
  clientIds: (json['clientIds'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  lineIds: (json['lineIds'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
  domains:
      (json['domains'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  ips:
      (json['ips'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  network: json['network'] as String? ?? '',
  protocols:
      (json['protocols'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  sources:
      (json['sources'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  action: json['action'] as String? ?? 'direct',
  exitId: (json['exitId'] as num?)?.toInt(),
);

Map<String, dynamic> _$PanelRuleInputToJson(_PanelRuleInput instance) =>
    <String, dynamic>{
      'name': instance.name,
      'enabled': instance.enabled,
      'clientIds': instance.clientIds,
      'lineIds': instance.lineIds,
      'domains': instance.domains,
      'ips': instance.ips,
      'network': instance.network,
      'protocols': instance.protocols,
      'sources': instance.sources,
      'action': instance.action,
      'exitId': instance.exitId,
    };

_PanelRules _$PanelRulesFromJson(Map<String, dynamic> json) => _PanelRules(
  rules:
      (json['rules'] as List<dynamic>?)
          ?.map((e) => PanelRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  fallbackExitId: (json['fallbackExitId'] as num?)?.toInt(),
);

Map<String, dynamic> _$PanelRulesToJson(_PanelRules instance) =>
    <String, dynamic>{
      'rules': instance.rules,
      'fallbackExitId': instance.fallbackExitId,
    };

_PanelRemoteLine _$PanelRemoteLineFromJson(Map<String, dynamic> json) =>
    _PanelRemoteLine(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String? ?? '',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      summary: json['summary'] == null
          ? const PanelExitSummary()
          : PanelExitSummary.fromJson(json['summary'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PanelRemoteLineToJson(_PanelRemoteLine instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt?.toIso8601String(),
      'summary': instance.summary,
    };

_PanelSmtp _$PanelSmtpFromJson(Map<String, dynamic> json) => _PanelSmtp(
  host: json['host'] as String? ?? '',
  port: (json['port'] as num?)?.toInt() ?? 587,
  security: json['security'] as String? ?? 'starttls',
  username: json['username'] as String? ?? '',
  passwordSet: json['passwordSet'] as bool? ?? false,
  password: json['password'] as String? ?? '',
  from: json['from'] as String? ?? '',
  to: json['to'] as String? ?? '',
);

Map<String, dynamic> _$PanelSmtpToJson(_PanelSmtp instance) =>
    <String, dynamic>{
      'host': instance.host,
      'port': instance.port,
      'security': instance.security,
      'username': instance.username,
      'password': instance.password,
      'from': instance.from,
      'to': instance.to,
    };

_PanelReachConfig _$PanelReachConfigFromJson(Map<String, dynamic> json) =>
    _PanelReachConfig(
      enabled: json['enabled'] as bool? ?? false,
      intervalMinutes: (json['intervalMinutes'] as num?)?.toInt() ?? 30,
      confirmRounds: (json['confirmRounds'] as num?)?.toInt() ?? 2,
      smtp: json['smtp'] == null
          ? const PanelSmtp()
          : PanelSmtp.fromJson(json['smtp'] as Map<String, dynamic>),
      hostAlerts: json['hostAlerts'] as bool? ?? false,
    );

Map<String, dynamic> _$PanelReachConfigToJson(_PanelReachConfig instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'intervalMinutes': instance.intervalMinutes,
      'confirmRounds': instance.confirmRounds,
      'smtp': instance.smtp.toJson(),
      'hostAlerts': instance.hostAlerts,
    };

_PanelReachTarget _$PanelReachTargetFromJson(Map<String, dynamic> json) =>
    _PanelReachTarget(
      lineId: (json['lineId'] as num?)?.toInt() ?? 0,
      lineName: json['lineName'] as String? ?? '',
      protocol: json['protocol'] as String? ?? '',
      host: json['host'] as String? ?? '',
      port: (json['port'] as num?)?.toInt() ?? 0,
      ipOnly: json['ipOnly'] as bool? ?? false,
      verdict: json['verdict'] as String? ?? 'unknown',
      since: json['since'] == null
          ? null
          : DateTime.parse(json['since'] as String),
      lastResult: json['lastResult'] as String? ?? '',
      chinaReached: (json['chinaReached'] as num?)?.toInt() ?? 0,
      chinaAnswered: (json['chinaAnswered'] as num?)?.toInt() ?? 0,
      controlReached: (json['controlReached'] as num?)?.toInt() ?? 0,
      controlAnswered: (json['controlAnswered'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelReachTargetToJson(_PanelReachTarget instance) =>
    <String, dynamic>{
      'lineId': instance.lineId,
      'lineName': instance.lineName,
      'protocol': instance.protocol,
      'host': instance.host,
      'port': instance.port,
      'ipOnly': instance.ipOnly,
      'verdict': instance.verdict,
      'since': instance.since?.toIso8601String(),
      'lastResult': instance.lastResult,
      'chinaReached': instance.chinaReached,
      'chinaAnswered': instance.chinaAnswered,
      'controlReached': instance.controlReached,
      'controlAnswered': instance.controlAnswered,
    };

_PanelReachStatus _$PanelReachStatusFromJson(Map<String, dynamic> json) =>
    _PanelReachStatus(
      enabled: json['enabled'] as bool? ?? false,
      configured: json['configured'] as bool? ?? false,
      running: json['running'] as bool? ?? false,
      lastCheckAt: json['lastCheckAt'] == null
          ? null
          : DateTime.parse(json['lastCheckAt'] as String),
      nextCheckAt: json['nextCheckAt'] == null
          ? null
          : DateTime.parse(json['nextCheckAt'] as String),
      lastError: json['lastError'] as String? ?? '',
      lastErrorDetail: json['lastErrorDetail'] as String? ?? '',
      alertError: json['alertError'] as String? ?? '',
      targets:
          (json['targets'] as List<dynamic>?)
              ?.map((e) => PanelReachTarget.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PanelReachStatusToJson(_PanelReachStatus instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'configured': instance.configured,
      'running': instance.running,
      'lastCheckAt': instance.lastCheckAt?.toIso8601String(),
      'nextCheckAt': instance.nextCheckAt?.toIso8601String(),
      'lastError': instance.lastError,
      'lastErrorDetail': instance.lastErrorDetail,
      'alertError': instance.alertError,
      'targets': instance.targets,
    };

_PanelTestEmail _$PanelTestEmailFromJson(Map<String, dynamic> json) =>
    _PanelTestEmail(
      sent: json['sent'] as bool? ?? false,
      error: json['error'] as String? ?? '',
    );

Map<String, dynamic> _$PanelTestEmailToJson(_PanelTestEmail instance) =>
    <String, dynamic>{'sent': instance.sent, 'error': instance.error};

_PanelAttackKindCount _$PanelAttackKindCountFromJson(
  Map<String, dynamic> json,
) => _PanelAttackKindCount(
  kind: json['kind'] as String? ?? '',
  hits: (json['hits'] as num?)?.toInt() ?? 0,
  sources: (json['sources'] as num?)?.toInt() ?? 0,
  firstAt: json['firstAt'] == null
      ? null
      : DateTime.parse(json['firstAt'] as String),
  lastAt: json['lastAt'] == null
      ? null
      : DateTime.parse(json['lastAt'] as String),
);

Map<String, dynamic> _$PanelAttackKindCountToJson(
  _PanelAttackKindCount instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'hits': instance.hits,
  'sources': instance.sources,
  'firstAt': instance.firstAt?.toIso8601String(),
  'lastAt': instance.lastAt?.toIso8601String(),
};

_PanelAttackCountry _$PanelAttackCountryFromJson(Map<String, dynamic> json) =>
    _PanelAttackCountry(
      country: json['country'] as String? ?? '',
      sources: (json['sources'] as num?)?.toInt() ?? 0,
      hits: (json['hits'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelAttackCountryToJson(_PanelAttackCountry instance) =>
    <String, dynamic>{
      'country': instance.country,
      'sources': instance.sources,
      'hits': instance.hits,
    };

_PanelAttackNetwork _$PanelAttackNetworkFromJson(Map<String, dynamic> json) =>
    _PanelAttackNetwork(
      network: json['network'] as String? ?? '',
      country: json['country'] as String? ?? '',
      abuseEmail: json['abuseEmail'] as String? ?? '',
      sources: (json['sources'] as num?)?.toInt() ?? 0,
      hits: (json['hits'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelAttackNetworkToJson(_PanelAttackNetwork instance) =>
    <String, dynamic>{
      'network': instance.network,
      'country': instance.country,
      'abuseEmail': instance.abuseEmail,
      'sources': instance.sources,
      'hits': instance.hits,
    };

_PanelAttackDay _$PanelAttackDayFromJson(Map<String, dynamic> json) =>
    _PanelAttackDay(
      day: json['day'] as String? ?? '',
      hits:
          (json['hits'] as Map<String, dynamic>?)?.map(
            (k, e) => MapEntry(k, (e as num).toInt()),
          ) ??
          const {},
    );

Map<String, dynamic> _$PanelAttackDayToJson(_PanelAttackDay instance) =>
    <String, dynamic>{'day': instance.day, 'hits': instance.hits};

_PanelAttackLookup _$PanelAttackLookupFromJson(Map<String, dynamic> json) =>
    _PanelAttackLookup(
      enabled: json['enabled'] as bool? ?? false,
      lookedUp: (json['lookedUp'] as num?)?.toInt() ?? 0,
      pending: (json['pending'] as num?)?.toInt() ?? 0,
      error: json['error'] as String? ?? '',
      pausedUntil: json['pausedUntil'] == null
          ? null
          : DateTime.parse(json['pausedUntil'] as String),
    );

Map<String, dynamic> _$PanelAttackLookupToJson(_PanelAttackLookup instance) =>
    <String, dynamic>{
      'enabled': instance.enabled,
      'lookedUp': instance.lookedUp,
      'pending': instance.pending,
      'error': instance.error,
      'pausedUntil': instance.pausedUntil?.toIso8601String(),
    };

_PanelAttackSummary _$PanelAttackSummaryFromJson(
  Map<String, dynamic> json,
) => _PanelAttackSummary(
  sources: (json['sources'] as num?)?.toInt() ?? 0,
  hits: (json['hits'] as num?)?.toInt() ?? 0,
  retentionDays: (json['retentionDays'] as num?)?.toInt() ?? 30,
  kinds:
      (json['kinds'] as List<dynamic>?)
          ?.map((e) => PanelAttackKindCount.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  countries:
      (json['countries'] as List<dynamic>?)
          ?.map((e) => PanelAttackCountry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  networks:
      (json['networks'] as List<dynamic>?)
          ?.map((e) => PanelAttackNetwork.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  daily:
      (json['daily'] as List<dynamic>?)
          ?.map((e) => PanelAttackDay.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  lookup: json['lookup'] == null
      ? const PanelAttackLookup()
      : PanelAttackLookup.fromJson(json['lookup'] as Map<String, dynamic>),
  sshLog: json['sshLog'] as String? ?? '',
);

Map<String, dynamic> _$PanelAttackSummaryToJson(_PanelAttackSummary instance) =>
    <String, dynamic>{
      'sources': instance.sources,
      'hits': instance.hits,
      'retentionDays': instance.retentionDays,
      'kinds': instance.kinds,
      'countries': instance.countries,
      'networks': instance.networks,
      'daily': instance.daily,
      'lookup': instance.lookup,
      'sshLog': instance.sshLog,
    };

_PanelAttacker _$PanelAttackerFromJson(Map<String, dynamic> json) =>
    _PanelAttacker(
      ip: json['ip'] as String,
      firstAt: json['firstAt'] == null
          ? null
          : DateTime.parse(json['firstAt'] as String),
      lastAt: json['lastAt'] == null
          ? null
          : DateTime.parse(json['lastAt'] as String),
      hits: (json['hits'] as num?)?.toInt() ?? 0,
      kinds:
          (json['kinds'] as List<dynamic>?)
              ?.map(
                (e) => PanelAttackKindCount.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      lookedUp: json['lookedUp'] as bool? ?? false,
      lookupError: json['lookupError'] as String? ?? '',
      country: json['country'] as String? ?? '',
      network: json['network'] as String? ?? '',
      netRange: json['netRange'] as String? ?? '',
      abuseEmail: json['abuseEmail'] as String? ?? '',
      registry: json['registry'] as String? ?? '',
    );

Map<String, dynamic> _$PanelAttackerToJson(_PanelAttacker instance) =>
    <String, dynamic>{
      'ip': instance.ip,
      'firstAt': instance.firstAt?.toIso8601String(),
      'lastAt': instance.lastAt?.toIso8601String(),
      'hits': instance.hits,
      'kinds': instance.kinds,
      'lookedUp': instance.lookedUp,
      'lookupError': instance.lookupError,
      'country': instance.country,
      'network': instance.network,
      'netRange': instance.netRange,
      'abuseEmail': instance.abuseEmail,
      'registry': instance.registry,
    };

_PanelAttackers _$PanelAttackersFromJson(Map<String, dynamic> json) =>
    _PanelAttackers(
      attackers:
          (json['attackers'] as List<dynamic>?)
              ?.map((e) => PanelAttacker.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelAttackersToJson(_PanelAttackers instance) =>
    <String, dynamic>{'attackers': instance.attackers, 'total': instance.total};

_PanelAttackReport _$PanelAttackReportFromJson(Map<String, dynamic> json) =>
    _PanelAttackReport(
      ip: json['ip'] as String? ?? '',
      to: json['to'] as String? ?? '',
      network: json['network'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      body: json['body'] as String? ?? '',
    );

Map<String, dynamic> _$PanelAttackReportToJson(_PanelAttackReport instance) =>
    <String, dynamic>{
      'ip': instance.ip,
      'to': instance.to,
      'network': instance.network,
      'subject': instance.subject,
      'body': instance.body,
    };

_PanelAuditEntry _$PanelAuditEntryFromJson(Map<String, dynamic> json) =>
    _PanelAuditEntry(
      id: (json['id'] as num).toInt(),
      at: json['at'] == null ? null : DateTime.parse(json['at'] as String),
      action: json['action'] as String? ?? '',
      target: json['target'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      remoteIp: json['remoteIp'] as String? ?? '',
      actor: json['actor'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 1,
      lastAt: json['lastAt'] == null
          ? null
          : DateTime.parse(json['lastAt'] as String),
    );

Map<String, dynamic> _$PanelAuditEntryToJson(_PanelAuditEntry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'at': instance.at?.toIso8601String(),
      'action': instance.action,
      'target': instance.target,
      'detail': instance.detail,
      'remoteIp': instance.remoteIp,
      'actor': instance.actor,
      'count': instance.count,
      'lastAt': instance.lastAt?.toIso8601String(),
    };

_PanelTrafficPolicy _$PanelTrafficPolicyFromJson(Map<String, dynamic> json) =>
    _PanelTrafficPolicy(
      blockChina: json['blockChina'] as bool? ?? true,
      blockBitTorrent: json['blockBitTorrent'] as bool? ?? true,
      blockIPv6: json['blockIPv6'] as bool? ?? true,
      ipv4Only: json['ipv4Only'] as bool? ?? true,
      dnsServers:
          (json['dnsServers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      defaultDnsServers:
          (json['defaultDnsServers'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PanelTrafficPolicyToJson(_PanelTrafficPolicy instance) =>
    <String, dynamic>{
      'blockChina': instance.blockChina,
      'blockBitTorrent': instance.blockBitTorrent,
      'blockIPv6': instance.blockIPv6,
      'ipv4Only': instance.ipv4Only,
      'dnsServers': instance.dnsServers,
    };

_PanelConnectionPolicy _$PanelConnectionPolicyFromJson(
  Map<String, dynamic> json,
) => _PanelConnectionPolicy(
  connIdle: (json['connIdle'] as num?)?.toInt() ?? 0,
  handshake: (json['handshake'] as num?)?.toInt() ?? 0,
  defaultConnIdle: (json['defaultConnIdle'] as num?)?.toInt() ?? 180,
  defaultHandshake: (json['defaultHandshake'] as num?)?.toInt() ?? 4,
);

Map<String, dynamic> _$PanelConnectionPolicyToJson(
  _PanelConnectionPolicy instance,
) => <String, dynamic>{
  'connIdle': instance.connIdle,
  'handshake': instance.handshake,
};

_PanelAppOpen _$PanelAppOpenFromJson(Map<String, dynamic> json) =>
    _PanelAppOpen(
      kind: json['kind'] as String? ?? '',
      command: json['command'] as String? ?? '',
      port: (json['port'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$PanelAppOpenToJson(_PanelAppOpen instance) =>
    <String, dynamic>{
      'kind': instance.kind,
      'command': instance.command,
      'port': instance.port,
    };

_PanelAppCopy _$PanelAppCopyFromJson(Map<String, dynamic> json) =>
    _PanelAppCopy(
      account: json['account'] as String? ?? '',
      version: json['version'] as String? ?? '',
    );

Map<String, dynamic> _$PanelAppCopyToJson(_PanelAppCopy instance) =>
    <String, dynamic>{'account': instance.account, 'version': instance.version};

_PanelApp _$PanelAppFromJson(Map<String, dynamic> json) => _PanelApp(
  id: json['id'] as String,
  category: json['category'] as String? ?? '',
  open: json['open'] == null
      ? null
      : PanelAppOpen.fromJson(json['open'] as Map<String, dynamic>),
  ports:
      (json['ports'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
  service: json['service'] as bool? ?? false,
  installed: json['installed'] as bool? ?? false,
  version: json['version'] as String? ?? '',
  status: json['status'] as String? ?? '',
  others:
      (json['others'] as List<dynamic>?)
          ?.map((e) => PanelAppCopy.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$PanelAppToJson(_PanelApp instance) => <String, dynamic>{
  'id': instance.id,
  'category': instance.category,
  'open': instance.open,
  'ports': instance.ports,
  'service': instance.service,
  'installed': instance.installed,
  'version': instance.version,
  'status': instance.status,
  'others': instance.others,
};

_PanelAppJob _$PanelAppJobFromJson(Map<String, dynamic> json) => _PanelAppJob(
  app: json['app'] as String? ?? '',
  action: json['action'] as String? ?? '',
  target: json['target'] as String? ?? '',
  state: json['state'] as String? ?? 'running',
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  endedAt: json['endedAt'] == null
      ? null
      : DateTime.parse(json['endedAt'] as String),
  error: json['error'] as String? ?? '',
  log:
      (json['log'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
);

Map<String, dynamic> _$PanelAppJobToJson(_PanelAppJob instance) =>
    <String, dynamic>{
      'app': instance.app,
      'action': instance.action,
      'target': instance.target,
      'state': instance.state,
      'startedAt': instance.startedAt?.toIso8601String(),
      'endedAt': instance.endedAt?.toIso8601String(),
      'error': instance.error,
      'log': instance.log,
    };

_PanelApps _$PanelAppsFromJson(Map<String, dynamic> json) => _PanelApps(
  supported: json['supported'] as bool? ?? false,
  reason: json['reason'] as String? ?? '',
  apps:
      (json['apps'] as List<dynamic>?)
          ?.map((e) => PanelApp.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  job: json['job'] == null
      ? null
      : PanelAppJob.fromJson(json['job'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PanelAppsToJson(_PanelApps instance) =>
    <String, dynamic>{
      'supported': instance.supported,
      'reason': instance.reason,
      'apps': instance.apps,
      'job': instance.job,
    };

_PanelHermesGateway _$PanelHermesGatewayFromJson(Map<String, dynamic> json) =>
    _PanelHermesGateway(
      unit: json['unit'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
      since: json['since'] == null
          ? null
          : DateTime.parse(json['since'] as String),
    );

Map<String, dynamic> _$PanelHermesGatewayToJson(_PanelHermesGateway instance) =>
    <String, dynamic>{
      'unit': instance.unit,
      'description': instance.description,
      'status': instance.status,
      'enabled': instance.enabled,
      'since': instance.since?.toIso8601String(),
    };

_PanelHermesAgent _$PanelHermesAgentFromJson(Map<String, dynamic> json) =>
    _PanelHermesAgent(
      account: json['account'] as String? ?? '',
      home: json['home'] as String? ?? '',
      version: json['version'] as String? ?? '',
      model: json['model'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      paused: json['paused'] as bool? ?? false,
      pauseReason: json['pauseReason'] as String? ?? '',
      pausedAt: json['pausedAt'] == null
          ? null
          : DateTime.parse(json['pausedAt'] as String),
      soul: json['soul'] as bool? ?? false,
      gateways:
          (json['gateways'] as List<dynamic>?)
              ?.map(
                (e) => PanelHermesGateway.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$PanelHermesAgentToJson(_PanelHermesAgent instance) =>
    <String, dynamic>{
      'account': instance.account,
      'home': instance.home,
      'version': instance.version,
      'model': instance.model,
      'provider': instance.provider,
      'paused': instance.paused,
      'pauseReason': instance.pauseReason,
      'pausedAt': instance.pausedAt?.toIso8601String(),
      'soul': instance.soul,
      'gateways': instance.gateways,
    };

_PanelHermes _$PanelHermesFromJson(Map<String, dynamic> json) => _PanelHermes(
  supported: json['supported'] as bool? ?? false,
  reason: json['reason'] as String? ?? '',
  agents:
      (json['agents'] as List<dynamic>?)
          ?.map((e) => PanelHermesAgent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  job: json['job'] == null
      ? null
      : PanelAppJob.fromJson(json['job'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PanelHermesToJson(_PanelHermes instance) =>
    <String, dynamic>{
      'supported': instance.supported,
      'reason': instance.reason,
      'agents': instance.agents,
      'job': instance.job,
    };

_PanelHermesSoul _$PanelHermesSoulFromJson(Map<String, dynamic> json) =>
    _PanelHermesSoul(
      text: json['text'] as String? ?? '',
      exists: json['exists'] as bool? ?? false,
    );

Map<String, dynamic> _$PanelHermesSoulToJson(_PanelHermesSoul instance) =>
    <String, dynamic>{'text': instance.text, 'exists': instance.exists};
