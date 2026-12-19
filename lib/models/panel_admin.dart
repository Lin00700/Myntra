import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/panel_admin.freezed.dart';
part 'generated/panel_admin.g.dart';

@freezed
abstract class PanelExitWireGuard with _$PanelExitWireGuard {
  const factory PanelExitWireGuard({
    @Default([]) List<String> addresses,
    @Default('') String peerPublicKey,
    @Default(false) bool preSharedKey,
    @Default([]) List<int> reserved,
    @Default(0) int mtu,
    @Default(0) int keepAlive,
    @Default('') String endpointName,
  }) = _PanelExitWireGuard;

  factory PanelExitWireGuard.fromJson(Map<String, Object?> json) =>
      _$PanelExitWireGuardFromJson(json);
}

@freezed
abstract class PanelExitFreedom with _$PanelExitFreedom {
  const factory PanelExitFreedom({
    @Default('') String sendThrough,
    @Default('') String interface,
    @Default('') String domainStrategy,
  }) = _PanelExitFreedom;

  factory PanelExitFreedom.fromJson(Map<String, Object?> json) =>
      _$PanelExitFreedomFromJson(json);
}

@freezed
abstract class PanelExitSummary with _$PanelExitSummary {
  const factory PanelExitSummary({
    @Default('') String protocol,
    @Default('') String host,
    @Default(0) int port,
    @Default('') String network,
    @Default('') String security,
    @Default('') String serverName,
    @Default('') String flow,
    @Default('') String method,
    @Default(false) bool auth,
    @Default(false) bool obfs,
    @Default(false) bool pinned,
    @Default(false) bool plaintext,
    @Default(false) bool udp,
    PanelExitWireGuard? wireguard,
    PanelExitFreedom? freedom,
  }) = _PanelExitSummary;

  factory PanelExitSummary.fromJson(Map<String, Object?> json) =>
      _$PanelExitSummaryFromJson(json);
}

/// 0, false and "" leave the option to Xray and the system.
@freezed
abstract class PanelSockopt with _$PanelSockopt {
  const factory PanelSockopt({
    @Default(false) bool tcpFastOpen,
    @Default(0) int keepAliveIdle,
    @Default(0) int keepAliveInterval,
    @Default('') String congestion,
  }) = _PanelSockopt;

  factory PanelSockopt.fromJson(Map<String, Object?> json) =>
      _$PanelSockoptFromJson(json);
}

const panelCongestions = ['bbr', 'cubic', 'reno'];

const panelFreedomDomainStrategies = [
  'AsIs',
  'UseIP',
  'UseIPv4',
  'UseIPv6',
  'UseIPv4v6',
  'UseIPv6v4',
  'ForceIP',
  'ForceIPv4',
  'ForceIPv6',
  'ForceIPv4v6',
  'ForceIPv6v4',
];

/// Another proxy server lines leave through; [nextId] is the hop after it,
/// null to leave from there.
@freezed
abstract class PanelExit with _$PanelExit {
  const factory PanelExit({
    required int id,
    @Default('') String name,
    @Default('') String region,
    int? nextId,
    DateTime? createdAt,
    @Default(PanelExitSummary()) PanelExitSummary summary,
    @Default(PanelSockopt()) PanelSockopt sockopt,
  }) = _PanelExit;

  factory PanelExit.fromJson(Map<String, Object?> json) =>
      _$PanelExitFromJson(json);
}

@freezed
abstract class PanelExitPreview with _$PanelExitPreview {
  const factory PanelExitPreview({
    @Default('') String name,
    @Default(PanelExitSummary()) PanelExitSummary summary,
  }) = _PanelExitPreview;

  factory PanelExitPreview.fromJson(Map<String, Object?> json) =>
      _$PanelExitPreviewFromJson(json);
}

/// [privateKey] "" keeps the stored key on update; [preSharedKey] null keeps
/// it and "" removes it.
@freezed
abstract class PanelWireGuardInput with _$PanelWireGuardInput {
  const factory PanelWireGuardInput({
    @Default('') String privateKey,
    @JsonKey(includeIfNull: false) String? preSharedKey,
    @Default([]) List<String> addresses,
    @Default('') String peerPublicKey,
    @Default('') String endpoint,
    @Default([]) List<int> reserved,
    @Default(0) int mtu,
    @Default(0) int keepAlive,
  }) = _PanelWireGuardInput;

  factory PanelWireGuardInput.fromJson(Map<String, Object?> json) =>
      _$PanelWireGuardInputFromJson(json);
}

/// At most one of [link], [wireguard] and [freedom]; on update none keeps the
/// exit's parameters, and [sockopt] null keeps the stored options.
@freezed
abstract class PanelExitInput with _$PanelExitInput {
  @JsonSerializable(explicitToJson: true)
  const factory PanelExitInput({
    @Default('') String name,
    @Default('') String region,
    @JsonKey(includeIfNull: false) String? link,
    @JsonKey(includeIfNull: false) PanelWireGuardInput? wireguard,
    @JsonKey(includeIfNull: false) PanelExitFreedom? freedom,
    @JsonKey(includeIfNull: false) PanelSockopt? sockopt,
  }) = _PanelExitInput;

  factory PanelExitInput.fromJson(Map<String, Object?> json) =>
      _$PanelExitInputFromJson(json);
}

@freezed
abstract class PanelLineRoute with _$PanelLineRoute {
  const factory PanelLineRoute({required int id, int? exitId}) =
      _PanelLineRoute;

  factory PanelLineRoute.fromJson(Map<String, Object?> json) =>
      _$PanelLineRouteFromJson(json);
}

@freezed
abstract class PanelExitRoute with _$PanelExitRoute {
  const factory PanelExitRoute({required int id, int? nextId}) =
      _PanelExitRoute;

  factory PanelExitRoute.fromJson(Map<String, Object?> json) =>
      _$PanelExitRouteFromJson(json);
}

/// Where each line and exit hands its traffic; a PUT lists only the items it
/// changes, null meaning straight out.
@freezed
abstract class PanelRouting with _$PanelRouting {
  @JsonSerializable(explicitToJson: true)
  const factory PanelRouting({
    @Default([]) List<PanelLineRoute> lines,
    @Default([]) List<PanelExitRoute> exits,
  }) = _PanelRouting;

  factory PanelRouting.fromJson(Map<String, Object?> json) =>
      _$PanelRoutingFromJson(json);
}

/// [unmeasured] is `udp`, `inner` or `local` for an exit the panel does not
/// time.
@freezed
abstract class PanelExitLatency with _$PanelExitLatency {
  const factory PanelExitLatency({
    required int id,
    double? rttMs,
    DateTime? measuredAt,
    @Default('') String unmeasured,
    @Default('') String error,
  }) = _PanelExitLatency;

  factory PanelExitLatency.fromJson(Map<String, Object?> json) =>
      _$PanelExitLatencyFromJson(json);
}

@freezed
abstract class PanelExitLatencies with _$PanelExitLatencies {
  const factory PanelExitLatencies({
    @Default(false) bool refreshing,
    @Default([]) List<PanelExitLatency> exits,
  }) = _PanelExitLatencies;

  factory PanelExitLatencies.fromJson(Map<String, Object?> json) =>
      _$PanelExitLatenciesFromJson(json);
}

const panelRuleProtocols = ['http', 'tls', 'quic', 'bittorrent'];

/// [clientIds] and [lineIds] null match everyone; an empty list matches no
/// one, left when every visitor or line it named was deleted. [action] is
/// `direct`, `block` or `exit`.
@freezed
abstract class PanelRule with _$PanelRule {
  const factory PanelRule({
    required int id,
    @Default('') String name,
    @Default(true) bool enabled,
    List<int>? clientIds,
    List<int>? lineIds,
    @Default([]) List<String> domains,
    @Default([]) List<String> ips,
    @Default('') String network,
    @Default([]) List<String> protocols,
    @Default([]) List<String> sources,
    @Default('direct') String action,
    int? exitId,
    DateTime? createdAt,
  }) = _PanelRule;

  factory PanelRule.fromJson(Map<String, Object?> json) =>
      _$PanelRuleFromJson(json);
}

extension PanelRuleExt on PanelRule {
  PanelRuleInput toInput() => PanelRuleInput(
    name: name,
    enabled: enabled,
    clientIds: clientIds,
    lineIds: lineIds,
    domains: domains,
    ips: ips,
    network: network,
    protocols: protocols,
    sources: sources,
    action: action,
    exitId: exitId,
  );
}

@freezed
abstract class PanelRuleInput with _$PanelRuleInput {
  const factory PanelRuleInput({
    @Default('') String name,
    @Default(true) bool enabled,
    List<int>? clientIds,
    List<int>? lineIds,
    @Default([]) List<String> domains,
    @Default([]) List<String> ips,
    @Default('') String network,
    @Default([]) List<String> protocols,
    @Default([]) List<String> sources,
    @Default('direct') String action,
    int? exitId,
  }) = _PanelRuleInput;

  factory PanelRuleInput.fromJson(Map<String, Object?> json) =>
      _$PanelRuleInputFromJson(json);
}

@freezed
abstract class PanelRules with _$PanelRules {
  const factory PanelRules({
    @Default([]) List<PanelRule> rules,
    int? fallbackExitId,
  }) = _PanelRules;

  factory PanelRules.fromJson(Map<String, Object?> json) =>
      _$PanelRulesFromJson(json);
}

@freezed
abstract class PanelRemoteLine with _$PanelRemoteLine {
  const factory PanelRemoteLine({
    required int id,
    @Default('') String name,
    DateTime? createdAt,
    @Default(PanelExitSummary()) PanelExitSummary summary,
  }) = _PanelRemoteLine;

  factory PanelRemoteLine.fromJson(Map<String, Object?> json) =>
      _$PanelRemoteLineFromJson(json);
}

const panelSmtpSecurities = ['starttls', 'tls', 'none'];

/// [password] is write-only and empty keeps the stored one; [passwordSet]
/// only comes back.
@freezed
abstract class PanelSmtp with _$PanelSmtp {
  const factory PanelSmtp({
    @Default('') String host,
    @Default(587) int port,
    @Default('starttls') String security,
    @Default('') String username,
    @JsonKey(includeToJson: false) @Default(false) bool passwordSet,
    @Default('') String password,
    @Default('') String from,
    @Default('') String to,
  }) = _PanelSmtp;

  factory PanelSmtp.fromJson(Map<String, Object?> json) =>
      _$PanelSmtpFromJson(json);
}

@freezed
abstract class PanelReachConfig with _$PanelReachConfig {
  @JsonSerializable(explicitToJson: true)
  const factory PanelReachConfig({
    @Default(false) bool enabled,
    @Default(30) int intervalMinutes,
    @Default(2) int confirmRounds,
    @Default(PanelSmtp()) PanelSmtp smtp,

    /// Mails when disk or memory runs low, whether or not [enabled].
    @Default(false) bool hostAlerts,
  }) = _PanelReachConfig;

  factory PanelReachConfig.fromJson(Map<String, Object?> json) =>
      _$PanelReachConfigFromJson(json);
}

/// [verdict] and [lastResult] are `ok`, `port_blocked`, `ip_blocked`, `down`
/// or `unknown`; [lastResult] is "" before the line's first round.
@freezed
abstract class PanelReachTarget with _$PanelReachTarget {
  const factory PanelReachTarget({
    @Default(0) int lineId,
    @Default('') String lineName,
    @Default('') String protocol,
    @Default('') String host,
    @Default(0) int port,
    @Default(false) bool ipOnly,
    @Default('unknown') String verdict,
    DateTime? since,
    @Default('') String lastResult,
    @Default(0) int chinaReached,
    @Default(0) int chinaAnswered,
    @Default(0) int controlReached,
    @Default(0) int controlAnswered,
  }) = _PanelReachTarget;

  factory PanelReachTarget.fromJson(Map<String, Object?> json) =>
      _$PanelReachTargetFromJson(json);
}

/// [configured] is false while an enabled line has no address to test;
/// [lastError] is "", `rate_limited`, `too_many_lines` or `probe_failed`.
@freezed
abstract class PanelReachStatus with _$PanelReachStatus {
  const factory PanelReachStatus({
    @Default(false) bool enabled,
    @Default(false) bool configured,
    @Default(false) bool running,
    DateTime? lastCheckAt,
    DateTime? nextCheckAt,
    @Default('') String lastError,
    @Default('') String lastErrorDetail,
    @Default('') String alertError,
    @Default([]) List<PanelReachTarget> targets,
  }) = _PanelReachStatus;

  factory PanelReachStatus.fromJson(Map<String, Object?> json) =>
      _$PanelReachStatusFromJson(json);
}

@freezed
abstract class PanelTestEmail with _$PanelTestEmail {
  const factory PanelTestEmail({
    @Default(false) bool sent,
    @Default('') String error,
  }) = _PanelTestEmail;

  factory PanelTestEmail.fromJson(Map<String, Object?> json) =>
      _$PanelTestEmailFromJson(json);
}

const panelAttackKinds = [
  'ssh_login',
  'ssh_invalid_user',
  'ssh_scan',
  'line_probe',
  'line_bad_auth',
];

@freezed
abstract class PanelAttackKindCount with _$PanelAttackKindCount {
  const factory PanelAttackKindCount({
    @Default('') String kind,
    @Default(0) int hits,
    @Default(0) int sources,
    DateTime? firstAt,
    DateTime? lastAt,
  }) = _PanelAttackKindCount;

  factory PanelAttackKindCount.fromJson(Map<String, Object?> json) =>
      _$PanelAttackKindCountFromJson(json);
}

@freezed
abstract class PanelAttackCountry with _$PanelAttackCountry {
  const factory PanelAttackCountry({
    @Default('') String country,
    @Default(0) int sources,
    @Default(0) int hits,
  }) = _PanelAttackCountry;

  factory PanelAttackCountry.fromJson(Map<String, Object?> json) =>
      _$PanelAttackCountryFromJson(json);
}

@freezed
abstract class PanelAttackNetwork with _$PanelAttackNetwork {
  const factory PanelAttackNetwork({
    @Default('') String network,
    @Default('') String country,
    @Default('') String abuseEmail,
    @Default(0) int sources,
    @Default(0) int hits,
  }) = _PanelAttackNetwork;

  factory PanelAttackNetwork.fromJson(Map<String, Object?> json) =>
      _$PanelAttackNetworkFromJson(json);
}

@freezed
abstract class PanelAttackDay with _$PanelAttackDay {
  const factory PanelAttackDay({
    @Default('') String day,
    @Default({}) Map<String, int> hits,
  }) = _PanelAttackDay;

  factory PanelAttackDay.fromJson(Map<String, Object?> json) =>
      _$PanelAttackDayFromJson(json);
}

@freezed
abstract class PanelAttackLookup with _$PanelAttackLookup {
  const factory PanelAttackLookup({
    @Default(false) bool enabled,
    @Default(0) int lookedUp,
    @Default(0) int pending,
    @Default('') String error,
    DateTime? pausedUntil,
  }) = _PanelAttackLookup;

  factory PanelAttackLookup.fromJson(Map<String, Object?> json) =>
      _$PanelAttackLookupFromJson(json);
}

/// [sshLog] is `starting`, `ok`, `unavailable` or `error`.
@freezed
abstract class PanelAttackSummary with _$PanelAttackSummary {
  const factory PanelAttackSummary({
    @Default(0) int sources,
    @Default(0) int hits,
    @Default(30) int retentionDays,
    @Default([]) List<PanelAttackKindCount> kinds,
    @Default([]) List<PanelAttackCountry> countries,
    @Default([]) List<PanelAttackNetwork> networks,
    @Default([]) List<PanelAttackDay> daily,
    @Default(PanelAttackLookup()) PanelAttackLookup lookup,
    @Default('') String sshLog,
  }) = _PanelAttackSummary;

  factory PanelAttackSummary.fromJson(Map<String, Object?> json) =>
      _$PanelAttackSummaryFromJson(json);
}

/// [country] is where the address is registered, not where the machine is.
@freezed
abstract class PanelAttacker with _$PanelAttacker {
  const factory PanelAttacker({
    required String ip,
    DateTime? firstAt,
    DateTime? lastAt,
    @Default(0) int hits,
    @Default([]) List<PanelAttackKindCount> kinds,
    @Default(false) bool lookedUp,
    @Default('') String lookupError,
    @Default('') String country,
    @Default('') String network,
    @Default('') String netRange,
    @Default('') String abuseEmail,
    @Default('') String registry,
  }) = _PanelAttacker;

  factory PanelAttacker.fromJson(Map<String, Object?> json) =>
      _$PanelAttackerFromJson(json);
}

@freezed
abstract class PanelAttackers with _$PanelAttackers {
  const factory PanelAttackers({
    @Default([]) List<PanelAttacker> attackers,
    @Default(0) int total,
  }) = _PanelAttackers;

  factory PanelAttackers.fromJson(Map<String, Object?> json) =>
      _$PanelAttackersFromJson(json);
}

/// A draft abuse report in English; [to] is "" when no address was found.
@freezed
abstract class PanelAttackReport with _$PanelAttackReport {
  const factory PanelAttackReport({
    @Default('') String ip,
    @Default('') String to,
    @Default('') String network,
    @Default('') String subject,
    @Default('') String body,
  }) = _PanelAttackReport;

  factory PanelAttackReport.fromJson(Map<String, Object?> json) =>
      _$PanelAttackReportFromJson(json);
}

/// [actor] is "" for the panel's admin, `key:NAME` for a login key's session
/// and `token:NAME` for an API token. The panel keeps identical entries within
/// an hour as one: [count] times, the first [at] and the last [lastAt].
@freezed
abstract class PanelAuditEntry with _$PanelAuditEntry {
  const factory PanelAuditEntry({
    required int id,
    DateTime? at,
    @Default('') String action,
    @Default('') String target,
    @Default('') String detail,
    @Default('') String remoteIp,
    @Default('') String actor,
    @Default(1) int count,
    DateTime? lastAt,
  }) = _PanelAuditEntry;

  factory PanelAuditEntry.fromJson(Map<String, Object?> json) =>
      _$PanelAuditEntryFromJson(json);
}

@freezed
abstract class PanelTrafficPolicy with _$PanelTrafficPolicy {
  const factory PanelTrafficPolicy({
    @Default(true) bool blockChina,
    @Default(true) bool blockBitTorrent,
    @Default(true) bool blockIPv6,
    @Default(true) bool ipv4Only,
    @Default([]) List<String> dnsServers,
    @JsonKey(includeToJson: false) @Default([]) List<String> defaultDnsServers,
  }) = _PanelTrafficPolicy;

  factory PanelTrafficPolicy.fromJson(Map<String, Object?> json) =>
      _$PanelTrafficPolicyFromJson(json);
}

/// 0 takes the default beside it; the defaults only come back.
@freezed
abstract class PanelConnectionPolicy with _$PanelConnectionPolicy {
  const factory PanelConnectionPolicy({
    @Default(0) int connIdle,
    @Default(0) int handshake,
    @JsonKey(includeToJson: false) @Default(180) int defaultConnIdle,
    @JsonKey(includeToJson: false) @Default(4) int defaultHandshake,
  }) = _PanelConnectionPolicy;

  factory PanelConnectionPolicy.fromJson(Map<String, Object?> json) =>
      _$PanelConnectionPolicyFromJson(json);
}

const panelAppActions = ['install', 'remove', 'start', 'stop', 'restart'];

/// How the panel says an installed app can be used: `cli` runs [command] in
/// a terminal and `web` forwards [port] to a browser.
@freezed
abstract class PanelAppOpen with _$PanelAppOpen {
  const factory PanelAppOpen({
    @Default('') String kind,
    @Default('') String command,
    @Default(0) int port,
  }) = _PanelAppOpen;

  factory PanelAppOpen.fromJson(Map<String, Object?> json) =>
      _$PanelAppOpenFromJson(json);
}

/// Another account's own install, which the panel leaves alone.
@freezed
abstract class PanelAppCopy with _$PanelAppCopy {
  const factory PanelAppCopy({
    @Default('') String account,
    @Default('') String version,
  }) = _PanelAppCopy;

  factory PanelAppCopy.fromJson(Map<String, Object?> json) =>
      _$PanelAppCopyFromJson(json);
}

/// [status] is `running`, `stopped`, `failed`, or "" for a tool or an app
/// that is not installed.
@freezed
abstract class PanelApp with _$PanelApp {
  const factory PanelApp({
    required String id,
    @Default('') String category,
    PanelAppOpen? open,
    @Default([]) List<int> ports,
    @Default(false) bool service,
    @Default(false) bool installed,
    @Default('') String version,
    @Default('') String status,
    @Default([]) List<PanelAppCopy> others,
  }) = _PanelApp;

  factory PanelApp.fromJson(Map<String, Object?> json) =>
      _$PanelAppFromJson(json);
}

extension PanelAppExt on PanelApp {
  bool get onServer => installed || others.isNotEmpty;
}

/// [state] is `running`, `done` or `failed`.
@freezed
abstract class PanelAppJob with _$PanelAppJob {
  const factory PanelAppJob({
    @Default('') String app,
    @Default('') String action,
    @Default('') String target,
    @Default('running') String state,
    DateTime? startedAt,
    DateTime? endedAt,
    @Default('') String error,
    @Default([]) List<String> log,
  }) = _PanelAppJob;

  factory PanelAppJob.fromJson(Map<String, Object?> json) =>
      _$PanelAppJobFromJson(json);
}

extension PanelAppJobExt on PanelAppJob {
  bool get isRunning => state == 'running';
}

/// [reason], when unsupported, is `os`, `root`, `systemd` or `apt`.
@freezed
abstract class PanelApps with _$PanelApps {
  const factory PanelApps({
    @Default(false) bool supported,
    @Default('') String reason,
    @Default([]) List<PanelApp> apps,
    PanelAppJob? job,
  }) = _PanelApps;

  factory PanelApps.fromJson(Map<String, Object?> json) =>
      _$PanelAppsFromJson(json);
}

const panelHermesId = 'hermes-agent';
const panelGatewayActions = ['start', 'stop', 'restart'];

/// [status] is `running`, `stopped` or `failed`; no [since] while stopped.
@freezed
abstract class PanelHermesGateway with _$PanelHermesGateway {
  const factory PanelHermesGateway({
    @Default('') String unit,
    @Default('') String description,
    @Default('') String status,
    @Default(false) bool enabled,
    DateTime? since,
  }) = _PanelHermesGateway;

  factory PanelHermesGateway.fromJson(Map<String, Object?> json) =>
      _$PanelHermesGatewayFromJson(json);
}

@freezed
abstract class PanelHermesAgent with _$PanelHermesAgent {
  const factory PanelHermesAgent({
    @Default('') String account,
    @Default('') String home,
    @Default('') String version,
    @Default('') String model,
    @Default('') String provider,
    @Default(false) bool paused,
    @Default('') String pauseReason,
    DateTime? pausedAt,
    @Default(false) bool soul,
    @Default([]) List<PanelHermesGateway> gateways,
  }) = _PanelHermesAgent;

  factory PanelHermesAgent.fromJson(Map<String, Object?> json) =>
      _$PanelHermesAgentFromJson(json);
}

@freezed
abstract class PanelHermes with _$PanelHermes {
  const factory PanelHermes({
    @Default(false) bool supported,
    @Default('') String reason,
    @Default([]) List<PanelHermesAgent> agents,
    PanelAppJob? job,
  }) = _PanelHermes;

  factory PanelHermes.fromJson(Map<String, Object?> json) =>
      _$PanelHermesFromJson(json);
}

@freezed
abstract class PanelHermesSoul with _$PanelHermesSoul {
  const factory PanelHermesSoul({
    @Default('') String text,
    @Default(false) bool exists,
  }) = _PanelHermesSoul;

  factory PanelHermesSoul.fromJson(Map<String, Object?> json) =>
      _$PanelHermesSoulFromJson(json);
}
