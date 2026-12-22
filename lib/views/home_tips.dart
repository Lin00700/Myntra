import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/wsl.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HomeTip {
  purpose,
  routing,

  /// Above the list it points at, where it hides no server a tap would pick.
  servers(prefersAbove: true);

  const HomeTip({this.prefersAbove = false});

  final bool prefersAbove;
}

/// [wsl] is the Core's word on WSL, as [wslCoverageProvider] holds it: none
/// yet, or a guard that failed, promises nothing about WSL.
String homeTipMessage(
  BuildContext context,
  HomeTip tip, {
  required bool isDesktop,
  String wsl = '',
}) {
  final appLocalizations = context.appLocalizations;
  final base = appLocalizations.homeTipPurpose;
  final purpose = isDesktop
      ? appLocalizations.homeTipPurposeLanBlocked(base)
      : base;
  return switch (tip) {
    HomeTip.purpose when !system.isWindows => purpose,
    HomeTip.purpose when wsl == wslCovered =>
      appLocalizations.homeTipPurposeWithWsl(purpose),
    HomeTip.purpose when wsl == wslOutdated =>
      appLocalizations.homeTipPurposeWslOutdated(purpose),
    HomeTip.purpose => purpose,
    HomeTip.routing => appLocalizations.homeTipRouting,
    HomeTip.servers => appLocalizations.homeTipServers,
  };
}

/// Where each tip points, and the taps on those controls, shared by the home
/// column and the layer the tips are drawn in.
class HomeTipController extends ChangeNotifier {
  final _links = {for (final tip in HomeTip.values) tip: LayerLink()};
  final _keys = {
    for (final tip in HomeTip.values) tip: GlobalKey(debugLabel: tip.name),
  };

  ValueChanged<HomeTip>? _onTapped;

  LayerLink linkOf(HomeTip tip) => _links[tip]!;

  GlobalKey keyOf(HomeTip tip) => _keys[tip]!;

  void targetTapped(HomeTip tip) => _onTapped?.call(tip);

  /// The targets moved without the layer rebuilding, as when the column scrolls.
  void targetsMoved() => notifyListeners();
}

class HomeTipScope extends InheritedWidget {
  const HomeTipScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final HomeTipController controller;

  static HomeTipController? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<HomeTipScope>()?.controller;

  @override
  bool updateShouldNotify(HomeTipScope oldWidget) =>
      controller != oldWidget.controller;
}

/// A control a tip points at; a tap on it counts as having read that tip.
class HomeTipTarget extends StatefulWidget {
  const HomeTipTarget({super.key, required this.tip, required this.child});

  final HomeTip tip;
  final Widget child;

  @override
  State<HomeTipTarget> createState() => _HomeTipTargetState();
}

class _HomeTipTargetState extends State<HomeTipTarget> {
  Offset? _down;

  @override
  Widget build(BuildContext context) {
    final controller = HomeTipScope.maybeOf(context);
    if (controller == null) return widget.child;
    return CompositedTransformTarget(
      link: controller.linkOf(widget.tip),
      child: Listener(
        key: controller.keyOf(widget.tip),
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) => _down = event.position,
        onPointerUp: (event) {
          final down = _down;
          _down = null;
          if (down != null && (event.position - down).distance < kTouchSlop) {
            controller.targetTapped(widget.tip);
          }
        },
        onPointerCancel: (_) => _down = null,
        child: widget.child,
      ),
    );
  }
}

/// The first-run tips, one at a time beside the control each explains. They
/// take no input outside themselves, so the screen under them stays usable.
class HomeTipsLayer extends ConsumerStatefulWidget {
  const HomeTipsLayer({super.key, required this.controller});

  final HomeTipController controller;

  @override
  ConsumerState<HomeTipsLayer> createState() => _HomeTipsLayerState();
}

class _HomeTipsLayerState extends ConsumerState<HomeTipsLayer> {
  static const _gap = 8.0;
  static const _margin = 8.0;
  static const _maxWidth = 340.0;

  final _bubbleKey = GlobalKey();
  var _step = 0;
  _Placement? _placement;
  var _measureScheduled = false;

  HomeTip get _tip => HomeTip.values[_step];

  @override
  void initState() {
    super.initState();
    widget.controller
      .._onTapped = _onTargetTapped
      ..addListener(_scheduleMeasure);
  }

  @override
  void didUpdateWidget(HomeTipsLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller
        .._onTapped = null
        ..removeListener(_scheduleMeasure);
      widget.controller
        .._onTapped = _onTargetTapped
        ..addListener(_scheduleMeasure);
    }
  }

  @override
  void dispose() {
    widget.controller
      .._onTapped = null
      ..removeListener(_scheduleMeasure);
    super.dispose();
  }

  bool get _visible {
    final setting = ref.read(appSettingProvider);
    return !setting.homeTipsShown &&
        setting.acceptedDisclaimerVersion >= disclaimerVersion &&
        !system.isUnattended;
  }

  void _onTargetTapped(HomeTip tip) {
    if (tip == _tip && _visible) _next();
  }

  void _next() {
    if (_step == HomeTip.values.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _step++;
      _placement = _placement?.unmeasured;
    });
  }

  void _restart() {
    setState(() {
      _step = 0;
      _placement = _placement?.unmeasured;
    });
  }

  void _finish() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(homeTipsShown: true));
  }

  void _scheduleMeasure() {
    if (_measureScheduled || !_visible) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      _measure();
    });
  }

  void _measure() {
    if (!mounted) return;
    final layer = context.findRenderObject();
    final target = widget.controller
        .keyOf(_tip)
        .currentContext
        ?.findRenderObject();
    if (layer is! RenderBox ||
        target is! RenderBox ||
        !layer.hasSize ||
        !target.hasSize ||
        !target.attached) {
      return;
    }
    final rect = MatrixUtils.transformRect(
      target.getTransformTo(layer),
      Offset.zero & target.size,
    );
    final laidOut = _bubbleKey.currentContext?.size?.height;
    final height = laidOut ?? 0;
    final room = height + _gap + _margin;
    final spaceAbove = rect.top;
    final spaceBelow = layer.size.height - rect.bottom;
    final above = switch ((spaceAbove >= room, spaceBelow >= room)) {
      (true, true) => _tip.prefersAbove,
      (true, false) => true,
      (false, true) => false,
      (false, false) => spaceAbove > spaceBelow,
    };
    // Where neither side has room, the bubble overlaps its control rather
    // than leave the window.
    final top = above ? rect.top - _gap - height : rect.bottom + _gap;
    final clamped = top.clamp(
      _margin,
      math.max(_margin, layer.size.height - _margin - height),
    );
    final placement = _Placement(
      above: above,
      width: math.min(layer.size.width - _margin * 2, _maxWidth),
      dy: (above ? -_gap : _gap) + clamped - top,
      measured: laidOut != null,
    );
    if (placement != _placement) setState(() => _placement = placement);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeTipsReplayProvider, (_, _) => _restart());
    ref.listen(appSettingProvider.select((state) => state.homeTipsShown), (
      previous,
      shown,
    ) {
      if (previous == true && !shown) _restart();
    });
    ref.watch(
      appSettingProvider.select(
        (state) => (state.homeTipsShown, state.acceptedDisclaimerVersion),
      ),
    );
    if (!_visible) return const SizedBox.shrink();
    MediaQuery.sizeOf(context);
    _scheduleMeasure();
    final placement = _placement;
    final tip = _tip;
    return Stack(
      children: [
        if (placement != null)
          Positioned(
            left: 0,
            top: 0,
            width: placement.width,
            child: CompositedTransformFollower(
              link: widget.controller.linkOf(tip),
              showWhenUnlinked: false,
              targetAnchor: placement.above
                  ? Alignment.topCenter
                  : Alignment.bottomCenter,
              followerAnchor: placement.above
                  ? Alignment.bottomCenter
                  : Alignment.topCenter,
              offset: Offset(0, placement.dy),
              // Laid out unseen once, so it shows where its real height fits.
              child: Opacity(
                opacity: placement.measured ? 1 : 0,
                child: IgnorePointer(
                  ignoring: !placement.measured,
                  child: HomeTipBubble(
                    key: _bubbleKey,
                    message: homeTipMessage(
                      context,
                      tip,
                      isDesktop: system.isDesktop,
                      wsl: ref.watch(wslCoverageProvider),
                    ),
                    index: _step,
                    count: HomeTip.values.length,
                    pointsUp: !placement.above,
                    onNext: _next,
                    onSkip: _finish,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

@immutable
class _Placement {
  const _Placement({
    required this.above,
    required this.width,
    required this.dy,
    required this.measured,
  });

  final bool above;
  final double width;
  final double dy;
  final bool measured;

  _Placement get unmeasured =>
      _Placement(above: above, width: width, dy: dy, measured: false);

  @override
  bool operator ==(Object other) =>
      other is _Placement &&
      other.above == above &&
      other.width == width &&
      other.dy == dy &&
      other.measured == measured;

  @override
  int get hashCode => Object.hash(above, width, dy, measured);
}

class HomeTipBubble extends StatelessWidget {
  const HomeTipBubble({
    super.key,
    required this.message,
    required this.index,
    required this.count,
    required this.pointsUp,
    required this.onNext,
    required this.onSkip,
  });

  final String message;
  final int index;
  final int count;
  final bool pointsUp;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  static const _arrowSize = Size(16, 8);

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colors = SkyColors.of(context);
    final isLast = index == count - 1;
    final arrow = CustomPaint(
      size: _arrowSize,
      painter: _ArrowPainter(color: colors.primary, up: pointsUp),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pointsUp) arrow,
          DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.primary,
              shape: AppShape.all(18),
              shadows: [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Text(
                      message,
                      style: AppTextStyle.subheadline
                          .of(context)
                          .copyWith(color: colors.onPrimary),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${index + 1} / $count',
                          style: AppTextStyle.caption1
                              .of(context)
                              .copyWith(
                                color: colors.onPrimary.withValues(alpha: 0.7),
                              ),
                        ),
                      ),
                      if (!isLast)
                        _BubbleAction(
                          label: appLocalizations.homeTipSkip,
                          emphasized: false,
                          onPressed: onSkip,
                        ),
                      _BubbleAction(
                        label: isLast
                            ? appLocalizations.homeTipDone
                            : appLocalizations.homeTipNext,
                        emphasized: true,
                        onPressed: onNext,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!pointsUp) arrow,
        ],
      ),
    );
  }
}

class _BubbleAction extends StatelessWidget {
  const _BubbleAction({
    required this.label,
    required this.emphasized,
    required this.onPressed,
  });

  final String label;
  final bool emphasized;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = SkyColors.of(context).onPrimary;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 34,
        child: PressSurface(
          fill: const Color(0x00000000),
          shape: AppShape.full,
          look: PressLook.tint,
          foreground: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          onPressed: onPressed,
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              style: AppTextStyle.subheadline
                  .of(context, emphasized: emphasized)
                  .copyWith(color: foreground),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color, required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(size.width, 0));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.up != up;
}
