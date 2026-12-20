import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/views/home_tips.dart';
import 'package:fl_clash/views/server_quota.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _builtinOutbounds = {'REJECT', 'REJECT-DROP', 'DIRECT', 'PASS'};

/// Hansa's single column over the Flover sky: what protects the machine,
/// where traffic goes, and which server carries it.
class HomeView extends StatefulWidget {
  const HomeView({super.key});

  static const maxWidth = 760.0;
  static const _gap = 14.0;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final _tips = HomeTipController();

  @override
  void dispose() {
    _tips.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeTipScope(
      controller: _tips,
      child: Stack(
        children: [
          const Positioned.fill(child: SkyBackdrop()),
          Scaffold(
            backgroundColor: SkyColors.of(context).clear,
            title: context.appLocalizations.dashboard,
            body: WidthBuilder(
              builder: (context, width) {
                final side = math.max(20.0, (width - HomeView.maxWidth) / 2);
                return NotificationListener<ScrollUpdateNotification>(
                  onNotification: (_) {
                    _tips.targetsMoved();
                    return false;
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          context.contentTopPadding,
                          side,
                          HomeView._gap,
                        ),
                        sliver: const SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: HomeView._gap,
                            children: [
                              HomeTipTarget(
                                tip: HomeTip.purpose,
                                child: StatusCard(),
                              ),
                              HomeTipTarget(
                                tip: HomeTip.routing,
                                child: RoutingSwitch(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          side,
                          0,
                          side,
                          24 + context.bottomInset,
                        ),
                        sliver: const ServerList(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned.fill(child: HomeTipsLayer(controller: _tips)),
        ],
      ),
    );
  }
}

class StatusCard extends ConsumerStatefulWidget {
  const StatusCard({super.key});

  @override
  ConsumerState<StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends ConsumerState<StatusCard>
    with WidgetsBindingObserver, ActivePollingMixin<StatusCard> {
  late final OutboundIpProbe _probe;
  GuardStatus _status = const GuardStatus();

  @override
  Duration get pollInterval => const Duration(seconds: 2);

  @override
  bool get canPoll => super.canPoll && ref.read(isStartProvider);

  @override
  void initState() {
    super.initState();
    _probe = ref.read(outboundIpProbeProvider.notifier)..watch(routedOutbound);
  }

  @override
  void dispose() {
    _probe.unwatch(routedOutbound);
    super.dispose();
  }

  @override
  Future<void> poll(PollGuard isCurrent) async {
    final status = ref.read(isStartProvider)
        ? await ref.read(coreHandlerProvider).getGuardStatus()
        : const GuardStatus();
    if (isCurrent() && status != _status) {
      setState(() => _status = status);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isStartProvider, (_, next) {
      if (!next && _status != const GuardStatus()) {
        setState(() => _status = const GuardStatus());
      }
      restartPolling();
    });
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final localProxy = !ref.watch(coreHandlerProvider).guardsTraffic;
    final isStart = ref.watch(isStartProvider);
    final hasProfile = ref.watch(
      profilesProvider.select((state) => state.isNotEmpty),
    );
    // Strict mode holds the block with no run, and the Core says so.
    final strictStopped = !isStart && ref.watch(strictHoldsProvider);
    final state = isStart
        ? _status.state
        : strictStopped
        ? ref.watch(coreGuardStateProvider)
        : GuardState.off;
    final authorization = ref.watch(authorizedTunEnableProvider);
    final unprotected = ref.watch(unprotectedProvider);
    final unauthorized =
        authorization != TunAuthorizationState.authorized &&
        (unprotected && authorization != TunAuthorizationState.none ||
            state == GuardState.exposed &&
                system.isDesktop &&
                !ref.watch(safeModeProvider));
    final askAgain = unauthorized && authorization.canAskAgain;
    final blocker = unauthorized
        ? authorization.blocker(appLocalizations)
        : null;
    final opened = ref.watch(strictOpenedProvider);
    final paused = ref.watch(
      appSettingProvider.select((state) => state.protectionPaused),
    );
    final (glyph, title, detail, color) = localProxy
        ? (
            isStart ? AppGlyphs.warning : AppGlyphs.lockOpen,
            isStart ? appLocalizations.connected : appLocalizations.guardOff,
            appLocalizations.localProxyUnprotectedDesc,
            isStart ? colors.danger : colors.inkMuted,
          )
        : switch (state) {
            GuardState.protected => (
              AppGlyphs.lock,
              appLocalizations.guardProtected,
              appLocalizations.guardProtectedDesc,
              colors.accent,
            ),
            GuardState.blocked when !isStart => (
              AppGlyphs.lock,
              appLocalizations.guardHeld,
              appLocalizations.guardHeldDesc,
              colors.ink,
            ),
            GuardState.blocked => (
              AppGlyphs.lock,
              appLocalizations.guardBlocked,
              appLocalizations.guardBlockedDesc,
              colors.ink,
            ),
            GuardState.exposed => (
              AppGlyphs.warning,
              appLocalizations.guardExposed,
              appLocalizations.guardExposedDesc,
              colors.danger,
            ),
            GuardState.off when opened => (
              AppGlyphs.lockOpen,
              appLocalizations.guardAllowedUntilRestart,
              appLocalizations.guardAllowedDesc,
              colors.danger,
            ),
            GuardState.off when paused => (
              AppGlyphs.lockOpen,
              appLocalizations.protectionPaused,
              appLocalizations.protectionPausedDesc,
              colors.danger,
            ),
            GuardState.off when unprotected => (
              AppGlyphs.warning,
              appLocalizations.guardOff,
              appLocalizations.guardOffUnprotectedDesc,
              colors.danger,
            ),
            GuardState.off => (
              AppGlyphs.lockOpen,
              appLocalizations.guardOff,
              appLocalizations.guardOffDesc,
              colors.inkMuted,
            ),
          };
    final exitEntry = isStart
        ? ref.watch(
            outboundIpProbeProvider.select(
              (state) => state.entryOf(routedOutbound),
            ),
          )
        : null;
    final ip = exitEntry?.value;
    final node = ref.watch(
      selectedProxyNameProvider(ref.watch(serverGroupProvider)),
    );
    final warning = node == null
        ? ''
        : ref.watch(
            groupsProvider.select(
              (groups) => _nodeOf(groups, node)?.warning ?? '',
            ),
          );
    final lineStyle = AppTextStyle.subheadline
        .of(context)
        .copyWith(color: colors.inkMuted);
    return SkyCard(
      semanticLabel: localProxy ? title : appLocalizations.protection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              GlyphIcon(glyph, size: 24, color: color),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.title1
                      .of(context, emphasized: true)
                      .copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(detail, style: lineStyle),
          if (isStart && (localProxy || state != GuardState.off)) ...[
            const SizedBox(height: 12),
            Text(
              ip == null
                  ? exitEntry?.phase == ProbePhase.failed
                        ? appLocalizations.exitUnavailable
                        : appLocalizations.exitChecking
                  : appLocalizations.exitAddress(
                      '${ip.ip} · ${ip.countryCode}',
                    ),
              style: lineStyle.copyWith(color: colors.ink),
            ),
            if (node != null &&
                node.isNotEmpty &&
                !_builtinOutbounds.contains(node)) ...[
              const SizedBox(height: 2),
              NodeText(
                message: appLocalizations.currentNode,
                name: node,
                type: ref.watch(
                  groupsProvider.select((groups) => _nodeType(groups, node)),
                ),
                style: lineStyle.copyWith(color: colors.ink),
              ),
              NodeTrafficText(
                name: node,
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colors.inkMuted),
              ),
            ],
            const SizedBox(height: 2),
            if (_status.udp.isEmpty)
              Text(
                appLocalizations.udpBlocked,
                style: lineStyle.copyWith(color: colors.ink),
              )
            else
              NodeText(
                message: appLocalizations.udpVia,
                name: _status.udp,
                type: ref.watch(
                  groupsProvider.select(
                    (groups) => _nodeType(groups, _status.udp),
                  ),
                ),
                style: lineStyle.copyWith(color: colors.ink),
              ),
            if (_status.udp.isEmpty)
              Text(
                appLocalizations.udpPairHint,
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colors.inkMuted),
              ),
          ],
          if (warning.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '! ${appLocalizations.nodeWarningHint(warning)}',
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .copyWith(color: colors.danger),
            ),
          ],
          if (blocker != null || askAgain) ...[
            const SizedBox(height: 8),
            Text(
              blocker ?? appLocalizations.coreNotAuthorized,
              style: lineStyle.copyWith(color: colors.ink),
            ),
          ] else if (_status.message.isNotEmpty && isStart) ...[
            const SizedBox(height: 8),
            Text(
              _status.message,
              style: AppTextStyle.caption1
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
          ],
          const SizedBox(height: 18),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (askAgain)
                  TonalButton(
                    size: TonalButtonSize.bar,
                    label: appLocalizations.reauthorizeCore,
                    onPressed: ref
                        .read(setupActionProvider.notifier)
                        .reauthorizeCore,
                  ),
                if (strictStopped && state == GuardState.blocked)
                  TonalButton(
                    size: TonalButtonSize.bar,
                    label: appLocalizations.allowDirect,
                    onPressed: ref
                        .read(commonActionProvider.notifier)
                        .allowDirect,
                  ),
                SkyButton(
                  label: isStart
                      ? appLocalizations.disconnect
                      : appLocalizations.connect,
                  onPressed: hasProfile || isStart
                      ? ref.read(commonActionProvider.notifier).toggleRunning
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Searches hidden groups too: the UDP carrier is often a paired-away hy2 node.
Proxy? _nodeOf(List<Group> groups, String name) {
  for (final group in groups) {
    for (final proxy in group.all) {
      if (proxy.name == name) return proxy;
    }
  }
  return null;
}

String _nodeType(List<Group> groups, String name) =>
    _nodeOf(groups, name)?.type ?? '';

class RoutingSwitch extends ConsumerWidget {
  const RoutingSwitch({super.key});

  static const _modes = [Mode.global, Mode.rule];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    return Semantics(
      container: true,
      label: appLocalizations.routing,
      child: SkySegmented<Mode>(
        values: _modes,
        selected: mode == Mode.rule ? Mode.rule : Mode.global,
        labelOf: (mode) => routingLabel(appLocalizations, mode),
        onChanged: (mode) =>
            ref.read(setupActionProvider.notifier).changeMode(mode),
      ),
    );
  }
}

String routingLabel(AppLocalizations appLocalizations, Mode mode) =>
    mode == Mode.rule
    ? appLocalizations.routingChinaDirect
    : appLocalizations.routingGlobal;

/// The servers of the `Myntra` group as rows of one card, built as they
/// scroll in, with the way to add more as the last row.
class ServerList extends ConsumerWidget {
  const ServerList({super.key});

  static const _rowExtent = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final group = ref
        .watch(visibleGroupsStateProvider)
        .value
        .getGroup(ref.watch(serverGroupProvider));
    final allServers = [
      for (final proxy in group?.all ?? const <Proxy>[])
        if (!_builtinOutbounds.contains(proxy.name)) proxy,
    ];
    final protocols = [
      for (final protocol in ServerProtocol.values)
        if (allServers.any((proxy) => serverProtocolOf(proxy) == protocol))
          protocol,
    ];
    final picked = ref.watch(serverProtocolFilterProvider);
    final filter = protocols.length > 1 && protocols.contains(picked)
        ? picked
        : null;
    final servers = filter == null
        ? allServers
        : [
            for (final proxy in allServers)
              if (serverProtocolOf(proxy) == filter) proxy,
          ];
    final quotaHosts = ref.watch(
      serverQuotasProvider.select((quotas) => _Hosts(quotas.keys)),
    );
    final entries = serverListEntries(servers, quotaHosts.hosts);
    final tips = HomeTipScope.maybeOf(context);
    final style = AppTextStyle.callout.of(context);
    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: colors.card,
        shape: AppShape.all(
          SkyCard.radius,
        ).copyWith(side: BorderSide(color: colors.cardEdge)),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: HomeTipTarget(
                tip: HomeTip.servers,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
                  child: Text(
                    appLocalizations.serverNode,
                    style: AppTextStyle.footnote
                        .of(context, emphasized: true)
                        .copyWith(color: colors.inkMuted),
                  ),
                ),
              ),
            ),
            if (protocols.length > 1)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
                  child: SkySegmented<ServerProtocol?>(
                    values: [null, ...protocols],
                    selected: filter,
                    labelOf: (protocol) =>
                        serverProtocolLabel(appLocalizations, protocol),
                    onChanged: (protocol) =>
                        ref.read(serverProtocolFilterProvider.notifier).value =
                            protocol,
                  ),
                ),
              ),
            if (servers.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Text(
                        appLocalizations.noServers,
                        style: style.copyWith(color: colors.inkMuted),
                      ),
                      if (ref.watch(secretStoreProvider) != null)
                        const MintyxDeployNote(),
                    ],
                  ),
                ),
              )
            else
              SliverPrismList(
                itemCount: entries.length,
                itemExtent: _rowExtent,
                itemBuilder: (_, index) => switch (entries[index]) {
                  final String host => ContextMenuRegion(
                    key: ValueKey('quota:$host'),
                    menuBuilder: (_) => _quotaMenu(appLocalizations, host),
                    child: ServerQuotaRow(host: host),
                  ),
                  final Proxy proxy => _SelectableServerRow(
                    key: ValueKey('server:${proxy.name}'),
                    proxy: proxy,
                  ),
                  _ => const SizedBox.shrink(),
                },
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: _rowExtent,
                child: _SkyRow(
                  onTap: () {
                    tips?.targetTapped(HomeTip.servers);
                    showAddServerSheet(context);
                  },
                  semanticLabel: appLocalizations.addServer,
                  child: Row(
                    spacing: 8,
                    children: [
                      GlyphIcon(
                        AppGlyphs.add,
                        size: 18,
                        color: colors.inkMuted,
                      ),
                      Text(
                        appLocalizations.addServer,
                        style: style.copyWith(color: colors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Value equality, so usage counted against a quota leaves the list alone.
@immutable
class _Hosts {
  _Hosts(Iterable<String> hosts) : hosts = hosts.toSet();

  final Set<String> hosts;

  @override
  bool operator ==(Object other) =>
      other is _Hosts && setEquals(other.hosts, hosts);

  @override
  int get hashCode => Object.hashAllUnordered(hosts);
}

/// Quota bars, as their hosts, each heading its server's [Proxy] rows.
List<Object> serverListEntries(List<Proxy> servers, Set<String> quotaHosts) {
  if (quotaHosts.isEmpty) return servers;
  final gathered = <String, List<Proxy>>{};
  for (final proxy in servers) {
    if (quotaHosts.contains(proxy.server)) {
      (gathered[proxy.server] ??= []).add(proxy);
    }
  }
  return [
    for (final proxy in servers)
      if (gathered.remove(proxy.server) case final nodes?) ...[
        proxy.server,
        ...nodes,
      ] else if (!quotaHosts.contains(proxy.server))
        proxy,
  ];
}

List<PopupMenuItem> _serverMenu(
  AppLocalizations appLocalizations,
  WidgetRef ref,
  Proxy proxy,
) {
  final usage = ref.read(nodeUsageProvider.notifier);
  return [
    if (proxy.server.isNotEmpty) ..._quotaMenu(appLocalizations, proxy.server),
    PopupMenuItem(
      glyph: AppGlyphs.reset,
      label: appLocalizations.resetNodeUsage,
      onPressed: () => usage.reset(proxy.name),
    ),
    PopupMenuItem(
      glyph: AppGlyphs.reset,
      label: appLocalizations.resetAllNodeUsage,
      onPressed: usage.reset,
    ),
  ];
}

List<PopupMenuItem> _quotaMenu(
  AppLocalizations appLocalizations,
  String host,
) => [
  PopupMenuItem(
    glyph: AppGlyphs.dataUsage,
    label: appLocalizations.setTrafficQuota,
    onPressed: () => showServerQuotaDialog(host),
  ),
];

ServerProtocol? serverProtocolOf(Proxy proxy) {
  if (proxy.reality) return ServerProtocol.reality;
  return switch (proxy.type.toLowerCase()) {
    'naive' => ServerProtocol.naive,
    'hysteria' || 'hysteria2' => ServerProtocol.hysteria,
    _ => null,
  };
}

String serverProtocolLabel(
  AppLocalizations appLocalizations,
  ServerProtocol? protocol,
) => switch (protocol) {
  null => appLocalizations.protocolAll,
  ServerProtocol.naive => 'Naive',
  ServerProtocol.reality => 'REALITY',
  ServerProtocol.hysteria => 'Hysteria',
};

/// A node's rates while it carries traffic and what it has carried in all,
/// as one line of text; nothing for a node that has carried nothing.
class NodeTrafficText extends ConsumerWidget {
  const NodeTrafficText({super.key, required this.name, required this.style});

  final String name;
  final TextStyle style;

  static String _size(num bytes) {
    final show = bytes.traffic;
    return '${show.value} ${show.unit}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(nodeSpeedsProvider.select((nodes) => nodes[name]));
    final used = ref.watch(nodeUsageProvider.select((nodes) => nodes[name]));
    final parts = [
      if (speed != null) '↑ ${_size(speed.up)}/s  ↓ ${_size(speed.down)}/s',
      if (used != null && used.up + used.down > 0)
        context.appLocalizations.nodeUsed(_size(used.up + used.down)),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return RepaintBoundary(
      child: Text(
        parts.join('  ·  '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _SelectableServerRow extends ConsumerWidget {
  const _SelectableServerRow({super.key, required this.proxy});

  final Proxy proxy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(
      selectedProxyNameProvider(
        ref.watch(serverGroupProvider),
      ).select((name) => name == proxy.name),
    );
    return ContextMenuRegion(
      menuBuilder: (_) => _serverMenu(context.appLocalizations, ref, proxy),
      child: ServerRow(
        name: proxy.name,
        type: proxy.type,
        warning: proxy.warning,
        selected: selected,
        onTap: () {
          HomeTipScope.maybeOf(context)?.targetTapped(HomeTip.servers);
          ref
              .read(proxiesActionProvider.notifier)
              .changeProxyDebounce(ref.read(serverGroupProvider), proxy.name);
        },
      ),
    );
  }
}

class ServerRow extends StatelessWidget {
  const ServerRow({
    super.key,
    required this.name,
    required this.type,
    this.warning = '',
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String type;

  /// The service the subscription says leaves from this node's own IP.
  final String warning;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final color = selected ? colors.accent : colors.ink;
    final hint = warning.isEmpty
        ? null
        : context.appLocalizations.nodeWarningHint(warning);
    return _SkyRow(
      onTap: onTap,
      selected: selected,
      semanticLabel: hint == null ? name : '$name, $hint',
      child: Row(
        spacing: 8,
        children: [
          GlyphIcon(
            ProtocolGlyphs.of(type),
            size: 18,
            color: selected ? colors.accent : colors.inkMuted,
          ),
          Expanded(
            child: Row(
              spacing: 6,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.callout
                        .of(context, emphasized: selected)
                        .copyWith(color: color),
                  ),
                ),
                if (hint != null)
                  Tooltip(
                    message: hint,
                    child: NodeWarningTag(warning: warning),
                  ),
              ],
            ),
          ),
          Flexible(
            child: NodeTrafficText(
              name: name,
              style: AppTextStyle.caption1
                  .of(context)
                  .copyWith(color: colors.inkMuted),
            ),
          ),
          if (selected) GlyphIcon(AppGlyphs.check, size: 18, color: color),
        ],
      ),
    );
  }
}

/// A red mark after a node's name: an exclamation and the service, in text.
class NodeWarningTag extends StatelessWidget {
  const NodeWarningTag({super.key, required this.warning});

  final String warning;

  @override
  Widget build(BuildContext context) {
    final danger = SkyColors.of(context).danger;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: danger.withValues(alpha: 0.12),
        shape: AppShape.full,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
        child: Text(
          '! $warning',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.caption1
              .of(context, emphasized: true)
              .copyWith(color: danger),
        ),
      ),
    );
  }
}

class _SkyRow extends StatelessWidget {
  const _SkyRow({
    required this.onTap,
    required this.semanticLabel,
    this.selected = false,
    required this.child,
  });

  final VoidCallback onTap;
  final String semanticLabel;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: PressSurface(
        fill: const Color(0x00000000),
        shape: AppShape.lg,
        look: PressLook.tint,
        selected: selected,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        onPressed: onTap,
        child: Align(alignment: AlignmentDirectional.centerStart, child: child),
      ),
    );
  }
}
