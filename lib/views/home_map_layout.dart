import 'dart:math' as math;
import 'dart:ui';

import 'package:fl_clash/common/world_map.dart';
import 'package:flutter/foundation.dart';

/// Which part of the world shows, and how large: [center] is the pixel that
/// [spot] falls on and [scale] the pixels in a degree of longitude.
@immutable
class MapCamera {
  const MapCamera({
    required this.spot,
    required this.center,
    required this.scale,
  });

  /// Holds all of [spots] inside [frame] with some of the world around them,
  /// going the short way round between one and the next.
  factory MapCamera.fit(List<GeoSpot> spots, Rect frame, Size size) {
    var west = spots.first.longitude;
    var east = west;
    var south = spots.first.latitude;
    var north = south;
    var last = west;
    for (final spot in spots.skip(1)) {
      last += longitudeStep(last, spot.longitude);
      west = math.min(west, last);
      east = math.max(east, last);
      south = math.min(south, spot.latitude);
      north = math.max(north, spot.latitude);
    }
    final widest = size.width / 360;
    final closest = math.max(
      widest,
      math.min(frame.width / _leastWidth, frame.height / _leastHeight),
    );
    return MapCamera(
      spot: (
        latitude: ((south + north) / 2).clamp(-30, 50),
        longitude: longitudeStep(0, (west + east) / 2),
      ),
      center: frame.center,
      scale: math
          .min(
            frame.width / math.max(east - west, 1),
            frame.height / math.max(north - south, 1) / stretch,
          )
          .clamp(widest, closest),
    );
  }

  factory MapCamera.lerp(MapCamera from, MapCamera to, double t) => MapCamera(
    spot: (
      latitude: lerpDouble(from.spot.latitude, to.spot.latitude, t)!,
      longitude:
          from.spot.longitude +
          longitudeStep(from.spot.longitude, to.spot.longitude) * t,
    ),
    center: Offset.lerp(from.center, to.center, t)!,
    scale: lerpDouble(from.scale, to.scale, t)!,
  );

  /// A degree of latitude against one of longitude.
  static const stretch = 1.2;
  static const _leastWidth = 84.0;
  static const _leastHeight = 58.0 * stretch;

  final GeoSpot spot;
  final Offset center;
  final double scale;

  Offset project(GeoSpot place) =>
      center +
      Offset(
        longitudeStep(spot.longitude, place.longitude) * scale,
        (spot.latitude - place.latitude) * scale * stretch,
      );

  GeoSpot spotAt(Offset point) => (
    latitude: spot.latitude - (point.dy - center.dy) / (scale * stretch),
    longitude: spot.longitude + (point.dx - center.dx) / scale,
  );

  @override
  bool operator ==(Object other) =>
      other is MapCamera &&
      other.spot == spot &&
      other.center == center &&
      other.scale == scale;

  @override
  int get hashCode => Object.hash(spot, center, scale);
}

/// Where everything on the map stands.
@immutable
class MapScene {
  const MapScene({
    required this.camera,
    required this.route,
    required this.others,
  });

  /// Sets out the [route], this machine first, and the [others] around it. A
  /// stop whose place nobody knows goes between its neighbours, and those too
  /// close to tell apart are moved until their pins stand clear.
  factory MapScene.layOut({
    required List<GeoSpot?> route,
    required Map<String, GeoSpot> others,
    required Rect frame,
    required Size size,
  }) {
    final camera = MapCamera.fit(route.nonNulls.toList(), frame, size);
    final wanted = [
      for (final spot in route) spot == null ? null : camera.project(spot),
    ];
    for (var index = 1; index < wanted.length; index++) {
      if (wanted[index] != null) continue;
      final next = wanted.indexWhere((point) => point != null, index);
      wanted[index] = next < 0
          ? wanted[index - 1]
          : Offset.lerp(
              wanted[index - 1],
              wanted[next],
              1 / (next - index + 1),
            );
    }
    final near = [
      for (final MapEntry(key: code, value: spot) in others.entries)
        if (camera.project(spot) case final point when frame.contains(point))
          (code, point),
    ];
    final placed = spreadPins(
      [...wanted.nonNulls, for (final (_, point) in near) point],
      apart: math.min(stopGap, frame.width / math.max(1, wanted.length - 1)),
      stops: wanted.length,
      frame: frame,
    );
    final stops = placed.sublist(0, wanted.length);
    final way = [
      for (final metric in routePath(stops).computeMetrics())
        for (var at = 0.0; at < metric.length; at += _lineRoom / 3)
          ?metric.getTangentForOffset(at)?.position,
    ];
    return MapScene(
      camera: camera,
      route: stops,
      // One on the line would pass for a stop.
      others: {
        for (final (index, (code, _)) in near.indexed)
          if (placed[wanted.length + index] case final pin
              when way.every((point) => (point - pin).distance > _lineRoom))
            code: pin,
      },
    );
  }

  /// A pin new to the map comes in with the land it stands on.
  factory MapScene.lerp(MapScene from, MapScene to, double t) {
    final turn = longitudeStep(
      from.camera.spot.longitude,
      to.camera.spot.longitude,
    );
    Offset move(Offset? was, Offset point) {
      final place = to.camera.spotAt(point);
      // Counted along the turn the map makes, so none goes round the world.
      final start =
          from.camera.center +
          Offset(
                place.longitude - to.camera.spot.longitude + turn,
                (from.camera.spot.latitude - place.latitude) *
                    MapCamera.stretch,
              ) *
              from.camera.scale;
      final stays = was != null && (was - start).distance < stopGap;
      return Offset.lerp(stays ? was : start, point, t)!;
    }

    return MapScene(
      camera: MapCamera.lerp(from.camera, to.camera, t),
      route: [
        for (final (index, point) in to.route.indexed)
          move(from.route.elementAtOrNull(index), point),
      ],
      others: {
        for (final MapEntry(key: code, value: point) in to.others.entries)
          code: move(from.others[code], point),
      },
    );
  }

  static const stopGap = 136.0;
  static const _lineRoom = 42.0;

  final MapCamera camera;
  final List<Offset> route;
  final Map<String, Offset> others;

  @override
  bool operator ==(Object other) =>
      other is MapScene &&
      other.camera == camera &&
      listEquals(other.route, route) &&
      mapEquals(other.others, others);

  @override
  int get hashCode =>
      Object.hash(camera, Object.hashAll(route), Object.hashAll(others.values));
}

/// Moves pins as little as keeps them clear of each other inside [frame]: the
/// first [stops] of them [apart], leaving room for the line between, and the
/// rest just off each other's edge.
List<Offset> spreadPins(
  List<Offset> pins, {
  required double apart,
  required int stops,
  required Rect frame,
}) {
  const rounds = 90;
  const edge = 54.0;
  final placed = [...pins];
  for (var round = 0; round < rounds; round++) {
    var moved = false;
    for (var a = 0; a < placed.length; a++) {
      for (var b = a + 1; b < placed.length; b++) {
        final least = b < stops ? apart : edge;
        final gap = placed[b] - placed[a];
        final distance = gap.distance;
        if (distance >= least - 0.5) continue;
        // Stops line up in the order they are passed, side by side, so the
        // arches between them stay open and their labels clear.
        final way = b < stops
            ? Offset(gap.dx < -least * 0.4 ? -1 : 1, 0)
            : distance < 0.01
            ? Offset.fromDirection(1.2 + b * 2.4)
            : gap / distance;
        final push = way * ((least - distance) / 2);
        placed[a] -= push;
        placed[b] += push;
        moved = true;
      }
    }
    for (final (index, pin) in placed.indexed) {
      placed[index] = Offset(
        pin.dx.clamp(frame.left, frame.right),
        pin.dy.clamp(frame.top, frame.bottom),
      );
    }
    if (!moved) break;
  }
  return placed;
}

/// The line over [route], one arch from each stop to the next. A leg that
/// turns back arches higher, clear of the one it came by.
Path routePath(List<Offset> route) {
  final path = Path();
  if (route.length < 2) return path;
  path.moveTo(route.first.dx, route.first.dy);
  var heading = 0.0;
  for (var index = 1; index < route.length; index++) {
    final from = route[index - 1];
    final to = route[index];
    final turnsBack = heading * (to.dx - from.dx) < 0;
    heading = to.dx - from.dx;
    final top = _archTop(from, to, steepness: turnsBack ? 0.85 : 0.45);
    path.quadraticBezierTo(top.dx, top.dy, to.dx, to.dy);
  }
  return path;
}

/// The highest point of the first arch of a route.
Offset archMiddle(Offset from, Offset to) =>
    (from + _archTop(from, to) * 2 + to) / 4;

/// The control point of an arch, which reaches half as high.
Offset _archTop(Offset from, Offset to, {double steepness = 0.45}) {
  const margin = 30.0;
  final room = math.max(40.0, (math.min(from.dy, to.dy) - margin) * 2);
  final lift = ((to - from).distance * steepness).clamp(44.0, 290.0);
  return (from + to) / 2 - Offset(0, math.min(lift, room));
}
