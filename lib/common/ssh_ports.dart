import 'dart:io';

import 'package:path/path.dart' as p;

final _portLine = RegExp(
  r'^\s*port(?:\s*=\s*|\s+)(\d{1,5})\s*(?:#.*)?$',
  caseSensitive: false,
  multiLine: true,
);

List<int> sshPortsOf({
  required Iterable<int> panelPorts,
  String sshConfig = '',
}) {
  final ports = {
    22,
    ...panelPorts,
    for (final match in _portLine.allMatches(sshConfig)) int.parse(match[1]!),
  };
  return ports.where((port) => port > 0 && port <= 65535).toList()..sort();
}

Future<String> readSshConfig() async {
  final home =
      Platform.environment[Platform.isWindows ? 'USERPROFILE' : 'HOME'];
  if (home == null || home.isEmpty) return '';
  try {
    return await File(p.join(home, '.ssh', 'config')).readAsString();
  } on FileSystemException {
    return '';
  } on FormatException {
    return '';
  }
}
