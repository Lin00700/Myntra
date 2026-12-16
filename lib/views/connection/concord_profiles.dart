import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/file.dart';
import 'package:fl_clash/common/input_entries.dart';
import 'package:fl_clash/common/string.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/providers/state.dart'
    show freeProxyName, linkProxyName, reservedCustomProxyNames;
import 'package:path/path.dart' as p;

const _developerIdentity = 'io.github.link2theworld.myntra.concord.developer';

Directory concordDeveloperDirectory({
  required String operatingSystem,
  required Map<String, String> environment,
}) {
  final home = environment['HOME'];
  final path = p.Context(
    style: operatingSystem == 'windows' ? p.Style.windows : p.Style.posix,
  );
  final xdg = environment['XDG_DATA_HOME'];
  final base = switch (operatingSystem) {
    'windows' => environment['LOCALAPPDATA'],
    'macos' =>
      home == null ? null : path.join(home, 'Library', 'Application Support'),
    'linux' =>
      xdg != null && path.isAbsolute(xdg)
          ? xdg
          : (home == null ? null : path.join(home, '.local', 'share')),
    _ => null,
  };
  if (base == null || !path.isAbsolute(base)) {
    throw StateError('Concord developer data directory is unavailable');
  }
  return Directory(path.join(base, _developerIdentity));
}

final class ConcordProfiles {
  final Directory directory;
  final ConcordDesktop core;

  const ConcordProfiles(this.directory, this.core);

  File get _links => File(p.join(directory.path, 'share-links.yaml'));

  Future<String?> restore() async {
    if (await directory.exists()) await _protectDirectory();
    final file = _links;
    return await file.exists() ? file.path : null;
  }

  Future<String> importFile(String path) async {
    await _protectDirectory();
    final file = File(p.join(directory.path, 'imported.yaml'));
    await file.writeAsStringAtomically(await File(path).readAsString());
    return file.path;
  }

  Future<String> addLinks(String text) async {
    final parsed = parseUrlInput(
      text,
      isValid: (link) =>
          link.isShareLink ||
          const {'http', 'https'}.contains(Uri.tryParse(link)?.scheme),
    );
    if (!parsed.isValid || parsed.entries.isEmpty) {
      throw const FormatException('Invalid share links');
    }
    final decoded = await core.decodeShareLinks(parsed.entries);
    if (decoded.length != parsed.entries.length ||
        decoded.any((definitions) => definitions.isEmpty)) {
      throw const FormatException('Invalid share links');
    }
    await _protectDirectory();
    final file = _links;
    final current = await file.exists()
        ? (jsonDecode(await file.readAsString()) as Map)['proxies'] as List
        : const [];
    final nodes = <Map<String, dynamic>>[
      for (final node in current) Map<String, dynamic>.from(node as Map),
    ];
    final taken = {
      ...reservedCustomProxyNames,
      'Myntra-Select',
      for (final node in nodes) node['name'] as String,
    };
    for (final definition in decoded.expand((line) => line)) {
      final name = freeProxyName(linkProxyName(definition), taken);
      nodes.add({
        ...definition,
        'name': name,
        if (definition['type'] == 'http' && definition['tls'] == true)
          'skip-cert-verify': false,
      });
    }
    final content = jsonEncode({'proxies': nodes});
    await core.validateConnectionProfile(content);
    await file.writeAsStringAtomically(content);
    return file.path;
  }

  Future<void> _protectDirectory() async {
    if (await FileSystemEntity.type(directory.path, followLinks: false) ==
        FileSystemEntityType.link) {
      throw const FileSystemException('Concord profile directory is a link');
    }
    await directory.create(recursive: true);
    final result = Platform.isWindows
        ? await Process.run(
            'powershell.exe',
            [
              '-NoProfile',
              '-NonInteractive',
              '-Command',
              r'''
$ErrorActionPreference = 'Stop'
$acl = [System.Security.AccessControl.DirectorySecurity]::new()
$acl.SetAccessRuleProtection($true, $false)
$sid = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
$acl.AddAccessRule([System.Security.AccessControl.FileSystemAccessRule]::new(
  $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow'))
Set-Acl -LiteralPath $env:MYNTRA_CONCORD_PROFILE_DIR -AclObject $acl
''',
            ],
            environment: {'MYNTRA_CONCORD_PROFILE_DIR': directory.path},
          )
        : await Process.run('/bin/chmod', ['700', directory.path]);
    if (result.exitCode != 0) {
      throw const FileSystemException('Could not protect Concord profiles');
    }
  }
}
