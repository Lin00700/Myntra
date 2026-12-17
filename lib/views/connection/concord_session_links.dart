import 'dart:convert';

import 'package:fl_clash/common/input_entries.dart';
import 'package:fl_clash/common/string.dart';
import 'package:fl_clash/core/desktop/concord.dart';
import 'package:fl_clash/providers/state.dart'
    show freeProxyName, linkProxyName, reservedCustomProxyNames;

final class ConcordSessionLinks {
  final ConcordDesktop core;
  List<Map<String, dynamic>> _nodes = [];

  ConcordSessionLinks(this.core);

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
    if (decoded.any((definitions) => definitions.isEmpty)) {
      throw const FormatException('Invalid share links');
    }
    final taken = {
      ...reservedCustomProxyNames,
      'Myntra-Select',
      for (final node in _nodes) node['name'] as String,
    };
    final nodes = [
      ..._nodes,
      for (final definition in decoded.expand((line) => line))
        {
          ...definition,
          'name': freeProxyName(linkProxyName(definition), taken),
        },
    ];
    await core.validateProxies(nodes);
    _nodes = nodes;
    return nodes.first['name'] as String;
  }

  Future<ConcordProfile> connect() =>
      core.loadContent(jsonEncode({'proxies': _nodes}));
}
