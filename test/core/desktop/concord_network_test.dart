import 'dart:convert';

import 'package:fl_clash/common/constant.dart'
    show concordHelperService, linuxConcordTunDevice;
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/core/desktop/concord_network.dart';
import 'package:fl_clash/models/clash_config.dart';
import 'package:flutter_test/flutter_test.dart';

const _source = '''
proxies: [{name: A, type: http, server: 127.0.0.1, port: 8080}]
mixed-port: 9999
allow-lan: true
bind-address: '*'
tun: {auto-route: false, dns-hijack: [], route-exclude-address: [0.0.0.0/0]}
dns: {enable: false, ipv6: true}
rules: ['MATCH,DIRECT']
''';

void main() {
  test('a guarded run keeps only the network the app gives it', () {
    final locked = lockConcordNetwork(
      {
        'proxies': const <Object?>[],
        'ipv6': true,
        'dns': {'enable': false},
        'sniffer': {'enable': true},
        'tunnels': const ['tcp/udp,:1,example.com:1,A'],
        'external-controller': '0.0.0.0:9090',
        'tun': {
          'enable': true,
          'route-exclude-address': ['0.0.0.0/0'],
        },
      },
      device: 'utun64',
      strictRoute: false,
    );
    expect(locked.keys, unorderedEquals(['proxies', 'ipv6', 'tun', 'dns']));
    expect(locked['ipv6'], isFalse);
    expect(locked['tun'], {
      'enable': true,
      'device': 'utun64',
      'auto-route': true,
      'auto-detect-interface': true,
      'disable-icmp-forwarding': true,
      'dns-hijack': ['any:53'],
    });
    expect((locked['dns'] as Map)['enhanced-mode'], 'fake-ip');
  });

  test('a TUN takes a utun past those in use', () {
    expect(freeUtunName(['lo0', 'en0', 'utun3']), 'utun64');
    expect(freeUtunName(['utun3', 'utun70', 'utunx']), 'utun71');
  });

  test('selects platform Concord TUN device name and strict-route policy', () {
    expect(
      concordTunDeviceName(isMacOS: false, isLinux: true),
      linuxConcordTunDevice,
    );
    expect(linuxConcordTunDevice.length, lessThanOrEqualTo(15));
    expect(
      concordTunDeviceName(isMacOS: false, isLinux: false),
      concordHelperService,
    );
    expect(
      concordTunDeviceName(
        isMacOS: true,
        isLinux: false,
        interfaces: ['en0', 'utun64'],
      ),
      'utun65',
    );
    expect(concordUsesStrictRoute(isWindows: true, isLinux: false), isTrue);
    expect(concordUsesStrictRoute(isWindows: false, isLinux: true), isTrue);
    expect(concordUsesStrictRoute(isWindows: false, isLinux: false), isFalse);

    final locked = lockConcordNetwork(
      {'proxies': const <Object?>[]},
      device: concordTunDeviceName(isMacOS: false, isLinux: true),
      strictRoute: concordUsesStrictRoute(isWindows: false, isLinux: true),
    );
    expect((locked['tun'] as Map)['device'], linuxConcordTunDevice);
    expect((locked['tun'] as Map)['strict-route'], isTrue);
  });

  test('defaults enable strict TUN and fake-IP DNS without exposing LAN', () {
    final config = buildConcordNetworkConfig(ConcordNetworkOptions());

    expect(config, {
      'ipv6': false,
      'tun': {
        'enable': true,
        'auto-route': true,
        'auto-detect-interface': true,
        'strict-route': true,
        'dns-hijack': ['any:53'],
      },
      'dns': {
        'enable': true,
        'ipv6': false,
        'enhanced-mode': 'fake-ip',
        'fake-ip-range': baselineDns.fakeIpRange,
        'fake-ip-filter': baselineDns.fakeIpFilter,
        'nameserver': [
          'https://1.1.1.1/dns-query',
          'https://8.8.8.8/dns-query',
        ],
        'fallback': baselineDns.fallback,
        'default-nameserver': [
          'https://223.5.5.5/dns-query',
          'https://1.12.12.12/dns-query',
        ],
        'use-hosts': true,
        'use-system-hosts': true,
        'respect-rules': true,
        'proxy-server-nameserver': [
          'https://223.5.5.5/dns-query',
          'https://1.12.12.12/dns-query',
        ],
      },
      'allow-lan': false,
      'bind-address': '127.0.0.1',
    });
  });

  test('maps explicit TUN, DNS, hosts, sniffer, NTP and LAN settings', () {
    final config = buildConcordNetworkConfig(
      ConcordNetworkOptions(
        tunEnabled: false,
        device: 'Myntra',
        mtu: 1500,
        routeExcludeAddresses: ['192.168.1.0/24', 'fe80::/10'],
        udpTimeout: 60,
        disableIcmpForwarding: true,
        dns: const Dns(
          ipv6: true,
          useHosts: false,
          useSystemHosts: false,
          respectRules: true,
          listen: '0.0.0.0:53',
          fakeIpRange: '198.19.0.1/16',
          fakeIpFilter: ['+.example.com'],
          nameserver: ['https://1.1.1.1/dns-query'],
          fallback: ['https://8.8.8.8/dns-query'],
          defaultNameserver: ['1.1.1.1'],
          proxyServerNameserver: ['1.0.0.1'],
        ),
        hosts: {
          'server.example.com': ['192.168.1.1'],
        },
        sniffer: const Sniffer(
          enable: true,
          sniff: {
            'TLS': SnifferConfig(ports: ['443'], overrideDest: false),
          },
        ),
        ntp: const Ntp(enable: true, interval: 60),
        allowLan: true,
        bindAddress: '192.168.1.2',
        mixedPort: 7891,
      ),
    );

    expect(config['tun'], {
      'enable': false,
      'auto-route': true,
      'auto-detect-interface': true,
      'strict-route': true,
      'dns-hijack': ['any:53'],
      'device': 'Myntra',
      'mtu': 1500,
      'route-exclude-address': ['192.168.1.0/24', 'fe80::/10'],
      'udp-timeout': 60,
      'disable-icmp-forwarding': true,
    });
    expect(config['dns'], {
      'enable': true,
      'ipv6': false,
      'enhanced-mode': 'redir-host',
      'fake-ip-range': '198.19.0.1/16',
      'fake-ip-filter': ['+.example.com'],
      'nameserver': ['https://1.1.1.1/dns-query'],
      'fallback': ['https://8.8.8.8/dns-query'],
      'default-nameserver': ['1.1.1.1'],
      'proxy-server-nameserver': ['1.0.0.1'],
      'use-hosts': false,
      'use-system-hosts': false,
      'respect-rules': true,
    });
    expect(config['hosts'], {
      'server.example.com': ['192.168.1.1'],
    });
    expect(config['sniffer'], {
      'enable': true,
      'override-destination': true,
      'force-dns-mapping': true,
      'parse-pure-ip': true,
      'force-domain': <String>[],
      'skip-domain': <String>[],
      'skip-src-address': <String>[],
      'skip-dst-address': <String>[],
      'sniff': {
        'TLS': {
          'ports': ['443'],
          'override-destination': false,
        },
      },
    });
    expect(config['ntp'], {
      'enable': true,
      'server': 'time.apple.com',
      'port': 123,
      'interval': 60,
      'dialer-proxy': '',
      'write-to-system': false,
    });
    expect(config['allow-lan'], isTrue);
    expect(config['bind-address'], '192.168.1.2');
    expect(config['mixed-port'], 7891);
  });

  test(
    'disabled optional sections are omitted and a closed LAN binds locally',
    () {
      final config = buildConcordNetworkConfig(
        ConcordNetworkOptions(
          sniffer: const Sniffer(),
          ntp: const Ntp(),
          bindAddress: '*',
        ),
      );

      expect(
        config.keys.toSet().intersection({'hosts', 'sniffer', 'ntp'}),
        isEmpty,
      );
      expect(config['bind-address'], '127.0.0.1');
    },
  );

  test('only CIDRs contained in kill switch local ranges can be excluded', () {
    for (final cidr in [
      '10.0.0.0/8',
      '172.16.1.2/24',
      '192.168.0.0/16',
      '169.254.0.0/16',
      '224.0.0.0/4',
      '255.255.255.255/32',
      'fe80::/10',
      'fd00::/8',
      'ff02::1/128',
    ]) {
      expect(isLocalCidr(cidr), isTrue, reason: cidr);
    }
    for (final cidr in [
      '0.0.0.0/0',
      '::/0',
      '10.0.0.0/7',
      '172.16.0.0/11',
      '8.8.8.0/24',
      '2001:4860::/32',
      'fe80::%eth0/64',
      '192.168.0.1',
      '192.168.0.1/33',
      '192.168.0.1/032',
      '',
    ]) {
      expect(isLocalCidr(cidr), isFalse, reason: cidr);
      expect(
        () => buildConcordNetworkConfig(
          ConcordNetworkOptions(routeExcludeAddresses: ['10.0.0.0/8', cidr]),
        ),
        throwsFormatException,
        reason: cidr,
      );
    }
  });

  test('DNS respecting rules requires a resolver for proxy server names', () {
    expect(
      () => buildConcordNetworkConfig(
        ConcordNetworkOptions(dns: const Dns(respectRules: true)),
      ),
      throwsFormatException,
    );
  });

  test('profile network options never inherit unsafe source settings', () {
    final preview = buildConcordProfile(_source, 7890);
    final network = buildConcordProfile(
      _source,
      7890,
      network: ConcordNetworkOptions(mixedPort: 7891),
    );
    final previewContent = jsonDecode(preview.content) as Map<String, dynamic>;
    final networkContent = jsonDecode(network.content) as Map<String, dynamic>;

    expect(previewContent['mixed-port'], 7890);
    expect(previewContent['bind-address'], '127.0.0.1');
    expect(previewContent['allow-lan'], isFalse);
    expect(
      previewContent.keys.toSet().intersection({'tun', 'dns', 'ipv6'}),
      isEmpty,
    );
    expect(networkContent, {
      ...previewContent,
      ...buildConcordNetworkConfig(ConcordNetworkOptions(mixedPort: 7891)),
    });
    expect(network.names, ['A']);
    expect(networkContent['proxy-groups'], [
      {
        'name': 'Myntra-Select',
        'type': 'select',
        'proxies': ['A'],
      },
    ]);
    expect(networkContent['rules'], [
      'NETWORK,TCP,Myntra-Select',
      'NETWORK,UDP,Myntra-Select',
      'MATCH,REJECT',
    ]);
  });
}
