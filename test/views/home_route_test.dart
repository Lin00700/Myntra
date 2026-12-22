import 'package:fl_clash/common/world_map.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:fl_clash/views/home_route.dart';
import 'package:flutter_test/flutter_test.dart';

const _nodes = [
  Proxy(name: 'RDMIT ATT66', type: 'Vless', reality: true, server: '192.0.2.1'),
  Proxy(name: 'HDMIT ATT66', type: 'Hysteria2', server: '192.0.2.1'),
  Proxy(name: 'RDMIT 直连', type: 'Vless', reality: true, server: '192.0.2.1'),
  Proxy(name: 'HDMIT 直连', type: 'Hysteria2', server: '192.0.2.1'),
  Proxy(name: 'Lab', type: 'Naive', server: '192.0.2.9'),
  Proxy(name: '东京', type: 'Naive', server: '192.0.2.2'),
  Proxy(name: '新加坡', type: 'Naive', server: '192.0.2.3', dialer: '东京'),
  Proxy(name: '伦敦', type: 'Naive', server: '192.0.2.4', dialer: '新加坡'),
];

final _places = gatherPlaces(_nodes);

List<RouteStop> _route(
  String name, {
  Map<String, NodeExit> exits = const {},
  Map<String, Proxy> also = const {},
}) {
  Proxy? resolve(String name) =>
      also[name] ?? _nodes.where((node) => node.name == name).firstOrNull;
  return routeStops(
    resolve(name)!,
    places: _places,
    exits: exits,
    resolve: resolve,
  );
}

void main() {
  test('a server that lets the traffic out itself is the only stop', () {
    const seen = NodeExit(country: 'US', latitude: 34, longitude: -118);
    expect(_route('RDMIT 直连', exits: const {'RDMIT 直连': seen}), [
      const RouteStop(
        label: 'DMIT 直连',
        country: 'US',
        spot: (latitude: 34, longitude: -118),
      ),
    ]);
  });

  test('one that hands it on is two, named by what its host and its exit are '
      'called', () {
    const exits = {
      'RDMIT ATT66': NodeExit(
        country: 'US',
        latitude: 37.8,
        longitude: -122.4,
        relayed: true,
      ),
      'HDMIT 直连': NodeExit(country: 'JP', latitude: 35.7, longitude: 139.7),
    };
    expect(_route('RDMIT ATT66', exits: exits), const [
      RouteStop(
        label: 'DMIT',
        country: 'JP',
        spot: (latitude: 35.7, longitude: 139.7),
      ),
      RouteStop(
        label: 'ATT66',
        country: 'US',
        spot: (latitude: 37.8, longitude: -122.4),
      ),
    ]);
  });

  test('the other protocols of a place take the same way', () {
    const exits = {
      'RDMIT ATT66': NodeExit(country: 'US', relayed: true),
      'RDMIT 直连': NodeExit(country: 'JP'),
    };
    expect(
      _route('HDMIT ATT66', exits: exits),
      _route('RDMIT ATT66', exits: exits),
    );
    expect(_route('HDMIT ATT66', exits: exits), hasLength(2));
  });

  test('a relay whose host was never seen has a first stop without a place, '
      'not that of its exit', () {
    const exits = {'Lab': NodeExit(country: 'US', relayed: true)};
    expect(_route('Lab', exits: exits), [
      const RouteStop(label: 'Lab'),
      RouteStop(country: 'US', spot: countrySpot('US')),
    ]);
  });

  test('before anything was seen, the name places a server', () {
    expect(_route('东京'), [
      RouteStop(label: '东京', country: 'JP', spot: countrySpot('JP')),
    ]);
    expect(_route('Lab'), const [RouteStop(label: 'Lab')]);
  });

  test('a node dialled through others passes them first, nearest first', () {
    expect(_route('伦敦').map((stop) => (stop.label, stop.country)), [
      ('东京', 'JP'),
      ('新加坡', 'SG'),
      ('伦敦', 'GB'),
    ]);
  });

  test('dialers that lead back to the node end the chain', () {
    expect(
      _route(
        '伦敦',
        also: {
          '东京': const Proxy(
            name: '东京',
            type: 'Naive',
            server: '192.0.2.2',
            dialer: '伦敦',
          ),
        },
      ).map((stop) => stop.label),
      ['东京', '新加坡', '伦敦'],
    );
  });

  test('splits a name only where a sibling on its host shares the start', () {
    ({String host, String exit}) split(String label) => splitPlaceLabel(
      _places.firstWhere((place) => place.label == label),
      _places,
    );
    expect(split('DMIT ATT66'), (host: 'DMIT', exit: 'ATT66'));
    expect(split('Lab'), (host: 'Lab', exit: ''));

    final apart = gatherPlaces(const [
      Proxy(name: 'US-LA-01', type: 'Naive', server: 'a'),
      Proxy(name: 'US-LA-02', type: 'Naive', server: 'a'),
      Proxy(name: 'US-NY-01', type: 'Naive', server: 'b'),
    ]);
    expect(splitPlaceLabel(apart[0], apart), (host: 'US-LA', exit: '01'));
    expect(splitPlaceLabel(apart[2], apart), (host: 'US-NY-01', exit: ''));
  });
}
