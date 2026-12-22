import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_countries.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/add_server.dart';
import 'package:fl_clash/views/home_tips.dart';
import 'package:fl_clash/views/node_region.dart';
import 'package:fl_clash/views/server_quota.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _flagSize = 60.0;
const _ringWidth = 4.0;
const _ringSize = _flagSize + (_ringWidth + 5) * 2;
const _barInset = EdgeInsets.only(top: 3, bottom: 2);

/// Every place of the server group as a flag, built as they scroll in, with
/// the way to add more as the last one.
class ServerFlags extends ConsumerStatefulWidget {
  const ServerFlags({super.key, required this.width});

  final double width;

  @override
  ConsumerState<ServerFlags> createState() => _ServerFlagsState();
}

class _ServerFlagsState extends ConsumerState<ServerFlags> {
  static const _tileWidth = 90.0;
  static const _inset = 14.0;
  static const _rowGap = 10.0;

  late final NodeCountries _countries;

  @override
  void initState() {
    super.initState();
    _countries = ref.read(nodeCountriesProvider.notifier);
    ref.listenManual(isStartProvider, (_, _) => _lookUp());
    ref.listenManual(
      serverPlacesProvider,
      (_, _) => _lookUp(),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _countries.lookUp(const []);
    super.dispose();
  }

  void _lookUp() {
    final known = ref.read(nodeCountriesProvider);
    _countries.lookUp([
      if (ref.read(isStartProvider))
        for (final place in ref.read(serverPlacesProvider))
          if (_countryOf(place, known) == null) place.nodes.first.name,
    ]);
  }

  /// The tallest label, so a row of short names leaves no gap for a second
  /// line none of them needs.
  double _labelsHeight(
    BuildContext context,
    List<ServerPlace> places,
    double width,
  ) {
    var tallest = 0.0;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: ServerFlag.labelLines,
    );
    for (final place in places) {
      painter
        ..text = TextSpan(
          text: place.label,
          style: DefaultTextStyle.of(
            context,
          ).style.merge(AppTextStyle.caption1.of(context, emphasized: true)),
        )
        ..layout(maxWidth: width);
      tallest = math.max(tallest, painter.height);
    }
    painter.dispose();
    return tallest;
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final places = ref.watch(serverPlacesProvider);
    final inner = widget.width - _inset * 2;
    final columns = math.max(
      1,
      math.min(places.length + 1, inner ~/ _tileWidth),
    );
    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: colors.card,
        shape: AppShape.all(
          SkyCard.radius,
        ).copyWith(side: BorderSide(color: colors.cardEdge)),
      ),
      sliver: SliverPadding(
        padding: const EdgeInsets.fromLTRB(_inset, 0, _inset, _inset),
        sliver: SliverMainAxisGroup(
          slivers: [
            const SliverToBoxAdapter(
              child: HomeTipTarget(
                tip: HomeTip.servers,
                child: SizedBox(height: _inset),
              ),
            ),
            if (places.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 6, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Text(
                        appLocalizations.noServers,
                        style: AppTextStyle.callout
                            .of(context)
                            .copyWith(color: colors.inkMuted),
                      ),
                      if (ref.watch(secretStoreProvider) != null)
                        const MintyxDeployNote(),
                    ],
                  ),
                ),
              ),
            SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent:
                    _ringSize +
                    _barInset.vertical +
                    ServerQuotaBar.height +
                    _labelsHeight(context, places, inner / columns) +
                    _rowGap,
              ),
              itemCount: places.length + 1,
              itemBuilder: (_, index) => index == places.length
                  ? const _AddTile()
                  : ServerFlag(
                      key: ValueKey(places[index].nodes.first.name),
                      place: places[index],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String? _countryOf(ServerPlace place, Map<String, String> seen) {
  for (final node in place.nodes) {
    if (countryInName(node.name) case final country?) return country;
  }
  for (final node in place.nodes) {
    if (seen[node.name] case final country?) return country;
  }
  return null;
}

/// A tap moves to the place and, where it has several protocols, offers them.
class ServerFlag extends ConsumerWidget {
  const ServerFlag({super.key, required this.place});

  static const labelLines = 2;

  final ServerPlace place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final node = ref.watch(
      selectedPlaceProvider.select(
        (selected) => selected?.place == place ? selected?.node : null,
      ),
    );
    final country = ref.watch(
      nodeCountriesProvider.select((seen) => _countryOf(place, seen)),
    );
    final selected = node != null;
    final ring = !selected
        ? const Color(0x00000000)
        : ref.watch(isStartProvider)
        ? colors.accent
        : colors.primary;
    final warning = place.warning;
    final spoken = [
      place.label,
      if (node != null) place.protocolLabel(node),
      if (warning.isNotEmpty) appLocalizations.nodeWarningHint(warning),
    ].join('\n');
    return ContextMenuRegion(
      menuBuilder: (_) => _usageMenu(appLocalizations, ref),
      child: Semantics(
        button: true,
        selected: selected,
        label: spoken,
        excludeSemantics: true,
        child: Column(
          children: [
            Tooltip(
              message: spoken,
              excludeFromSemantics: true,
              child: SizedBox.square(
                dimension: _ringSize,
                child: Builder(
                  builder: (context) => PressSurface(
                    fill: const Color(0x00000000),
                    shape: AppShape.circle,
                    side: BorderSide(color: ring, width: _ringWidth),
                    look: PressLook.tint,
                    selected: selected,
                    onPressed: () => _press(context, ref, selected: selected),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _FlagDisc(country: country),
                        if (node != null && place.nodes.length > 1)
                          PositionedDirectional(
                            end: 0,
                            bottom: 0,
                            child: _CornerMark(
                              glyph: ProtocolGlyphs.of(node.type),
                              color: ring,
                            ),
                          ),
                        if (warning.isNotEmpty)
                          PositionedDirectional(
                            end: 0,
                            top: 0,
                            child: _CornerMark(
                              glyph: AppGlyphs.warning,
                              color: colors.danger,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: _barInset,
              child: SizedBox(
                width: _flagSize,
                height: ServerQuotaBar.height,
                child: ServerQuotaBar(host: place.host),
              ),
            ),
            Text(
              place.label,
              maxLines: labelLines,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.caption1
                  .of(context, emphasized: selected)
                  .copyWith(color: selected ? colors.ink : colors.inkMuted),
            ),
          ],
        ),
      ),
    );
  }

  void _press(BuildContext context, WidgetRef ref, {required bool selected}) {
    HomeTipScope.maybeOf(context)?.targetTapped(HomeTip.servers);
    if (!selected) {
      _pick(ref, place.nodeLike(ref.read(selectedPlaceProvider)?.node));
    }
    if (place.nodes.length > 1) _openProtocols(context, ref);
  }

  void _pick(WidgetRef ref, Proxy node) => ref
      .read(proxiesActionProvider.notifier)
      .changeProxyDebounce(ref.read(serverGroupProvider), node.name);

  void _openProtocols(BuildContext context, WidgetRef ref) {
    final navigator = Navigator.of(context);
    final navigatorBox = navigator.context.findRenderObject();
    final box = context.findRenderObject();
    if (navigatorBox is! RenderBox || box is! RenderBox) return;
    final flag = MatrixUtils.transformRect(
      box.getTransformTo(navigatorBox),
      Offset.zero & box.size,
    );
    unawaited(
      navigator.push(
        AnchoredPopupRoute<void>(
          barrierLabel: UiLocalizations.of(context).close,
          placement: PopupPlacement.belowPoint,
          anchorOf: () => flag.bottomLeft & Size.zero,
          avoid: flag,
          builder: (_) => Consumer(
            builder: (context, ref, _) {
              final selected = ref.watch(selectedPlaceProvider)?.node.name;
              return PopupMenu(
                items: [
                  for (final node in place.nodes)
                    PopupMenuItem(
                      glyph: ProtocolGlyphs.of(node.type),
                      label: place.protocolLabel(node),
                      checked: node.name == selected,
                      onPressed: () => _pick(ref, node),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<PopupMenuItem> _usageMenu(
    AppLocalizations appLocalizations,
    WidgetRef ref,
  ) {
    final usage = ref.read(nodeUsageProvider.notifier);
    return [
      if (place.host.isNotEmpty)
        PopupMenuItem(
          glyph: AppGlyphs.dataUsage,
          label: appLocalizations.setTrafficQuota,
          onPressed: () => showServerQuotaDialog(place.host),
        ),
      PopupMenuItem(
        glyph: AppGlyphs.reset,
        label: appLocalizations.resetNodeUsage,
        onPressed: () {
          for (final node in place.nodes) {
            usage.reset(node.name);
          }
        },
      ),
      PopupMenuItem(
        glyph: AppGlyphs.reset,
        label: appLocalizations.resetAllNodeUsage,
        onPressed: usage.reset,
      ),
    ];
  }
}

class _FlagDisc extends StatelessWidget {
  const _FlagDisc({required this.country});

  final String? country;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final country = this.country;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.well,
        shape: AppShape.circle,
        shadows: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: colors.shadow.a * 2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SizedBox.square(
        dimension: _flagSize,
        child: country == null
            ? Center(
                child: GlyphIcon(
                  AppGlyphs.proxies,
                  size: 28,
                  color: colors.inkMuted,
                ),
              )
            : RoundFlag(country: country, size: _flagSize),
      ),
    );
  }
}

class _CornerMark extends StatelessWidget {
  const _CornerMark({required this.glyph, required this.color});

  final Glyph glyph;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: colors.paper,
        shape: AppShape.circle.copyWith(
          side: BorderSide(color: color, width: 2),
        ),
      ),
      child: GlyphIcon(glyph, size: 16, color: color),
    );
  }
}

class _AddTile extends StatelessWidget {
  const _AddTile();

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final label = context.appLocalizations.addServer;
    return Align(
      alignment: Alignment.topCenter,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all((_ringSize - _flagSize) / 2),
            child: SizedBox.square(
              dimension: _flagSize,
              child: CustomPaint(
                painter: _DashedCirclePainter(colors.inkMuted),
                child: PressSurface(
                  fill: const Color(0x00000000),
                  shape: AppShape.circle,
                  look: PressLook.tint,
                  onPressed: () {
                    HomeTipScope.maybeOf(
                      context,
                    )?.targetTapped(HomeTip.servers);
                    showAddServerSheet(context);
                  },
                  child: Center(
                    child: GlyphIcon(
                      AppGlyphs.add,
                      size: 26,
                      color: colors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter(this.color);

  static const _dashes = 22;
  static const _width = 2.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(_width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = color.withValues(alpha: color.a * 0.6);
    const step = 2 * math.pi / _dashes;
    for (var dash = 0; dash < _dashes; dash++) {
      canvas.drawArc(bounds, dash * step, step * 0.58, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}
