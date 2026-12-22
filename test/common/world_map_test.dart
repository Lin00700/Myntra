import 'package:fl_clash/common/world_map.dart';
import 'package:fl_clash/views/profiles/panel/attacks_regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tells land from sea', () {
    for (final (name, latitude, longitude, land) in [
      ('Beijing', 39.9, 116.4, true),
      ('Kansas', 38.5, -98.0, true),
      ('Sydney', -33.5, 149.0, true),
      ('Sahara', 23.0, 10.0, true),
      ('mid Pacific', 10.0, -150.0, false),
      ('mid Atlantic', 30.0, -40.0, false),
      ('north of the map', 85.0, 0.0, false),
      ('south of the map', -70.0, 0.0, false),
      ('Kansas, the long way round', 38.5, 262.0, true),
    ]) {
      expect(isLand(latitude, longitude), land, reason: name);
    }
  });

  test('has a spot on the globe for every country with a name', () {
    final unplaced = <String>{};
    for (final code in attackRegionCodes) {
      final spot = countrySpot(code);
      if (spot == null) {
        unplaced.add(code);
        continue;
      }
      expect(spot.latitude.abs(), lessThan(90), reason: code);
      expect(spot.longitude.abs(), lessThanOrEqualTo(180), reason: code);
    }
    expect(unplaced, {
      'AC', 'AQ', 'BV', 'CP', 'CQ', 'DG', 'EA', 'EU', 'HM', 'IC', 'TA', 'XK', //
    });
    expect(countrySpot('jp'), countrySpot('JP'));
    expect(countrySpot('T1'), isNull);
    expect(countrySpot(null), isNull);
  });

  test('goes the short way round', () {
    expect(longitudeStep(170, -170), 20);
    expect(longitudeStep(-170, 170), -20);
    expect(longitudeStep(10, 40), 30);
  });

  test('puts this machine where its clock and its region agree', () {
    expect(deviceSpotAt(540, region: 'KR'), countrySpot('KR'));
    expect(deviceSpotAt(480, region: 'SG'), countrySpot('SG'));
    // A Chinese locale on the American west coast.
    expect(deviceSpotAt(-480, region: 'CN').longitude, closeTo(-119, 1));
    // The clock places someone in a wide country better than its middle does.
    expect(deviceSpotAt(-480, region: 'US').longitude, closeTo(-119, 1));
    expect(deviceSpotAt(480, region: 'CN').longitude, closeTo(117, 1));
    expect(deviceSpotAt(540).longitude, closeTo(139, 1));
    // No city is listed for this offset.
    expect(deviceSpotAt(-660).longitude, -165);
  });
}
