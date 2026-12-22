import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/world_map.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/node_exits.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/home_map_layout.dart';
import 'package:fl_clash/views/home_protection.dart';
import 'package:fl_clash/views/home_route.dart';
import 'package:fl_clash/views/home_servers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the map puts this machine.
GeoSpot Function() locateDevice = () => deviceSpot(
  now: DateTime.now(),
  region: WidgetsBinding.instance.platformDispatcher.locale.countryCode,
);

/// The world as dots, with the way from this machine through every server to
/// the exit drawn over it, and a flag for each other country with servers.
class HomeMap extends ConsumerStatefulWidget {
  const HomeMap({
    super.key,
    required this.status,
    required this.size,
    required this.inset,
  });

  final ValueListenable<GuardStatus?> status;
  final Size size;

  /// What of [size] is under the bar above and the card below.
  final EdgeInsets inset;

  @override
  ConsumerState<HomeMap> createState() => _HomeMapState();
}

class _HomeMapState extends ConsumerState<HomeMap> {
  static const _moveDuration = Duration(milliseconds: 700);

  /// From a pin's middle to the edge, with its label under it.
  static const _pinRoom = EdgeInsets.fromLTRB(44, 44, 44, 60);

  Size? _laidOut;

  @override
  Widget build(BuildContext context) {
    final places = ref.watch(serverPlacesProvider);
    final exits = ref.watch(nodeExitsProvider);
    final stops = watchRoute(ref);
    final passed = {for (final stop in stops) stop.country};
    final others = <String, List<ServerPlace>>{};
    final spots = <String, GeoSpot>{};
    for (final place in places) {
      final country = placeCountry(place, exits);
      final spot = countrySpot(country);
      if (country == null || spot == null || passed.contains(country)) continue;
      (others[country] ??= []).add(place);
      spots[country] = spot;
    }
    final scene = MapScene.layOut(
      route: [locateDevice(), for (final stop in stops) stop.spot],
      others: spots,
      frame: _pinRoom.deflateRect(
        widget.inset.deflateRect(Offset.zero & widget.size),
      ),
      size: widget.size,
    );
    final resized = _laidOut != widget.size;
    _laidOut = widget.size;
    return ValueListenableBuilder<GuardStatus?>(
      valueListenable: widget.status,
      builder: (context, status, _) => Consumer(
        builder: (context, ref, _) {
          final protection = HomeProtection.read(
            ref.watch,
            context.appLocalizations,
            status,
          );
          return TweenAnimationBuilder<MapScene>(
            tween: _SceneTween(end: scene),
            duration: resized
                ? Duration.zero
                : context.motionDuration(_moveDuration),
            curve: Curves.easeInOutCubic,
            builder: (context, scene, _) => _Picture(
              scene: scene,
              fade: widget.inset,
              stops: stops,
              others: others,
              protection: protection,
            ),
          );
        },
      ),
    );
  }
}

class _SceneTween extends Tween<MapScene> {
  _SceneTween({super.end});

  @override
  MapScene lerp(double t) => MapScene.lerp(begin!, end!, t);
}

class _Picture extends StatelessWidget {
  const _Picture({
    required this.scene,
    required this.fade,
    required this.stops,
    required this.others,
    required this.protection,
  });

  static const _badge = 42.0;

  final MapScene scene;
  final EdgeInsets fade;
  final List<RouteStop> stops;
  final Map<String, List<ServerPlace>> others;
  final HomeProtection protection;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final route = scene.route;
    final path = routePath(route);
    final line = switch (protection.tone) {
      ProtectionTone.idle => colors.inkMuted,
      ProtectionTone.busy => colors.primary,
      ProtectionTone.on => colors.accent,
      ProtectionTone.danger => colors.danger,
    };
    final badge = route.length > 1
        ? archMiddle(route[0], route[1])
        : route.first - const Offset(0, 58);
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _LandPainter(
                camera: scene.camera,
                color: colors.land,
                fade: fade,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: _RouteLine(path: path, color: line, tone: protection.tone),
          ),
        ),
        for (final MapEntry(key: country, value: point) in scene.others.entries)
          if (others[country] case final places?)
            _at(
              point,
              _CountryPin.size,
              _CountryPin(
                key: ValueKey(country),
                country: country,
                places: places,
              ),
            ),
        _at(route.first, _HomePin.size, const _HomePin()),
        for (final (index, stop) in stops.indexed) ...[
          _at(
            route[index + 1],
            _StopPin.size,
            _StopPin(
              stop: stop,
              ring: protection.tone == ProtectionTone.idle
                  ? colors.primary
                  : line,
            ),
          ),
          if (stops.length > 1 && stop.label.isNotEmpty)
            _StopLabel(point: route[index + 1], label: stop.label),
        ],
        _at(badge, _badge, StateBadge(protection: protection, size: _badge)),
      ],
    );
  }

  static Widget _at(Offset point, double size, Widget child) => Positioned(
    left: point.dx - size / 2,
    top: point.dy - size / 2,
    width: size,
    height: size,
    child: child,
  );
}

class _LandPainter extends CustomPainter {
  const _LandPainter({
    required this.camera,
    required this.color,
    required this.fade,
  });

  static const _step = 14.0;
  static const _rowStep = _step * 0.866;
  static const _dot = 7.4;
  static const _fadeLength = 56.0;

  final MapCamera camera;
  final Color color;
  final EdgeInsets fade;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = _dot
      ..strokeCap = StrokeCap.round;
    final columns = (size.width / _step).ceil() + 1;
    final row = Float32List(columns * 2);
    var odd = false;
    for (var y = _rowStep / 2; y < size.height; y += _rowStep) {
      odd = !odd;
      final left = odd ? _step / 2 : 0.0;
      final start = camera.spotAt(Offset(left, y));
      var count = 0;
      for (var x = left, column = 0; x < size.width; x += _step, column++) {
        final longitude = start.longitude + column * _step / camera.scale;
        // The world is drawn once, however wide the window.
        if ((longitude - camera.spot.longitude).abs() > 180) continue;
        if (!isLand(start.latitude, longitude)) continue;
        row[count++] = x;
        row[count++] = y;
      }
      if (count == 0) continue;
      final edge = math.min(
        (y - fade.top + _fadeLength * 0.7) / _fadeLength,
        (size.height - fade.bottom + _fadeLength * 0.7 - y) / _fadeLength,
      );
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(row, 0, count),
        paint..color = color.withValues(alpha: color.a * edge.clamp(0, 1)),
      );
    }
  }

  @override
  bool shouldRepaint(_LandPainter oldDelegate) =>
      oldDelegate.camera != camera ||
      oldDelegate.color != color ||
      oldDelegate.fade != fade;
}

/// The way the traffic takes. It flows out while connected, faster the more
/// goes over it, and stops with the page that shows it.
class _RouteLine extends ConsumerStatefulWidget {
  const _RouteLine({
    required this.path,
    required this.color,
    required this.tone,
  });

  final Path path;
  final Color color;
  final ProtectionTone tone;

  @override
  ConsumerState<_RouteLine> createState() => _RouteLineState();
}

class _RouteLineState extends ConsumerState<_RouteLine> {
  /// A timer rather than a ticker: this runs for as long as the page is up,
  /// and what waits for the tickers to stop would wait for good.
  static const _tick = Duration(milliseconds: 33);

  final _travelled = ValueNotifier(0.0);
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _travelled.dispose();
    super.dispose();
  }

  void _run(bool flows) {
    if (flows == (_timer != null)) return;
    _timer?.cancel();
    _timer = flows
        ? Timer.periodic(
            _tick,
            (_) => _travelled.value +=
                _pace() * _tick.inMilliseconds / Duration.millisecondsPerSecond,
          )
        : null;
  }

  /// Pixels a second: a stroll when idle, a run at a few megabytes.
  double _pace() {
    final place = ref.read(selectedPlaceProvider)?.place;
    final speeds = ref.read(nodeSpeedsProvider);
    var bytes = 0;
    for (final node in place?.nodes ?? const <Proxy>[]) {
      if (speeds[node.name] case final speed?) {
        bytes += (speed.up + speed.down).toInt();
      }
    }
    return 34 + 26 * math.log(1 + bytes / 1024) / math.ln10;
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.tone == ProtectionTone.busy;
    final on = widget.tone == ProtectionTone.on;
    _run(
      (busy || on) &&
          !context.disableAnimations &&
          PageActivityScope.isActiveOf(context) &&
          TickerMode.valuesOf(context).enabled &&
          ref.watch(appVisibleProvider),
    );
    final colors = SkyColors.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _LinePainter(
            path: widget.path,
            casing: colors.paper.withValues(alpha: 0.8),
            color: widget.color,
            dotted: !on,
            still: !busy,
          ),
        ),
        if (busy || on)
          RepaintBoundary(
            child: CustomPaint(
              painter: _FlowPainter(
                path: widget.path,
                travelled: _travelled,
                color: on ? colors.onPrimary : widget.color,
                dotted: !on,
              ),
            ),
          ),
      ],
    );
  }
}

const _lineWidth = 6.0;
const _dotGap = 14.0;

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.path,
    required this.casing,
    required this.color,
    required this.dotted,
    required this.still,
  });

  final Path path;
  final Color casing;
  final Color color;
  final bool dotted;
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      path,
      stroke
        ..strokeWidth = _lineWidth + 6
        ..color = casing,
    );
    if (dotted) {
      if (still) _paintDots(canvas, path, 0, color);
      return;
    }
    canvas.drawPath(
      path,
      stroke
        ..strokeWidth = _lineWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.casing != casing ||
      oldDelegate.color != color ||
      oldDelegate.dotted != dotted ||
      oldDelegate.still != still;
}

void _paintDots(Canvas canvas, Path path, double shift, Color color) {
  final points = <Offset>[
    for (final metric in path.computeMetrics())
      for (var at = shift % _dotGap; at < metric.length; at += _dotGap)
        ?metric.getTangentForOffset(at)?.position,
  ];
  canvas.drawPoints(
    ui.PointMode.points,
    points,
    Paint()
      ..strokeWidth = _lineWidth - 0.5
      ..strokeCap = StrokeCap.round
      ..color = color,
  );
}

class _FlowPainter extends CustomPainter {
  _FlowPainter({
    required this.path,
    required this.travelled,
    required this.color,
    required this.dotted,
  }) : super(repaint: travelled);

  static const _dash = 11.0;
  static const _dashGap = 30.0;

  final Path path;
  final ValueListenable<double> travelled;
  final Color color;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    if (dotted) {
      _paintDots(canvas, path, travelled.value, color);
      return;
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (final metric in path.computeMetrics()) {
      for (
        var at = travelled.value % _dashGap - _dash;
        at < metric.length;
        at += _dashGap
      ) {
        canvas.drawPath(
          metric.extractPath(
            math.max(at, 0),
            math.min(at + _dash, metric.length),
          ),
          stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_FlowPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.color != color ||
      oldDelegate.dotted != dotted;
}

/// This machine, roughly where its clock puts it.
class _HomePin extends StatelessWidget {
  const _HomePin();

  static const size = 46.0;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final label = context.appLocalizations.youAreHere;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        label: label,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.primary,
            shape: AppShape.circle.copyWith(
              side: BorderSide(color: colors.paper, width: 3),
            ),
            shadows: _pinShadow(colors),
          ),
          child: Center(
            child: GlyphIcon(
              AppGlyphs.devices,
              size: 24,
              color: colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

List<BoxShadow> _pinShadow(SkyColors colors) => [
  BoxShadow(
    color: colors.shadow.withValues(alpha: colors.shadow.a * 3),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
];

/// A server on the way; a press offers the protocols of the place in use.
class _StopPin extends ConsumerWidget {
  const _StopPin({required this.stop, required this.ring});

  static const size = 58.0;
  static const _ring = 5.0;

  final RouteStop stop;
  final Color ring;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spoken = [
      if (stop.label.isNotEmpty) stop.label,
      ?stop.country,
    ].join('\n');
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: spoken,
        excludeSemantics: true,
        child: Builder(
          builder: (context) => PressSurface(
            fill: ring,
            shape: AppShape.circle,
            look: PressLook.tint,
            onPressed: () {
              if (ref.read(selectedPlaceProvider)?.place case final place?) {
                pressPlace(context, ref, place);
              }
            },
            child: Center(
              child: FlagDisc(country: stop.country, size: size - _ring * 2),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopLabel extends StatelessWidget {
  const _StopLabel({required this.point, required this.label});

  static const _width = MapScene.stopGap - 12;

  final Offset point;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    return Positioned(
      left: point.dx - _width / 2,
      top: point.dy + _StopPin.size / 2 + 5,
      width: _width,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: Center(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.paper.withValues(alpha: 0.86),
                shape: AppShape.full,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.caption1
                      .of(context, emphasized: true)
                      .copyWith(color: colors.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A country off the route. A press moves to its place, or offers them where
/// it has several.
class _CountryPin extends ConsumerWidget {
  const _CountryPin({super.key, required this.country, required this.places});

  static const size = 40.0;

  final String country;
  final List<ServerPlace> places;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spoken = places.map((place) => place.label).join('\n');
    return Tooltip(
      message: spoken,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: spoken,
        excludeSemantics: true,
        child: Builder(
          builder: (context) => PressSurface(
            fill: SkyColors.of(context).paper,
            shape: AppShape.circle,
            look: PressLook.tint,
            onPressed: () => places.length == 1
                ? pressPlace(context, ref, places.single)
                : openPlaces(context, places),
            child: Center(
              child: FlagDisc(country: country, size: size - 5),
            ),
          ),
        ),
      ),
    );
  }
}

/// The state in one mark, over the first leg of the way.
class StateBadge extends StatelessWidget {
  const StateBadge({super.key, required this.protection, required this.size});

  final HomeProtection protection;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final color = protection.badgeAlerts
        ? colors.danger
        : switch (protection.tone) {
            ProtectionTone.on => colors.accent,
            ProtectionTone.danger => colors.danger,
            ProtectionTone.idle || ProtectionTone.busy => colors.inkMuted,
          };
    return Tooltip(
      message: protection.spoken,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: protection.spoken,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.paper,
            shape: AppShape.circle.copyWith(
              side: BorderSide(color: color, width: 2),
            ),
            shadows: _pinShadow(colors),
          ),
          child: Center(
            child: GlyphIcon(protection.badge, size: size * 0.56, color: color),
          ),
        ),
      ),
    );
  }
}
