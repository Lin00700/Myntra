import 'dart:math' as math;

import 'package:fl_clash/common/cidr.dart';
import 'package:fl_clash/common/constant.dart'
    show concordHelperService, linuxConcordTunDevice;
import 'package:fl_clash/core/concord/policy_builder.dart'
    show buildLockdownDns;
import 'package:fl_clash/enum/enum.dart' show DnsMode;
import 'package:fl_clash/models/clash_config.dart';
import 'package:flutter/foundation.dart';

const _bootstrapNameservers = [
  'https://223.5.5.5/dns-query',
  'https://1.12.12.12/dns-query',
];

const _desktopDns = Dns(
  enhancedMode: DnsMode.fakeIp,
  respectRules: true,
  nameserver: ['https://1.1.1.1/dns-query', 'https://8.8.8.8/dns-query'],
  defaultNameserver: _bootstrapNameservers,
  proxyServerNameserver: _bootstrapNameservers,
);

@immutable
final class ConcordNetworkOptions {
  final bool tunEnabled;
  final String device;
  final int mtu;
  final List<String> routeExcludeAddresses;
  final int udpTimeout;
  final bool disableIcmpForwarding;
  final bool strictRoute;
  final Dns dns;
  final Map<String, List<String>> hosts;
  final Sniffer? sniffer;
  final Ntp? ntp;
  final bool allowLan;
  final String bindAddress;
  final int? mixedPort;

  ConcordNetworkOptions({
    this.tunEnabled = true,
    this.device = '',
    this.mtu = 0,
    List<String> routeExcludeAddresses = const [],
    this.udpTimeout = 0,
    this.disableIcmpForwarding = false,
    this.strictRoute = true,
    this.dns = _desktopDns,
    Map<String, List<String>> hosts = const {},
    this.sniffer,
    this.ntp,
    this.allowLan = false,
    this.bindAddress = '*',
    this.mixedPort,
  }) : routeExcludeAddresses = List.unmodifiable(routeExcludeAddresses),
       hosts = Map.unmodifiable({
         for (final entry in hosts.entries)
           entry.key: List<String>.unmodifiable(entry.value),
       });
}

/// What a profile may not carry into a guarded run, since each opens a way in,
/// or a way out past the rules.
const _profileNetworkKeys = {
  'listeners',
  'tunnels',
  'iptables',
  'sniffer',
  'ntp',
  'external-controller',
  'external-controller-tls',
  'external-controller-unix',
  'external-controller-pipe',
  'external-ui',
  'external-doh-server',
};

bool hasConcordTun(Map<String, dynamic> config) =>
    config['tun'] is Map && (config['tun'] as Map)['enable'] == true;

/// `lockdownRaw` in `core/lockdown.go`: takes the machine's traffic and names
/// into the TUN whatever the profile says. IPv6 stays off, and the kill switch
/// blocks what the TUN does not carry.
Map<String, dynamic> lockConcordNetwork(
  Map<String, dynamic> config, {
  required String device,
  required bool strictRoute,
}) {
  final network = buildConcordNetworkConfig(
    ConcordNetworkOptions(
      device: device,
      disableIcmpForwarding: true,
      strictRoute: strictRoute,
    ),
  );
  return {
    for (final MapEntry(:key, :value) in config.entries)
      if (!_profileNetworkKeys.contains(key)) key: value,
    'ipv6': false,
    'tun': network['tun'],
    'dns': buildLockdownDns(),
  };
}

/// A utun is named by its number, so the Core gets one past those in use and
/// the kill switch knows which to let out.
String freeUtunName(Iterable<String> interfaces) {
  final used = interfaces.map(
    (name) => int.tryParse(RegExp(r'^utun(\d+)$').firstMatch(name)?[1] ?? ''),
  );
  return 'utun${used.nonNulls.fold(63, math.max) + 1}';
}

String concordTunDeviceName({
  required bool isMacOS,
  required bool isLinux,
  Iterable<String> interfaces = const [],
}) {
  if (isMacOS) return freeUtunName(interfaces);
  if (isLinux) return linuxConcordTunDevice;
  return concordHelperService;
}

bool concordUsesStrictRoute({required bool isWindows, required bool isLinux}) =>
    isWindows || isLinux;

bool isLocalCidr(String cidr) => isCidr(cidr) && lanAllowCidr(cidr) != null;

Map<String, Object?> buildConcordNetworkConfig(ConcordNetworkOptions options) {
  for (final cidr in options.routeExcludeAddresses) {
    if (!isLocalCidr(cidr)) {
      throw FormatException('TUN can only exclude local CIDRs', cidr);
    }
  }
  final dns = options.dns;
  final mode = dns.toJson()['enhanced-mode'];
  if (!const {'normal', 'fake-ip', 'redir-host'}.contains(mode)) {
    throw FormatException('Unsupported Concord DNS mode', mode);
  }
  if (dns.respectRules && dns.proxyServerNameserver.isEmpty) {
    throw const FormatException(
      'DNS respect-rules requires proxy-server-nameserver',
    );
  }
  return {
    'ipv6': false,
    'tun': {
      'enable': options.tunEnabled,
      'auto-route': true,
      'auto-detect-interface': true,
      if (options.strictRoute) 'strict-route': true,
      'dns-hijack': ['any:53'],
      if (options.device.isNotEmpty) 'device': options.device,
      if (options.mtu > 0) 'mtu': options.mtu,
      if (options.routeExcludeAddresses.isNotEmpty)
        'route-exclude-address': options.routeExcludeAddresses,
      if (options.udpTimeout > 0) 'udp-timeout': options.udpTimeout,
      if (options.disableIcmpForwarding) 'disable-icmp-forwarding': true,
    },
    'dns': {
      'enable': true,
      'ipv6': false,
      'enhanced-mode': mode,
      'fake-ip-range': dns.fakeIpRange,
      'fake-ip-filter': dns.fakeIpFilter,
      'nameserver': dns.nameserver,
      'fallback': dns.fallback,
      'default-nameserver': dns.defaultNameserver,
      'use-hosts': dns.useHosts,
      'use-system-hosts': dns.useSystemHosts,
      'respect-rules': dns.respectRules,
      if (dns.proxyServerNameserver.isNotEmpty)
        'proxy-server-nameserver': dns.proxyServerNameserver,
    },
    if (options.hosts.isNotEmpty) 'hosts': options.hosts,
    if (options.sniffer case final sniffer? when sniffer.enable)
      'sniffer': {
        ...sniffer.toJson(),
        'sniff': {
          for (final entry in sniffer.sniff.entries)
            entry.key: entry.value.toJson(),
        },
      },
    if (options.ntp case final ntp? when ntp.enable) 'ntp': ntp.toJson(),
    'allow-lan': options.allowLan,
    'bind-address': options.allowLan ? options.bindAddress : '127.0.0.1',
    'mixed-port': ?options.mixedPort,
  };
}
