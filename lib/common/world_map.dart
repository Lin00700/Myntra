import 'dart:convert';
import 'dart:math' as math;

import 'world_data.dart';

/// Degrees north and east.
typedef GeoSpot = ({double latitude, double longitude});

final _land = base64Decode(landRows);

bool isLand(double latitude, double longitude) {
  final row = (landTop - latitude).floor();
  if (row < 0 || row >= landRowCount) return false;
  final column = (longitude + 180).floor() % 360;
  final byte = _land[row * landRowBytes + (column >> 3)];
  return byte & (0x80 >> (column & 7)) != 0;
}

final _countrySpots = {
  for (final spot in RegExp(
    r'([A-Z]{2})([+-]\d+)([+-]\d+)',
  ).allMatches(countrySpots))
    spot[1]!: (
      latitude: double.parse(spot[2]!),
      longitude: double.parse(spot[3]!),
    ),
};

GeoSpot? countrySpot(String? country) => _countrySpots[country?.toUpperCase()];

/// The shortest way round from one longitude to another, in degrees.
double longitudeStep(double from, double to) => (to - from + 540) % 360 - 180;

/// The city most people of each standard offset live near, in minutes.
const _offsetSpots = <int, GeoSpot>{
  -600: (latitude: 21, longitude: -158),
  -540: (latitude: 61, longitude: -150),
  -480: (latitude: 35, longitude: -119),
  -420: (latitude: 38, longitude: -108),
  -360: (latitude: 39, longitude: -94),
  -300: (latitude: 40, longitude: -76),
  -240: (latitude: -30, longitude: -65),
  -210: (latitude: 48, longitude: -54),
  -180: (latitude: -22, longitude: -46),
  0: (latitude: 52, longitude: -1),
  60: (latitude: 49, longitude: 7),
  120: (latitude: 40, longitude: 27),
  180: (latitude: 55, longitude: 38),
  210: (latitude: 35, longitude: 52),
  240: (latitude: 24, longitude: 54),
  300: (latitude: 29, longitude: 69),
  330: (latitude: 23, longitude: 78),
  345: (latitude: 28, longitude: 85),
  360: (latitude: 24, longitude: 90),
  390: (latitude: 19, longitude: 96),
  420: (latitude: 14, longitude: 102),
  480: (latitude: 31, longitude: 117),
  540: (latitude: 36, longitude: 139),
  570: (latitude: -35, longitude: 139),
  600: (latitude: -33, longitude: 149),
  720: (latitude: -38, longitude: 176),
};

/// Countries too wide for one spot to say where in them someone is.
const _wide = {'US', 'CA', 'RU', 'AU', 'BR', 'MX', 'KZ', 'CN'};

/// Roughly where this machine is, by its clock, and by the [region] of its
/// locale where the clock agrees. It asks no one, so it is no more than that.
GeoSpot deviceSpot({required DateTime now, String? region}) {
  // The half of the year without summer time, whichever hemisphere it is.
  final offset = math.min(
    DateTime(now.year).timeZoneOffset.inMinutes,
    DateTime(now.year, 7).timeZoneOffset.inMinutes,
  );
  return deviceSpotAt(offset, region: region);
}

GeoSpot deviceSpotAt(int offsetMinutes, {String? region}) {
  final meridian = offsetMinutes / 4;
  final home = _wide.contains(region?.toUpperCase())
      ? null
      : countrySpot(region);
  if (home != null && longitudeStep(meridian, home.longitude).abs() <= 30) {
    return home;
  }
  return _offsetSpots[offsetMinutes] ?? (latitude: 20, longitude: meridian);
}
