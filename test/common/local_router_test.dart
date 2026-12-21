import 'dart:io';

import 'package:fl_clash/common/local_router.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> _addresses(List<InternetAddress> routers) => [
  for (final router in routers) router.address,
];

void main() {
  test('reads the physical routers from netstat and skips the TUN', () {
    const output = '''
Routing tables

Internet:
Destination        Gateway            Flags               Netif Expire
default            link#24            UCSIg               utun4
default            192.168.1.1        UGScIg                en0
127                127.0.0.1          UCS                   lo0
192.168.1          link#6             UCS                   en0      !

Internet6:
Destination                             Gateway                                 Flags               Netif Expire
default                                 fe80::%utun0                            UGcIg               utun0
default                                 fe80::1%en0                             UGcIg                 en0
::1                                     ::1                                     UHL                   lo0
''';
    expect(_addresses(parseNetstatRouters(output)), ['192.168.1.1', 'fe80::1']);
  });

  test('reads the routers from route print', () {
    const output = '''
===========================================================================
Interface List
  6...00 15 5d 01 02 03 ......Hyper-V Virtual Ethernet Adapter
===========================================================================

IPv4 Route Table
===========================================================================
Active Routes:
Network Destination        Netmask          Gateway       Interface  Metric
          0.0.0.0          0.0.0.0      192.168.1.1    192.168.1.10     25
          0.0.0.0        128.0.0.0         On-link      198.18.0.1      0
        127.0.0.0        255.0.0.0         On-link         127.0.0.1    331
===========================================================================
Persistent Routes:
  None

IPv6 Route Table
===========================================================================
Active Routes:
 If Metric Network Destination      Gateway
 11    281 ::/0                     fe80::1
  1    331 ::1/128                  On-link
===========================================================================
''';
    expect(_addresses(parseRoutePrintRouters(output)), [
      '192.168.1.1',
      'fe80::1',
    ]);
  });

  test('reads the routers from ip route and skips the TUN', () {
    const output = '''
default via 192.168.1.1 dev wlan0 proto dhcp metric 600
default via 172.19.0.1 dev tun0
default via 172.19.0.1 dev myntra0
default dev utun0 scope link
default via fe80::1 dev wlan0 proto ra metric 600 pref medium
''';
    expect(_addresses(parseIpRouteRouters(output)), ['192.168.1.1', 'fe80::1']);
  });

  group('entries that reach a router', () {
    final home = [InternetAddress('192.168.1.1'), InternetAddress('fe80::1')];

    test('name the router they hold', () {
      final reach = lanEntriesReachingRouters([
        '192.168.1.10',
        '192.168.1.0/24',
        '10.0.0.0/8',
      ], home);
      expect(reach.router?.address, '192.168.1.1');
      expect(reach.entries, ['192.168.1.0/24']);
      expect(lanEntriesReachingRouters(['192.168.1.1'], home).entries, [
        '192.168.1.1',
      ]);
      expect(
        lanEntriesReachingRouters(['fe80::/10'], home).router?.address,
        'fe80::1',
      );
    });

    test('fall back to whole subnets, leaving multicast out', () {
      final reach = lanEntriesReachingRouters([
        '10.0.0.0/8',
        '192.168.1.10',
        '224.0.0.251',
        '224.0.0.0/4',
        'fe80::/10',
      ], const []);
      expect(reach.router, isNull);
      expect(reach.entries, ['10.0.0.0/8', 'fe80::/10']);
    });

    test('leave single hosts that are not routers alone', () {
      expect(
        lanEntriesReachingRouters(['192.168.1.10'], home).entries,
        isEmpty,
      );
    });
  });
}
