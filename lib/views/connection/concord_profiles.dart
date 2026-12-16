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
  final base = switch (operatingSystem) {
    'windows' => environment['LOCALAPPDATA'],
    'macos' =>
      home == null ? null : path.join(home, 'Library', 'Application Support'),
    'linux' =>
      environment['XDG_DATA_HOME'] ??
          (home == null ? null : path.join(home, '.local', 'share')),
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
    final file = _links;
    return await file.exists() ? file.path : null;
  }

  Future<String> importFile(String path) async {
    final file = File(p.join(directory.path, 'imported.yaml'));
    await file.writeAsStringAtomically(await File(path).readAsString());
    return file.path;
  }

  Future<String> addLinks(String text) async {
    final parsed = parseUrlInput(text, isValid: (link) => link.isShareLink);
    if (!parsed.isValid || parsed.entries.isEmpty) {
      throw const FormatException('Invalid share links');
    }
    final decoded = await core.decodeShareLinks(parsed.entries);
    if (decoded.length != parsed.entries.length ||
        decoded.any((definitions) => definitions.isEmpty)) {
      throw const FormatException('Invalid share links');
    }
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
      nodes.add({...definition, 'name': name});
    }
    await file.writeAsStringAtomically(jsonEncode({'proxies': nodes}));
    return file.path;
  }
}
