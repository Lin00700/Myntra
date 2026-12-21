import 'dart:io';

import 'package:fl_clash/common/cidr.dart';
import 'package:fl_clash/common/constant.dart' show linuxConcordTunDevice;
import 'package:flutter/foundation.dart';

const _notRouters = ['224.0.0.0/4', '255.255.255.255/32', 'ff00::/8'];

/// The routers of this machine's own networks, read from its routing table.
/// Any program allowed to reach one can ask it for the public IP.
Future<List<InternetAddress>> localRouters() async {
  try {
    if (Platform.isMacOS) {
      return parseNetstatRouters(await _run('/usr/sbin/netstat', ['-rn']));
    }
    if (Platform.isWindows) {
      final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
      return parseRoutePrintRouters(
        await _run('$root\\System32\\ROUTE.EXE', ['print']),
      );
    }
    if (Platform.isLinux) {
      final ip = [
        '/usr/sbin/ip',
        '/sbin/ip',
        '/usr/bin/ip',
      ].where((path) => File(path).existsSync()).firstOrNull;
      if (ip == null) {
        return const [];
      }
      return parseIpRouteRouters(
        '${await _run(ip, ['-4', 'route', 'show', 'default'])}\n'
        '${await _run(ip, ['-6', 'route', 'show', 'default'])}',
      );
    }
  } on Object {
    return const [];
  }
  return const [];
}

Future<String> _run(String executable, List<String> arguments) async {
  final result = await Process.run(
    executable,
    arguments,
  ).timeout(const Duration(seconds: 5));
  return result.exitCode == 0 ? '${result.stdout}' : '';
}

List<String> _fields(String line) => line
    .trim()
    .split(RegExp(r'\s+'))
    .where((field) => field.isNotEmpty)
    .toList();

InternetAddress? _router(String text) {
  final address = InternetAddress.tryParse(text.split('%').first);
  if (address == null || address.isLoopback) {
    return null;
  }
  return address.rawAddress.every((byte) => byte == 0) ? null : address;
}

bool _isTun(String interface) =>
    interface.startsWith('utun') ||
    interface.startsWith('tun') ||
    interface == linuxConcordTunDevice;

List<InternetAddress> _distinct(Iterable<InternetAddress?> routers) {
  final seen = <String>{};
  return [
    for (final router in routers)
      if (router != null && seen.add(router.address)) router,
  ];
}

@visibleForTesting
List<InternetAddress> parseNetstatRouters(String output) => _distinct([
  for (final line in output.split('\n'))
    if (_fields(line) case [
      'default',
      final gateway,
      _,
      final interface,
      ...,
    ] when !_isTun(interface))
      _router(gateway),
]);

@visibleForTesting
List<InternetAddress> parseRoutePrintRouters(String output) => _distinct([
  for (final line in output.split('\n'))
    switch (_fields(line)) {
      ['0.0.0.0', '0.0.0.0', final gateway, ...] => _router(gateway),
      [_, _, '::/0', final gateway, ...] => _router(gateway),
      _ => null,
    },
]);

@visibleForTesting
List<InternetAddress> parseIpRouteRouters(String output) => _distinct([
  for (final line in output.split('\n'))
    if (_fields(line) case [
      'default',
      'via',
      final gateway,
      'dev',
      final dev,
      ...,
    ] when !_isTun(dev))
      _router(gateway),
]);

/// The entries of [added] that reach one of [routers], or failing that the
/// whole subnets among them, since a subnet usually holds a router too.
({InternetAddress? router, List<String> entries}) lanEntriesReachingRouters(
  List<String> added,
  List<InternetAddress> routers,
) {
  final blocks = {for (final entry in added) entry: ?lanAllowCidr(entry)};
  for (final router in routers) {
    final reaching = [
      for (final MapEntry(:key, :value) in blocks.entries)
        if (cidrHolds(value, router)) key,
    ];
    if (reaching.isNotEmpty) {
      return (router: router, entries: reaching);
    }
  }
  return (
    router: null,
    entries: [
      for (final MapEntry(:key, :value) in blocks.entries)
        if (isCidrBlock(value) &&
            !_notRouters.any((outside) => cidrWithin(value, outside)))
          key,
    ],
  );
}
