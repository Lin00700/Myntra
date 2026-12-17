import 'package:fl_clash/core/concord/concord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pairUdpCarrier', () {
    test('returns selected node when it supports UDP', () {
      const selected = ConcordOutboundCandidate(
        name: 'Tokyo HY2',
        type: 'hysteria2',
        server: 'tokyo.example.com',
        supportUdp: true,
      );

      expect(pairUdpCarrier(selected, [selected]), 'Tokyo HY2');
    });

    test('pairs Naive node with same-host Hysteria2/TUIC/Hysteria carrier', () {
      const naive = ConcordOutboundCandidate(
        name: 'HK-01 Naive',
        type: 'naive',
        server: 'HK.Example.COM.:443',
        supportUdp: false,
      );
      const tuic = ConcordOutboundCandidate(
        name: 'HK-01 TUIC',
        type: 'tuic',
        server: 'hk.example.com',
        supportUdp: true,
      );
      const hy2 = ConcordOutboundCandidate(
        name: 'HK-01 HY2',
        type: 'hysteria2',
        server: 'hk.example.com',
        supportUdp: true,
      );
      const otherHost = ConcordOutboundCandidate(
        name: 'JP-01 HY2',
        type: 'hysteria2',
        server: 'jp.example.com',
        supportUdp: true,
      );

      expect(pairUdpCarrier(naive, [otherHost, tuic, hy2]), 'HK-01 HY2');
    });

    test('prefers matching line number word over protocol rank', () {
      const naive = ConcordOutboundCandidate(
        name: 'SG-02 Naive x2',
        type: 'naive',
        server: 'sg.example.com',
        supportUdp: false,
      );
      const hy2Line1 = ConcordOutboundCandidate(
        name: 'SG-01 HY2',
        type: 'hysteria2',
        server: 'sg.example.com',
        supportUdp: true,
      );
      const tuicLine2 = ConcordOutboundCandidate(
        name: 'SG-02 TUIC',
        type: 'tuic',
        server: 'sg.example.com',
        supportUdp: true,
      );

      expect(pairUdpCarrier(naive, [hy2Line1, tuicLine2]), 'SG-02 TUIC');
    });

    test('returns null when no same-host UDP carrier exists', () {
      const naive = ConcordOutboundCandidate(
        name: 'US Naive',
        type: 'naive',
        server: 'us.example.com',
        supportUdp: false,
      );
      const otherHostUdp = ConcordOutboundCandidate(
        name: 'JP HY2',
        type: 'hysteria2',
        server: 'jp.example.com',
        supportUdp: true,
      );
      const sameHostNoUdp = ConcordOutboundCandidate(
        name: 'US HTTP',
        type: 'http',
        server: 'us.example.com',
        supportUdp: false,
      );

      expect(pairUdpCarrier(naive, [otherHostUdp, sameHostNoUdp]), isNull);
    });

    test('hides same-server HY2 companion from Myntra selector list', () {
      final naiveServers = {'edge.example.com'};
      expect(
        isPairedUdpNode({
          'name': 'Edge HY2',
          'type': 'hysteria2',
          'server': 'Edge.Example.Com.',
        }, naiveServers),
        isTrue,
      );
      expect(
        isPairedUdpNode({
          'name': 'Other HY2',
          'type': 'hysteria2',
          'server': 'other.example.com',
        }, naiveServers),
        isFalse,
      );
    });
  });
}
