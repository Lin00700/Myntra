import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/panel_admin.g.dart';

Duration? _noRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noRetry)
Future<PanelSettings> panelSettings(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).settings();

@Riverpod(retry: _noRetry)
Future<PanelTrafficPolicy> panelTrafficPolicy(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).trafficPolicy();

@Riverpod(retry: _noRetry)
Future<PanelConnectionPolicy> panelConnectionPolicy(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).connectionPolicy();

@Riverpod(retry: _noRetry)
Future<List<String>> panelEngineLogs(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).engineLogs();

@Riverpod(retry: _noRetry)
Future<String> panelSshPasswordLogin(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).sshPasswordLogin();

@Riverpod(retry: _noRetry)
Future<PanelShare> panelShare(Ref ref, String id, int visitorId) async =>
    (await ref.watch(panelApiProvider(id).future)).share(visitorId);

@Riverpod(retry: _noRetry)
Future<List<PanelRemoteLine>> panelRemoteLines(
  Ref ref,
  String id,
  int visitorId,
) async =>
    (await ref.watch(panelApiProvider(id).future)).remoteLines(visitorId);

@Riverpod(retry: _noRetry)
Future<List<PanelExit>> panelExits(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).exits();

@Riverpod(retry: _noRetry)
Future<PanelRouting> panelRouting(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).routing();

/// The panel's cached timings; it measures again in the background once they
/// are a minute old.
@Riverpod(retry: _noRetry)
Future<PanelExitLatencies> panelExitLatencies(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).exitLatencies();

@Riverpod(retry: _noRetry)
Future<PanelRules> panelRules(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).rules();

@Riverpod(retry: _noRetry)
Future<PanelReachConfig> panelReachConfig(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).reachConfig();

@Riverpod(retry: _noRetry)
Future<PanelReachStatus> panelReachStatus(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).reachStatus();

@Riverpod(retry: _noRetry)
Future<PanelAttackSummary> panelAttackSummary(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).attackSummary();

/// One page of attacking addresses, newest first; [kind] and [country] ""
/// for all of them.
@Riverpod(retry: _noRetry)
Future<PanelAttackers> panelAttackers(
  Ref ref,
  String id, {
  String kind = '',
  String country = '',
  int limit = 50,
  int offset = 0,
}) async => (await ref.watch(
  panelApiProvider(id).future,
)).attackers(kind: kind, country: country, limit: limit, offset: offset);

@Riverpod(retry: _noRetry)
Future<PanelAttackReport> panelAttackReport(
  Ref ref,
  String id,
  String ip,
) async => (await ref.watch(panelApiProvider(id).future)).attackReport(ip);

/// One page of the audit log, newest first, older than the entry [before].
@Riverpod(retry: _noRetry)
Future<List<PanelAuditEntry>> panelAudit(
  Ref ref,
  String id, {
  int limit = 50,
  int? before,
}) async => (await ref.watch(
  panelApiProvider(id).future,
)).audit(limit: limit, before: before);

@Riverpod(retry: _noRetry)
Future<PanelApps> panelApps(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).apps();

@Riverpod(retry: _noRetry)
Future<PanelHermes> panelHermes(Ref ref, String id) async =>
    (await ref.watch(panelApiProvider(id).future)).hermes();

@Riverpod(retry: _noRetry)
Future<PanelHermesSoul> panelHermesSoul(
  Ref ref,
  String id,
  String account,
) async => (await ref.watch(panelApiProvider(id).future)).hermesSoul(account);

@Riverpod(retry: _noRetry)
Future<List<String>> panelGatewayLog(
  Ref ref,
  String id,
  String account,
  String unit,
) async =>
    (await ref.watch(panelApiProvider(id).future)).gatewayLog(account, unit);

/// Every change a panel takes from Myntra, each followed by a reload of what
/// it touched, also when the panel saved it but Xray did not take it.
@Riverpod(keepAlive: true)
class PanelAdmin extends _$PanelAdmin {
  @override
  void build() {}

  Future<PanelApi> _api(String id) => ref.read(panelApiProvider(id).future);

  Future<T> _change<T>(
    String id,
    Future<T> Function(PanelApi api) change,
    void Function() reload,
  ) async {
    try {
      return await change(await _api(id));
    } finally {
      reload();
    }
  }

  void _linesChanged(String id) => ref
    ..invalidate(panelLineListProvider(id))
    ..invalidate(panelOverviewProvider(id))
    ..invalidate(panelRoutingProvider(id))
    ..invalidate(panelReachStatusProvider(id))
    ..invalidate(panelShareProvider);

  void _visitorsChanged(String id) => ref
    ..invalidate(panelVisitorsProvider(id))
    ..invalidate(panelOverviewProvider(id))
    ..invalidate(panelShareProvider);

  void _exitsChanged(String id) => ref
    ..invalidate(panelExitsProvider(id))
    ..invalidate(panelRoutingProvider(id))
    ..invalidate(panelLineListProvider(id))
    ..invalidate(panelExitLatenciesProvider(id));

  Future<PanelLineInput> draftLine(
    String id,
    String protocol, {
    String? region,
  }) async => (await _api(id)).draftLine(protocol, region: region);

  Future<PanelLineSaved> createLine(String id, PanelLineInput line) =>
      _change(id, (api) => api.createLine(line), () => _linesChanged(id));

  Future<PanelLineSaved> updateLine(
    String id,
    int lineId,
    PanelLineInput line,
  ) => _change(
    id,
    (api) => api.updateLine(lineId, line),
    () => _linesChanged(id),
  );

  Future<void> setLineEnabled(String id, int lineId, bool enabled) => _change(
    id,
    (api) => api.setLineEnabled(lineId, enabled),
    () => _linesChanged(id),
  );

  /// Visitors and rules drop the line from their lists.
  Future<void> deleteLine(String id, int lineId) =>
      _change(id, (api) => api.deleteLine(lineId), () {
        _linesChanged(id);
        _visitorsChanged(id);
        ref.invalidate(panelRulesProvider(id));
      });

  Future<PanelVisitor?> createVisitor(String id, PanelVisitorInput visitor) =>
      _change(
        id,
        (api) => api.createVisitor(visitor),
        () => _visitorsChanged(id),
      );

  Future<void> updateVisitor(
    String id,
    int visitorId,
    PanelVisitorInput visitor,
  ) => _change(
    id,
    (api) => api.updateVisitor(visitorId, visitor),
    () => _visitorsChanged(id),
  );

  /// Rules drop the visitor from their lists.
  Future<void> deleteVisitor(String id, int visitorId) =>
      _change(id, (api) => api.deleteVisitor(visitorId), () {
        _visitorsChanged(id);
        ref
          ..invalidate(panelRemoteLinesProvider(id, visitorId))
          ..invalidate(panelRulesProvider(id));
      });

  Future<void> resetVisitorTraffic(String id, int visitorId) => _change(
    id,
    (api) => api.resetVisitorTraffic(visitorId),
    () => _visitorsChanged(id),
  );

  Future<void> rotateVisitor(String id, int visitorId) => _change(
    id,
    (api) => api.rotateVisitor(visitorId),
    () => _visitorsChanged(id),
  );

  Future<void> createRemoteLine(
    String id,
    int visitorId, {
    required String name,
    required String link,
  }) => _change(
    id,
    (api) => api.createRemoteLine(visitorId, name: name, link: link),
    () => _remoteLinesChanged(id, visitorId),
  );

  Future<void> updateRemoteLine(
    String id,
    int visitorId,
    int remoteLineId, {
    required String name,
    String link = '',
  }) => _change(
    id,
    (api) =>
        api.updateRemoteLine(visitorId, remoteLineId, name: name, link: link),
    () => _remoteLinesChanged(id, visitorId),
  );

  Future<void> deleteRemoteLine(String id, int visitorId, int remoteLineId) =>
      _change(
        id,
        (api) => api.deleteRemoteLine(visitorId, remoteLineId),
        () => _remoteLinesChanged(id, visitorId),
      );

  void _remoteLinesChanged(String id, int visitorId) => ref
    ..invalidate(panelRemoteLinesProvider(id, visitorId))
    ..invalidate(panelShareProvider(id, visitorId));

  Future<PanelExitPreview> parseExit(String id, String link) async =>
      (await _api(id)).parseExit(link);

  Future<void> createExit(String id, PanelExitInput exit) =>
      _change(id, (api) => api.createExit(exit), () => _exitsChanged(id));

  Future<void> updateExit(String id, int exitId, PanelExitInput exit) =>
      _change(
        id,
        (api) => api.updateExit(exitId, exit),
        () => _exitsChanged(id),
      );

  Future<PanelExit> copyExit(String id, int exitId) =>
      _change(id, (api) => api.copyExit(exitId), () => _exitsChanged(id));

  /// With [unlink], whatever used the exit goes straight out and rules that
  /// sent traffic to it are turned off.
  Future<void> deleteExit(String id, int exitId, {bool unlink = false}) =>
      _change(id, (api) => api.deleteExit(exitId, unlink: unlink), () {
        _exitsChanged(id);
        _visitorsChanged(id);
        ref.invalidate(panelRulesProvider(id));
      });

  Future<PanelRouting> updateRouting(String id, PanelRouting changes) =>
      _change(id, (api) => api.updateRouting(changes), () => _exitsChanged(id));

  Future<PanelExitLatencies> measureExitLatencies(String id) => _change(
    id,
    (api) => api.exitLatencies(measure: true),
    () => ref.invalidate(panelExitLatenciesProvider(id)),
  );

  Future<void> createRule(String id, PanelRuleInput rule) => _change(
    id,
    (api) => api.createRule(rule),
    () => ref.invalidate(panelRulesProvider(id)),
  );

  Future<void> updateRule(String id, int ruleId, PanelRuleInput rule) =>
      _change(
        id,
        (api) => api.updateRule(ruleId, rule),
        () => ref.invalidate(panelRulesProvider(id)),
      );

  Future<void> deleteRule(String id, int ruleId) => _change(
    id,
    (api) => api.deleteRule(ruleId),
    () => ref.invalidate(panelRulesProvider(id)),
  );

  Future<PanelRules> reorderRules(String id, List<int> ruleIds) => _change(
    id,
    (api) => api.reorderRules(ruleIds),
    () => ref.invalidate(panelRulesProvider(id)),
  );

  Future<PanelRules> setFallbackExit(String id, int? exitId) => _change(
    id,
    (api) => api.setFallbackExit(exitId),
    () => ref.invalidate(panelRulesProvider(id)),
  );

  Future<PanelReachConfig> updateReachConfig(
    String id,
    PanelReachConfig config,
  ) => _change(id, (api) => api.updateReachConfig(config), () {
    ref
      ..invalidate(panelReachConfigProvider(id))
      ..invalidate(panelReachStatusProvider(id));
  });

  Future<PanelReachStatus> checkReach(String id) => _change(
    id,
    (api) => api.checkReach(),
    () => ref.invalidate(panelReachStatusProvider(id)),
  );

  Future<PanelTestEmail> sendReachTestEmail(String id, PanelSmtp smtp) async =>
      (await _api(id)).sendReachTestEmail(smtp);

  Future<void> clearAttacks(String id) => _change(
    id,
    (api) => api.clearAttacks(),
    () => ref
      ..invalidate(panelAttackSummaryProvider(id))
      ..invalidate(panelAttackersProvider),
  );

  Future<bool> setAttackLookup(String id, bool lookup) => _change(
    id,
    (api) => api.setAttackLookup(lookup),
    () => ref
      ..invalidate(panelAttackSummaryProvider(id))
      ..invalidate(panelAttackersProvider),
  );

  /// The public host and subscription prefix are in every share link, and a
  /// new time zone moves each monthly visitor's next reset.
  Future<PanelSettings> updateSettings(String id, PanelSettings settings) =>
      _change(id, (api) => api.updateSettings(settings), () {
        ref
          ..invalidate(panelSettingsProvider(id))
          ..invalidate(panelShareProvider)
          ..invalidate(panelReachStatusProvider(id))
          ..invalidate(panelVisitorsProvider(id));
      });

  Future<PanelTrafficPolicy> updateTrafficPolicy(
    String id,
    PanelTrafficPolicy policy,
  ) => _change(
    id,
    (api) => api.updateTrafficPolicy(policy),
    () => ref.invalidate(panelTrafficPolicyProvider(id)),
  );

  Future<PanelConnectionPolicy> updateConnectionPolicy(
    String id,
    PanelConnectionPolicy policy,
  ) => _change(
    id,
    (api) => api.updateConnectionPolicy(policy),
    () => ref.invalidate(panelConnectionPolicyProvider(id)),
  );

  /// The Hermes Agent list carries the apps' job too.
  void _hermesChanged(String id) => ref
    ..invalidate(panelHermesProvider(id))
    ..invalidate(panelAppsProvider(id));

  Future<void> runAppAction(String id, String appId, String action) => _change(
    id,
    (api) => api.runAppAction(appId, action),
    () => _hermesChanged(id),
  );

  Future<PanelHermesAgent> pauseHermes(
    String id,
    String account,
    String reason,
  ) => _change(
    id,
    (api) => api.pauseHermes(account, reason),
    () => ref.invalidate(panelHermesProvider(id)),
  );

  Future<PanelHermesAgent> resumeHermes(String id, String account) => _change(
    id,
    (api) => api.resumeHermes(account),
    () => ref.invalidate(panelHermesProvider(id)),
  );

  Future<PanelHermesAgent> setHermesModel(
    String id,
    String account,
    String model,
  ) => _change(
    id,
    (api) => api.setHermesModel(account, model),
    () => ref.invalidate(panelHermesProvider(id)),
  );

  Future<void> setHermesSoul(String id, String account, String text) =>
      _change(id, (api) => api.setHermesSoul(account, text), () {
        ref
          ..invalidate(panelHermesSoulProvider(id, account))
          ..invalidate(panelHermesProvider(id));
      });

  Future<void> runGatewayAction(
    String id,
    String account,
    String unit,
    String action,
  ) => _change(
    id,
    (api) => api.runGatewayAction(account, unit, action),
    () => _hermesChanged(id),
  );
}
