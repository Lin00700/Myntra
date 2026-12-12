import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_windows.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// The strip over a window's page that holds its controls.
const panelWindowTitleStrip = 28.0;

/// The part of a window a drag moves it by: the strip and the page's bar.
const _dragExtent = panelWindowTitleStrip + pageToolbarHeight;

/// How far each side of a window's edge a pointer resizes it.
const _grip = 5.0;
const _cornerGrip = 14.0;
const _radius = AppRadius.md;
const _lightSize = 12.0;
const _lightGap = 8.0;
const _lightsInset = 14.0;

/// Each light takes half the gap on either side into what a press hits.
const _lightReach = _lightGap / 2;

const _openDuration = Duration(milliseconds: 220);
const _closeDuration = Duration(milliseconds: 160);
const _minimizeDuration = Duration(milliseconds: 320);

enum _Leaving { none, closing, minimizing }

/// One window of the panel desktop: a frame that moves, resizes, minimizes
/// into the dock and zooms, around a navigator of the app's pages.
class PanelWindowView extends StatefulWidget {
  const PanelWindowView({
    super.key,
    required this.window,
    required this.windows,
    required this.serverId,
    required this.focused,
    required this.pageActive,
    required this.title,
    required this.pageBuilder,
    required this.dockTargetOf,
    required this.desktopPoint,
  });

  final PanelWindow window;
  final PanelWindows windows;

  /// The server the pages show; another one starts the window's pages over.
  final String serverId;
  final bool focused;

  /// Whether the desktop's page shows, which a window can only narrow.
  final bool pageActive;
  final String title;
  final WidgetBuilder pageBuilder;

  /// Where on the desktop the window shrinks into as it minimizes.
  final Rect? Function() dockTargetOf;

  /// Converts a pointer's global position to the desktop layer the frame's
  /// coordinates live in.
  final Offset Function(Offset global) desktopPoint;

  @override
  State<PanelWindowView> createState() => _PanelWindowViewState();
}

class _PanelWindowViewState extends State<PanelWindowView>
    with SingleTickerProviderStateMixin {
  late final _presence = AnimationController(vsync: this);
  var _leaving = _Leaving.none;
  Rect? _dockTarget;
  var _travelled = 0.0;
  Offset? _pointer;
  Duration? _pressedAt;
  Duration? _lastClick;

  PanelWindow get _window => widget.window;

  @override
  void initState() {
    super.initState();
    _presence.addStatusListener(_onPresence);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _sync();
      }
    });
  }

  @override
  void didUpdateWidget(PanelWindowView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _presence.dispose();
    super.dispose();
  }

  void _run(double target, Duration duration, _Leaving leaving) {
    final scaled = context.motionDuration(duration);
    if (leaving == _Leaving.minimizing || _leaving == _Leaving.minimizing) {
      _dockTarget = widget.dockTargetOf();
    }
    _leaving = leaving;
    // A window restored minimized is already there and must still go offstage.
    if (scaled == Duration.zero || _presence.value == target) {
      _presence.value = target;
      _onPresence(_presence.status);
      return;
    }
    // Only a controller run backwards ends dismissed, which takes a closed
    // window away and a minimized one off stage.
    if (target < _presence.value) {
      _presence.animateBack(
        target,
        duration: scaled,
        curve: Curves.easeOutCubic,
      );
      return;
    }
    _presence.animateTo(target, duration: scaled, curve: Curves.easeOutCubic);
  }

  void _sync() {
    if (_window.isClosing) {
      if (_leaving != _Leaving.closing) {
        _run(0, _closeDuration, _Leaving.closing);
      }
      return;
    }
    if (_window.isMinimized) {
      if (_leaving != _Leaving.minimizing) {
        _run(0, _minimizeDuration, _Leaving.minimizing);
      }
      return;
    }
    if (_presence.value < 1 && _presence.status != AnimationStatus.forward) {
      final fromDock = _leaving == _Leaving.minimizing;
      _run(
        1,
        fromDock ? _minimizeDuration : _openDuration,
        fromDock ? _Leaving.minimizing : _Leaving.none,
      );
    }
  }

  void _onPresence(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _window.isClosing) {
      final (windows, window) = (widget.windows, _window);
      final scheduler = SchedulerBinding.instance;
      // With animations off a close settles in the build that started it.
      if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
        scheduler.addPostFrameCallback((_) => windows.remove(window));
      } else {
        windows.remove(window);
      }
      return;
    }
    if (status == AnimationStatus.completed) {
      _leaving = _Leaving.none;
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _focus() => widget.windows.focus(_window);

  void _onDragStart(DragStartDetails details) {
    _travelled = 0;
    _pointer = details.globalPosition;
    _pressedAt = details.sourceTimeStamp;
    _focus();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _travelled += details.delta.distance;
    _pointer = details.globalPosition;
    widget.windows.move(_window, details.delta);
    widget.windows.previewSnap(widget.desktopPoint(details.globalPosition));
  }

  /// A click on the title strip that went nowhere counts toward a double
  /// click, which zooms the window as macOS does.
  void _onDragEnd(DragEndDetails details) {
    final pointer = _pointer;
    _pointer = null;
    if (_travelled > kTouchSlop) {
      if (pointer != null) {
        widget.windows.dropSnap(_window, widget.desktopPoint(pointer));
      } else {
        widget.windows.cancelSnap();
      }
      _lastClick = null;
      return;
    }
    widget.windows.cancelSnap();
    final now = _pressedAt;
    final last = _lastClick;
    if (now != null && last != null && now - last <= kDoubleTapTimeout) {
      _lastClick = null;
      widget.windows.toggleZoom(_window);
      return;
    }
    _lastClick = now;
  }

  Matrix4 _transformFor(double t, Size size) {
    final center = size.center(Offset.zero);
    final target = _dockTarget;
    if (_leaving == _Leaving.minimizing && target != null) {
      final frame = _window.frame.value;
      final local = target.center - frame.topLeft + const Offset(_grip, _grip);
      final end = (target.width / size.width).clamp(0.04, 1.0);
      final scale = lerpDouble(end, 1, t)!;
      final at = Offset.lerp(local, center, t)!;
      return Matrix4.identity()
        ..translateByDouble(at.dx, at.dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-center.dx, -center.dy, 0, 1);
    }
    final scale = lerpDouble(0.94, 1, t)!;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }

  Widget _buildFrame(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = colorScheme.brightness == Brightness.dark;
    final shadowColor = colorScheme.shadow;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const RoundedSuperellipseBorder(borderRadius: _radius),
              shadows: [
                BoxShadow(
                  color: shadowColor.withValues(
                    alpha: widget.focused ? 0.34 : 0.18,
                  ),
                  blurRadius: widget.focused ? 44 : 22,
                  offset: Offset(0, widget.focused ? 20 : 8),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: ClipRSuperellipse(
            borderRadius: _radius,
            child: ColoredBox(
              color: SurfaceLevel.page.colorOf(colorScheme),
              child: RawGestureDetector(
                gestures: {
                  _TitleDragRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        _TitleDragRecognizer
                      >(
                        () => _TitleDragRecognizer(debugOwner: this),
                        (recognizer) => recognizer
                          ..dragStartBehavior = DragStartBehavior.down
                          ..onStart = _onDragStart
                          ..onUpdate = _onDragUpdate
                          ..onEnd = _onDragEnd,
                      ),
                },
                child: _WindowContent(
                  key: ValueKey(widget.serverId),
                  window: _window,
                  focused: widget.focused,
                  pageBuilder: widget.pageBuilder,
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: RoundedSuperellipseBorder(
                  borderRadius: _radius,
                  side: BorderSide(
                    color: (dark ? Colors.white : Colors.black).withValues(
                      alpha: dark ? 0.14 : 0.1,
                    ),
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          right: 0,
          height: panelWindowTitleStrip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onPanStart: _onDragStart,
            onPanUpdate: _onDragUpdate,
            onPanEnd: _onDragEnd,
          ),
        ),
        Positioned(
          left: _lightsInset - _lightReach,
          top: (panelWindowTitleStrip - _lightSize) / 2 + 2 - _lightReach,
          child: _TrafficLights(
            active: widget.focused,
            onClose: () => widget.windows.close(_window),
            onMinimize: () => widget.windows.minimize(_window),
            onZoom: () => widget.windows.toggleZoom(_window),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildGrips() {
    Widget grip(Alignment alignment, MouseCursor cursor) {
      final horizontal = alignment.x == 0;
      final vertical = alignment.y == 0;
      return Positioned(
        left: alignment.x > 0 ? null : (horizontal ? _cornerGrip : 0),
        right: alignment.x < 0 ? null : (horizontal ? _cornerGrip : 0),
        top: alignment.y > 0 ? null : (vertical ? _cornerGrip : 0),
        bottom: alignment.y < 0 ? null : (vertical ? _cornerGrip : 0),
        width: horizontal ? null : (vertical ? _grip * 2 : _cornerGrip),
        height: vertical ? null : (horizontal ? _grip * 2 : _cornerGrip),
        child: MouseRegion(
          cursor: cursor,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onPanStart: (_) => _focus(),
            onPanUpdate: (details) =>
                widget.windows.resize(_window, alignment, details.delta),
          ),
        ),
      );
    }

    return [
      grip(Alignment.centerLeft, SystemMouseCursors.resizeLeftRight),
      grip(Alignment.centerRight, SystemMouseCursors.resizeLeftRight),
      grip(Alignment.topCenter, SystemMouseCursors.resizeUpDown),
      grip(Alignment.bottomCenter, SystemMouseCursors.resizeUpDown),
      grip(Alignment.topLeft, SystemMouseCursors.resizeUpLeftDownRight),
      grip(Alignment.bottomRight, SystemMouseCursors.resizeUpLeftDownRight),
      grip(Alignment.topRight, SystemMouseCursors.resizeUpRightDownLeft),
      grip(Alignment.bottomLeft, SystemMouseCursors.resizeUpRightDownLeft),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hidden = _window.isMinimized && _presence.isDismissed;
    final interactive = _window.isShown;
    final body = Offstage(
      offstage: hidden,
      child: TickerMode(
        enabled: !hidden,
        child: PageActivityScope(
          isActive: widget.pageActive && !hidden,
          child: ExcludeFocus(
            excluding: !interactive,
            child: IgnorePointer(
              ignoring: !interactive,
              child: Semantics(
                container: true,
                label: widget.title,
                explicitChildNodes: true,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(_grip),
                        child: Listener(
                          onPointerDown: (_) => _focus(),
                          child: RepaintBoundary(child: _buildFrame(context)),
                        ),
                      ),
                    ),
                    if (!_window.isZoomed) ..._buildGrips(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return ValueListenableBuilder(
      valueListenable: _window.frame,
      builder: (context, frame, child) =>
          Positioned.fromRect(rect: frame.inflate(_grip), child: child!),
      child: AnimatedBuilder(
        animation: _presence,
        builder: (context, child) {
          final t = _presence.value.clamp(0.0, 1.0);
          final size = _window.frame.value.inflate(_grip).size;
          return Opacity(
            opacity: _leaving == _Leaving.minimizing
                ? Curves.easeOut.transform(t * 0.6 + 0.4)
                : t,
            child: Transform(
              transform: t == 1 ? Matrix4.identity() : _transformFor(t, size),
              child: child,
            ),
          );
        },
        child: body,
      ),
    );
  }
}

/// The window's pages for one server, on a navigator of their own so what
/// they push stays in the window.
class _WindowContent extends StatefulWidget {
  const _WindowContent({
    super.key,
    required this.window,
    required this.focused,
    required this.pageBuilder,
  });

  final PanelWindow window;
  final bool focused;
  final WidgetBuilder pageBuilder;

  @override
  State<_WindowContent> createState() => _WindowContentState();
}

class _WindowContentState extends State<_WindowContent> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _sheets = _SheetObserver(widget.window);
  final _scope = FocusScopeNode(debugLabel: 'panel window');

  @override
  void initState() {
    super.initState();
    widget.window.attachNavigator(_navigatorKey);
    if (widget.focused) {
      _takeKeys();
    }
  }

  @override
  void didUpdateWidget(_WindowContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focused && !oldWidget.focused) {
      _takeKeys();
    }
  }

  @override
  void dispose() {
    widget.window
      ..detachNavigator(_navigatorKey)
      ..sheetsUp = 0;
    _scope.dispose();
    super.dispose();
  }

  void _takeKeys() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.focused && !_scope.hasFocus) {
        _scope.requestFocus();
      }
    });
  }

  Route<void> _firstRoute() => PageRouteBuilder<void>(
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => widget.pageBuilder(context),
  );

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final scrolling = ScrollConfiguration.of(context);
    const top = EdgeInsets.only(top: panelWindowTitleStrip);
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return FocusScope(
          node: _scope,
          child: PanelInWindow(
            child: ViewScope(
              size: size,
              isMobile: false,
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  size: size,
                  padding: top,
                  viewPadding: top,
                  viewInsets: EdgeInsets.zero,
                  systemGestureInsets: EdgeInsets.zero,
                ),
                child: BottomInsetScope(
                  inset: 0,
                  child: ScrollConfiguration(
                    // A mouse drags the window by its bar as on macOS, where
                    // only the wheel and trackpad scroll a page.
                    behavior: scrolling.copyWith(
                      dragDevices: {...scrolling.dragDevices}
                        ..remove(PointerDeviceKind.mouse),
                    ),
                    child: HeroControllerScope.none(
                      child: Navigator(
                        key: _navigatorKey,
                        observers: [_sheets],
                        onGenerateInitialRoutes: (_, _) => [_firstRoute()],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Keeps [PanelWindow.sheetsUp] to the popups over the window's pages.
class _SheetObserver extends NavigatorObserver {
  _SheetObserver(this.window);

  final PanelWindow window;

  void _count(Route<Object?>? route, int by) {
    if (route is PopupRoute) {
      window.sheetsUp = math.max(0, window.sheetsUp + by);
    }
  }

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) =>
      _count(route, 1);

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) =>
      _count(route, -1);

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) =>
      _count(route, -1);

  @override
  void didReplace({Route<Object?>? newRoute, Route<Object?>? oldRoute}) {
    _count(oldRoute, -1);
    _count(newRoute, 1);
  }
}

/// A pan that only starts on the window's title strip and page bar, with the
/// primary button.
class _TitleDragRecognizer extends PanGestureRecognizer {
  _TitleDragRecognizer({super.debugOwner});

  @override
  bool isPointerAllowed(PointerEvent event) =>
      event.localPosition.dy <= _dragExtent && super.isPointerAllowed(event);
}

const _closeColor = Color(0xFFFF5F57);
const _minimizeColor = Color(0xFFFEBC2E);
const _zoomColor = Color(0xFF28C840);

enum _Light { close, minimize, zoom }

/// Close, minimize and zoom, in macOS's colors while the window is in front
/// or a pointer is over them, their marks showing under the pointer.
class _TrafficLights extends StatefulWidget {
  const _TrafficLights({
    required this.active,
    required this.onClose,
    required this.onMinimize,
    required this.onZoom,
  });

  final bool active;
  final VoidCallback onClose;
  final VoidCallback onMinimize;
  final VoidCallback onZoom;

  @override
  State<_TrafficLights> createState() => _TrafficLightsState();
}

class _TrafficLightsState extends State<_TrafficLights> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final lit = widget.active || _hovered;
    final off = colorScheme.onSurface.withValues(alpha: 0.16);
    Widget light(_Light light, VoidCallback onPressed, String label) {
      final color = switch (light) {
        _Light.close => _closeColor,
        _Light.minimize => _minimizeColor,
        _Light.zoom => _zoomColor,
      };
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          onTap: onPressed,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.all(_lightReach),
            child: SizedBox.square(
              dimension: _lightSize,
              child: CustomPaint(
                painter: _LightPainter(
                  light: light,
                  fill: lit ? color : off,
                  mark: _hovered,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          light(_Light.close, widget.onClose, appLocalizations.close),
          light(_Light.minimize, widget.onMinimize, appLocalizations.minimize),
          light(_Light.zoom, widget.onZoom, appLocalizations.panelDesktopZoom),
        ],
      ),
    );
  }
}

class _LightPainter extends CustomPainter {
  const _LightPainter({
    required this.light,
    required this.fill,
    required this.mark,
  });

  final _Light light;
  final Color fill;
  final bool mark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas
      ..drawCircle(center, radius, Paint()..color = fill)
      ..drawCircle(
        center,
        radius - 0.25,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = const Color(0x1F000000),
      );
    if (!mark) {
      return;
    }
    final ink = Paint()
      ..color = const Color(0x99000000)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    final reach = radius * 0.42;
    switch (light) {
      case _Light.close:
        canvas
          ..drawLine(
            center + Offset(-reach, -reach),
            center + Offset(reach, reach),
            ink,
          )
          ..drawLine(
            center + Offset(reach, -reach),
            center + Offset(-reach, reach),
            ink,
          );
      case _Light.minimize:
        canvas.drawLine(
          center + Offset(-reach * 1.2, 0),
          center + Offset(reach * 1.2, 0),
          ink,
        );
      case _Light.zoom:
        final arrow = Paint()..color = ink.color;
        final edge = reach * 1.25;
        canvas
          ..drawPath(
            Path()
              ..moveTo(center.dx - edge, center.dy + edge * 0.35)
              ..lineTo(center.dx - edge, center.dy - edge)
              ..lineTo(center.dx + edge * 0.35, center.dy - edge)
              ..close(),
            arrow,
          )
          ..drawPath(
            Path()
              ..moveTo(center.dx + edge, center.dy - edge * 0.35)
              ..lineTo(center.dx + edge, center.dy + edge)
              ..lineTo(center.dx - edge * 0.35, center.dy + edge)
              ..close(),
            arrow,
          );
    }
  }

  @override
  bool shouldRepaint(_LightPainter oldDelegate) =>
      oldDelegate.light != light ||
      oldDelegate.fill != fill ||
      oldDelegate.mark != mark;
}
