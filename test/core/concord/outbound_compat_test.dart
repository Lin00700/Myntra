import 'package:fl_clash/core/concord/concord.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('analyzeOutboundCompatibility', () {
    test('recognizes main-supported outbound protocols without warnings', () {
      final proxies = <Map<String, dynamic>>[
        {'name': 'h', 'type': 'http', 'server': '1.1.1.1', 'port': 8080},
        {'name': 's', 'type': 'socks5', 'server': '1.1.1.1', 'port': 1080},
        {'name': 'hy2', 'type': 'hysteria2', 'server': '1.1.1.1', 'port': 443},
        {'name': 'tuic', 'type': 'tuic', 'server': '1.1.1.1', 'port': 443},
        {'name': 'vless', 'type': 'vless', 'server': '1.1.1.1', 'port': 443},
        {'name': 'vmess', 'type': 'vmess', 'server': '1.1.1.1', 'port': 443},
        {'name': 'trojan', 'type': 'trojan', 'server': '1.1.1.1', 'port': 443},
        {'name': 'ss', 'type': 'ss', 'server': '1.1.1.1', 'port': 8388},
        {'name': 'any', 'type': 'anytls', 'server': '1.1.1.1', 'port': 443},
      ];

      expect(analyzeOutboundCompatibility(proxies), isEmpty);
      for (final proxy in proxies) {
        expect(isConcordSupportedOutboundType(proxy['type'] as String), isTrue);
      }
    });

    test('surfaces documented Concord Naive compatibility differences', () {
      final warnings = analyzeOutboundCompatibility([
        {
          'name': 'NaiveNode',
          'type': 'naive',
          'server': 'edge.example.com',
          'port': 443,
          'quic': true,
          'tls': {'certificate': '-----BEGIN CERTIFICATE-----'},
        },
      ]);

      expect(
        warnings.map((w) => w.code),
        containsAll([
          'naive_custom_root_unsupported',
          'naive_quic_stack',
          'naive_udp_requires_pairing',
        ]),
      );
      expect(
        warnings
            .firstWhere((w) => w.code == 'naive_custom_root_unsupported')
            .severity,
        ConcordWarningSeverity.warning,
      );
    });

    test('omits UDP pairing notice when Naive enables udp-over-tcp', () {
      final proxy = <String, dynamic>{
        'name': 'NaiveUot',
        'type': 'naive',
        'server': 'edge.example.com',
        'port': 443,
        'udp-over-tcp': true,
      };

      expect(proxySupportsUdpByConfig(proxy), isTrue);
      expect(analyzeOutboundCompatibility([proxy]), isEmpty);
    });

    test('warns on unsupported protocol types', () {
      final warnings = analyzeOutboundCompatibility([
        {'name': 'Unknown', 'type': 'custom-proto', 'server': '1.1.1.1'},
      ]);

      expect(warnings, hasLength(1));
      expect(warnings.single.code, 'unsupported_protocol');
      expect(warnings.single.severity, ConcordWarningSeverity.warning);
    });
  });
}
