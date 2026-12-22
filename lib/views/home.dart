import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/home_dock.dart';
import 'package:fl_clash/views/home_map.dart';
import 'package:fl_clash/views/home_protection.dart';
import 'package:fl_clash/views/home_servers.dart';
import 'package:fl_clash/views/home_tips.dart';
import 'package:fl_clash/views/server_quota.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The way the traffic takes over a map of the world, the card that runs it,
/// and a flag for every server.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  static const maxWidth = 760.0;
  static const _gap = 18.0;

  /// Narrower than this the card stacks what it holds.
  static const _wide = 620.0;
  static const _skyDuration = Duration(milliseconds: 600);

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView>
    with WidgetsBindingObserver, ActivePollingMixin<HomeView> {
  /// How far the card reaches up over the map.
  static const _overlap = 22.0;

  final _tips = HomeTipController();
  final _status = ValueNotifier<GuardStatus?>(null);
  late final OutboundIpProbe _probe;

  @override
  Duration get pollInterval => const Duration(seconds: 2);

  @override
  bool get canPoll => super.canPoll && ref.read(isStartProvider);

  @override
  void initState() {
    super.initState();
    _probe = ref.read(outboundIpProbeProvider.notifier)..watch(routedOutbound);
    ref.listenManual(isStartProvider, (_, running) {
      if (!running) _status.value = null;
      restartPolling();
    });
  }

  @override
  void dispose() {
    _probe.unwatch(routedOutbound);
    _status.dispose();
    _tips.dispose();
    super.dispose();
  }

  @override
  Future<void> poll(PollGuard isCurrent) async {
    if (!ref.read(isStartProvider)) return;
    final status = await ref.read(coreHandlerProvider).getGuardStatus();
    if (isCurrent()) _status.value = status;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    return HomeTipScope(
      controller: _tips,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: ref.watch(isStartProvider) ? 1 : colors.overcast),
        duration: context.motionDuration(HomeView._skyDuration),
        builder: (context, saturation, body) => Stack(
          children: [
            Positioned.fill(child: SkyBackdrop(saturation: saturation)),
            Scaffold(
              backgroundColor: colors.clearAt(saturation),
              title: appLocalizations.dashboard,
              iconActions: [
                IconButtonData(
                  glyph: AppGlyphs.info,
                  tooltip: appLocalizations.details(
                    appLocalizations.protection,
                  ),
                  onPressed: null,
                  menuItems: () => _details(appLocalizations),
                ),
              ],
              body: body!,
            ),
            Positioned.fill(child: HomeTipsLayer(controller: _tips)),
          ],
        ),
        child: _body(),
      ),
    );
  }

  Widget _body() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final side = math.max(20.0, (width - HomeView.maxWidth) / 2);
        final column = width - side * 2;
        final compact = column < HomeView._wide;
        // Leaves the card whole and the first flags in sight.
        final map = Size(
          width,
          compact
              ? (constraints.maxHeight - 330).clamp(220.0, 460.0)
              : (constraints.maxHeight - 246).clamp(230.0, 640.0),
        );
        return NotificationListener<ScrollUpdateNotification>(
          onNotification: (_) {
            _tips.targetsMoved();
            return false;
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: map.height,
                      child: HomeMap(
                        status: _status,
                        size: map,
                        inset: EdgeInsets.only(
                          top: context.contentTopPadding,
                          bottom: _overlap,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        side,
                        map.height - _overlap,
                        side,
                        HomeView._gap,
                      ),
                      child: HomeTipTarget(
                        tip: HomeTip.purpose,
                        child: HomeDock(
                          status: _status,
                          compact: compact,
                          controls: const Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              HomeTipTarget(
                                tip: HomeTip.routing,
                                child: RoutingSwitch(),
                              ),
                              StrictModeSwitch(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  0,
                  side,
                  24 + context.bottomInset,
                ),
                sliver: ServerFlags(width: column),
              ),
            ],
          ),
        );
      },
    );
  }

  /// The figures the page leaves out, each copied by a press.
  List<PopupMenuItem> _details(AppLocalizations appLocalizations) {
    final status = _status.value;
    final protection = HomeProtection.read(ref.read, appLocalizations, status);
    final node = ref.read(selectedPlaceProvider)?.node;
    final used = node == null ? null : ref.read(nodeUsageProvider)[node.name];
    final speed = node == null ? null : ref.read(nodeSpeedsProvider)[node.name];
    final quota = node == null
        ? null
        : ref.read(serverQuotasProvider)[node.server];
    final udp = status?.udp ?? '';
    final now = DateTime.now();
    return [
      _detail(protection.badge, protection.title, subtitle: protection.detail),
      if (protection.running) ...[
        _detail(AppGlyphs.eye, _exitText(appLocalizations)),
        if (node != null) ...[
          _detail(
            ProtocolGlyphs.of(node.type),
            appLocalizations.currentNode(node.name),
          ),
          if (used != null)
            _detail(
              AppGlyphs.swap,
              appLocalizations.nodeUsed(_size(used.up + used.down)),
              subtitle: speed == null
                  ? ''
                  : '↑ ${_size(speed.up)}/s  ↓ ${_size(speed.down)}/s',
            ),
        ],
        if (quota != null)
          _detail(
            AppGlyphs.dataUsage,
            quotaUsedText(appLocalizations, quota, now),
            subtitle: [
              appLocalizations.quotaResetsIn(quota.daysToReset(now)),
              appLocalizations.quotaLocalOnly,
            ].join('  ·  '),
          ),
        if (!protection.localProxy || udp.isNotEmpty)
          udp.isEmpty
              ? _detail(
                  AppGlyphs.bolt,
                  appLocalizations.udpBlocked,
                  subtitle: appLocalizations.udpPairHint,
                )
              : _detail(AppGlyphs.bolt, appLocalizations.udpVia(udp)),
        if (status?.message case final message? when message.isNotEmpty)
          _detail(AppGlyphs.warning, message),
      ],
    ];
  }

  static String _size(num bytes) {
    final show = bytes.traffic;
    return '${show.value} ${show.unit}';
  }

  static PopupMenuItem _detail(
    Glyph glyph,
    String label, {
    String subtitle = '',
  }) => PopupMenuItem(
    glyph: glyph,
    label: label,
    subtitle: subtitle.isEmpty ? null : subtitle,
    onPressed: () => unawaited(dialogs.copy(label)),
  );

  String _exitText(AppLocalizations appLocalizations) {
    final exit = ref.read(outboundIpProbeProvider).entryOf(routedOutbound);
    final ip = exit.value;
    if (ip != null) {
      return appLocalizations.exitAddress('${ip.ip} · ${ip.countryCode}');
    }
    return exit.phase == ProbePhase.failed
        ? appLocalizations.exitUnavailable
        : appLocalizations.exitChecking;
  }
}

class RoutingSwitch extends ConsumerWidget {
  const RoutingSwitch({super.key});

  static const _modes = [Mode.global, Mode.rule];
  static const _width = 136.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final mode = ref.watch(
      patchClashConfigProvider.select((state) => state.mode),
    );
    return Semantics(
      container: true,
      label: appLocalizations.routing,
      child: SizedBox(
        width: _width,
        child: SkySegmented<Mode>(
          values: _modes,
          selected: mode == Mode.rule ? Mode.rule : Mode.global,
          labelOf: (mode) => mode == Mode.rule
              ? appLocalizations.routingChinaDirect
              : appLocalizations.routingGlobal,
          glyphOf: (mode) =>
              mode == Mode.rule ? AppGlyphs.homeNetwork : AppGlyphs.proxies,
          onChanged: (mode) =>
              ref.read(setupActionProvider.notifier).changeMode(mode),
        ),
      ),
    );
  }
}

/// The strict mode of Settings, asking and needing an administrator as there.
class StrictModeSwitch extends ConsumerWidget {
  const StrictModeSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(strictModeSupportedProvider) ||
        !ref.watch(coreHandlerProvider).guardsTraffic) {
      return const SizedBox.shrink();
    }
    final appLocalizations = context.appLocalizations;
    final strict = ref.watch(strictModeProvider);
    return SkySwitch(
      value: strict ?? false,
      glyph: AppGlyphs.verified,
      label: appLocalizations.strictMode,
      hint: appLocalizations.strictModeDesc,
      onChanged: strict == null
          ? null
          : (on) => unawaited(
              ref.read(commonActionProvider.notifier).setStrictMode(on),
            ),
    );
  }
}
