import 'dart:ui';

import 'package:fl_clash/common/world_map.dart';
import 'package:fl_clash/views/home_map_layout.dart';
import 'package:flutter_test/flutter_test.dart';

const _losAngeles = (latitude: 34.0, longitude: -118.0);
const _sanFrancisco = (latitude: 37.8, longitude: -122.4);
const _newYork = (latitude: 40.7, longitude: -74.0);
const _tokyo = (latitude: 35.7, longitude: 139.7);
const _singapore = (latitude: 1.3, longitude: 103.8);
const _london = (latitude: 51.5, longitude: 0.0);

const _size = Size(1048, 474);
const _frame = Rect.fromLTRB(44, 96, 1004, 392);

MapScene _scene(
  List<GeoSpot?> route, {
  Map<String, GeoSpot> others = const {},
  Size size = _size,
  Rect frame = _frame,
}) => MapScene.layOut(route: route, others: others, frame: frame, size: size);

bool _inside(Rect frame, Offset point) => frame.inflate(0.5).contains(point);

void main() {
  test('holds the whole way in the frame, across the date line too', () {
    for (final (size, frame) in [
      (_size, _frame),
      (const Size(393, 460), const Rect.fromLTRB(44, 96, 349, 378)),
      (const Size(380, 220), const Rect.fromLTRB(44, 90, 336, 138)),
      (const Size(1828, 640), const Rect.fromLTRB(44, 96, 1784, 558)),
    ]) {
      for (final route in [
        [_losAngeles],
        [_losAngeles, _tokyo],
        [_losAngeles, _tokyo, _singapore, _london],
        [_tokyo, _losAngeles, _newYork],
        [_losAngeles, _losAngeles, _sanFrancisco],
      ]) {
        final scene = _scene(route, size: size, frame: frame);
        expect(scene.route, hasLength(route.length));
        for (final point in scene.route) {
          expect(_inside(frame, point), isTrue, reason: '$route $size $point');
        }
        expect(scene.camera.scale * 360, greaterThanOrEqualTo(size.width));
      }
    }
  });

  test('Tokyo is west of Los Angeles, not a world away', () {
    final [here, there] = _scene([_losAngeles, _tokyo]).route;
    expect(there.dx, lessThan(here.dx));
    expect(here.dx - there.dx, lessThan(_size.width * 0.7));
  });

  test('stops too close to tell apart stand in a row in the order they are '
      'passed', () {
    final route = _scene([_losAngeles, _losAngeles, _sanFrancisco]).route;
    for (var index = 1; index < route.length; index++) {
      expect(route[index].dx - route[index - 1].dx, greaterThan(110));
      expect((route[index].dy - route[index - 1].dy).abs(), lessThan(60));
    }
  });

  test('a stop nobody can place goes between its neighbours', () {
    final [here, unknown, exit] = _scene([_losAngeles, null, _tokyo]).route;
    expect(unknown.dx, closeTo((here.dx + exit.dx) / 2, 2));
    final alone = _scene([_losAngeles, null]).route;
    expect(alone.last.dx - alone.first.dx, greaterThan(130));
  });

  test('flags stand clear of the pins and off the line', () {
    final scene = _scene(
      [_losAngeles, _tokyo, _singapore],
      others: const {
        'HK': (latitude: 22, longitude: 114),
        'TW': (latitude: 25, longitude: 122),
        'PH': (latitude: 12, longitude: 122),
        'AU': (latitude: -33, longitude: 150),
        'GB': _london,
      },
    );
    final line = [
      for (final metric in routePath(scene.route).computeMetrics())
        for (var at = 0.0; at < metric.length; at += 5)
          metric.getTangentForOffset(at)!.position,
    ];
    expect(scene.others, contains('PH'));
    expect(scene.others, isNot(contains('HK')));
    for (final MapEntry(key: country, value: pin) in scene.others.entries) {
      for (final point in [...line, ...scene.route]) {
        expect((point - pin).distance, greaterThan(38), reason: country);
      }
    }
    expect(scene.others, isNot(contains('GB')));
  });

  test('moves from one view to the next, new pins coming in with the land '
      'they stand on', () {
    final from = _scene([_losAngeles, _tokyo]);
    final to = _scene([_losAngeles, _tokyo, _singapore]);
    final start = MapScene.lerp(from, to, 0).route;
    expect(start[0], from.route[0]);
    expect(start[1], from.route[1]);
    expect((start[2] - from.camera.project(_singapore)).distance, lessThan(1));
    // A server elsewhere takes the turn of the one before, not its place.
    final other = MapScene.lerp(from, _scene([_losAngeles, _newYork]), 0);
    expect(
      (other.route[1] - from.camera.project(_newYork)).distance,
      lessThan(1),
    );
    // The map turns west to London, so London comes in from the west.
    final round = MapScene.lerp(
      _scene([_losAngeles, _newYork]),
      _scene([_losAngeles, _tokyo, _singapore, _london]),
      0,
    );
    expect(round.route.last.dx, lessThan(0));
    final there = MapScene.lerp(from, to, 1);
    expect(there.route, to.route);
    expect(
      (there.camera.project(_london) - to.camera.project(_london)).distance,
      lessThan(0.01),
    );
    final across = MapCamera.lerp(
      const MapCamera(
        spot: (latitude: 0, longitude: 170),
        center: Offset.zero,
        scale: 1,
      ),
      const MapCamera(
        spot: (latitude: 0, longitude: -170),
        center: Offset.zero,
        scale: 1,
      ),
      0.5,
    );
    expect(across.spot.longitude, 180);
  });

  test('the arch back runs above the one there', () {
    const here = Offset(600, 200);
    const far = Offset(200, 200);
    double top(Path path) => path.getBounds().top;
    expect(
      top(routePath(const [here, far, Offset(740, 200)])),
      lessThan(top(routePath(const [here, far])) - 20),
    );
    expect(top(routePath(const [here, far])), greaterThan(0));
    expect(routePath(const [here]).computeMetrics(), isEmpty);
  });
}
