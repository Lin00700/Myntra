import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/server_places.dart';
import 'package:flutter_test/flutter_test.dart';

Proxy _node(String name, ServerProtocol? protocol, [String server = 'a']) =>
    Proxy(
      name: name,
      type: switch (protocol) {
        ServerProtocol.naive => 'Naive',
        ServerProtocol.reality => 'Vless',
        ServerProtocol.hysteria => 'Hysteria2',
        null => 'Trojan',
      },
      reality: protocol == ServerProtocol.reality,
      server: server,
    );

const _naive = ServerProtocol.naive;
const _reality = ServerProtocol.reality;
const _hysteria = ServerProtocol.hysteria;

void main() {
  Map<String, List<String>> gathered(List<Proxy> servers) => {
    for (final place in gatherPlaces(servers))
      place.label: [for (final node in place.nodes) node.name],
  };

  test('gathers nodes whose first letter tells their protocol', () {
    expect(
      gathered([
        _node('RDMIT ATT66', _reality),
        _node('HDMIT ATT66', _hysteria),
        _node('NDMIT ATT66', _naive),
        _node('RDMIT 直连', _reality),
        _node('HDMIT 直连', _hysteria),
      ]),
      {
        'DMIT ATT66': ['NDMIT ATT66', 'RDMIT ATT66', 'HDMIT ATT66'],
        'DMIT 直连': ['RDMIT 直连', 'HDMIT 直连'],
      },
    );
  });

  test('gathers nodes a protocol word or a flag sets apart', () {
    expect(
      gathered([
        _node('🇯🇵 Tokyo-Reality', _reality),
        _node('Tokyo (hy2)', _hysteria),
        _node('Tokyo | Naive', _naive),
      ]),
      {
        'Tokyo': ['Tokyo | Naive', '🇯🇵 Tokyo-Reality', 'Tokyo (hy2)'],
      },
    );
  });

  test('leaves a name alone where its first letter tells nothing apart', () {
    expect(
      gathered([
        _node('Helsinki', _hysteria),
        _node('Riga', _reality, 'b'),
        _node('Naive', _naive, 'c'),
      ]),
      {
        'Helsinki': ['Helsinki'],
        'Riga': ['Riga'],
        'Naive': ['Naive'],
      },
    );
  });

  test('keeps the same name on two hosts apart', () {
    final places = gatherPlaces([
      _node('Tokyo hy2', _hysteria),
      _node('Tokyo naive', _naive, 'b'),
    ]);
    expect(places.map((place) => place.label), ['Tokyo', 'Tokyo']);
    expect(places.map((place) => place.host), ['a', 'b']);
  });

  test('moves over in the same protocol, or in the first there is', () {
    final place = gatherPlaces([
      _node('ROSAKA', _reality),
      _node('HOSAKA', _hysteria),
    ]).single;
    expect(place.nodeLike(_node('HTOKYO', _hysteria)).name, 'HOSAKA');
    expect(place.nodeLike(_node('NTOKYO', _naive)).name, 'ROSAKA');
    expect(place.nodeLike(null).name, 'ROSAKA');
  });

  test('labels two nodes of one protocol by their names', () {
    final place = ServerPlace(
      label: 'Osaka',
      nodes: [
        _node('Osaka hy2', _hysteria),
        _node('Osaka hysteria', _hysteria),
        _node('Osaka naive', _naive),
      ],
    );
    expect(place.nodes.map(place.protocolLabel), [
      'Naive',
      'Osaka hy2',
      'Osaka hysteria',
    ]);
  });
}
