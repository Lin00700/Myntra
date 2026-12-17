const concordUdpCarrierGroup = 'Myntra UDP';

const _udpOnlyTypes = <String>{'hysteria2', 'hysteria', 'tuic'};

const _udpCarrierRanks = <String, int>{
  'hysteria2': 0,
  'tuic': 1,
  'hysteria': 2,
};

const _notCarriers = <String>{
  'direct',
  'reject',
  'reject-drop',
  'rejectdrop',
  'compatible',
  'pass',
  'passrule',
  'dns',
  'rematch',
  'relay',
  'selector',
  'select',
  'fallback',
  'urltest',
  'url-test',
  'loadbalance',
  'load-balance',
  'pair',
  'myntra-udp',
};

const _protocolWords = <String>{
  'naive',
  'http',
  'https',
  'socks',
  'socks5',
  'ss',
  'ssr',
  'shadowsocks',
  'vmess',
  'vless',
  'trojan',
  'tuic',
  'hysteria',
  'hysteria2',
  'hy2',
  'reality',
  'anytls',
  'wireguard',
  'wg',
};

final class ConcordOutboundCandidate {
  final String name;
  final String type;
  final String server;
  final bool supportUdp;

  const ConcordOutboundCandidate({
    required this.name,
    required this.type,
    required this.server,
    required this.supportUdp,
  });
}

bool isPairedUdpNode(Map<String, dynamic> proxy, Set<String> naiveServers) {
  final type = ((proxy['type'] as String?) ?? '').toLowerCase();
  final server = (proxy['server'] as String?) ?? '';
  return _udpOnlyTypes.contains(type) &&
      naiveServers.contains(normalizeServerHost(server));
}

String normalizeServerHost(String addr) {
  var host = addr.trim();
  if (host.startsWith('[')) {
    final end = host.indexOf(']');
    if (end > 0) {
      host = host.substring(1, end);
    }
  } else {
    final firstColon = host.indexOf(':');
    final lastColon = host.lastIndexOf(':');
    if (firstColon > 0 && firstColon == lastColon) {
      host = host.substring(0, firstColon);
    }
  }
  host = host.toLowerCase();
  if (host.endsWith('.')) {
    host = host.substring(0, host.length - 1);
  }
  return host;
}

String? pairUdpCarrier(
  ConcordOutboundCandidate? selected,
  List<ConcordOutboundCandidate> candidates,
) {
  if (selected == null || _isNotCarrier(selected.type)) {
    return null;
  }
  if (selected.supportUdp) {
    return selected.name;
  }
  final host = normalizeServerHost(selected.server);
  if (host.isEmpty) {
    return null;
  }
  final words = _nodeWordsOf(selected.name);
  ConcordOutboundCandidate? best;
  _NameAffinity? bestAffinity;
  for (final candidate in candidates) {
    if (!candidate.supportUdp ||
        _isNotCarrier(candidate.type) ||
        normalizeServerHost(candidate.server) != host) {
      continue;
    }
    final affinity = _affinityTo(words, candidate.name);
    if (best == null ||
        _closerCarrier(candidate, affinity, best, bestAffinity!)) {
      best = candidate;
      bestAffinity = affinity;
    }
  }
  return best?.name;
}

bool _isNotCarrier(String type) => _notCarriers.contains(type.toLowerCase());

int _rankCarrier(ConcordOutboundCandidate candidate) {
  return _udpCarrierRanks[candidate.type.toLowerCase()] ??
      _udpCarrierRanks.length;
}

bool _closerCarrier(
  ConcordOutboundCandidate candidate,
  _NameAffinity affinity,
  ConcordOutboundCandidate best,
  _NameAffinity bestAffinity,
) {
  final order = affinity.compareTo(bestAffinity);
  if (order != 0) {
    return order > 0;
  }
  final candidateRank = _rankCarrier(candidate);
  final bestRank = _rankCarrier(best);
  if (candidateRank != bestRank) {
    return candidateRank < bestRank;
  }
  return candidate.name.compareTo(best.name) < 0;
}

final class _WordOverlap {
  final int shared;
  final int union;

  const _WordOverlap(this.shared, this.union);

  int compareTo(_WordOverlap other) {
    return (shared * other.union).compareTo(other.shared * union);
  }
}

final class _NameAffinity {
  final _WordOverlap line;
  final _WordOverlap rest;

  const _NameAffinity(this.line, this.rest);

  int compareTo(_NameAffinity other) {
    final lineOrder = line.compareTo(other.line);
    if (lineOrder != 0) {
      return lineOrder;
    }
    return rest.compareTo(other.rest);
  }
}

final class _NodeWords {
  final Set<String> line;
  final Set<String> rest;

  const _NodeWords(this.line, this.rest);
}

_WordOverlap _overlapOf(Set<String> words, Set<String> other) {
  var shared = 0;
  for (final word in other) {
    if (words.contains(word)) {
      shared++;
    }
  }
  final union = words.length + other.length - shared;
  return _WordOverlap(shared, union > 0 ? union : 1);
}

_NameAffinity _affinityTo(_NodeWords words, String name) {
  final other = _nodeWordsOf(name);
  return _NameAffinity(
    _overlapOf(words.line, other.line),
    _overlapOf(words.rest, other.rest),
  );
}

bool _isRateWord(String word) {
  if (word.length < 2) {
    return false;
  }
  final String digits;
  if (word.startsWith('x')) {
    digits = word.substring(1);
  } else if (word.endsWith('x')) {
    digits = word.substring(0, word.length - 1);
  } else {
    return false;
  }
  for (var i = 0; i < digits.length; i++) {
    final code = digits.codeUnitAt(i);
    if (code < 0x30 || code > 0x39) {
      return false;
    }
  }
  return true;
}

final _nonWordPattern = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _digitPattern = RegExp(r'\p{N}', unicode: true);

_NodeWords _nodeWordsOf(String name) {
  final line = <String>{};
  final rest = <String>{};
  for (final word in name.toLowerCase().split(_nonWordPattern)) {
    if (word.isEmpty || _protocolWords.contains(word) || _isRateWord(word)) {
      continue;
    }
    if (_digitPattern.hasMatch(word)) {
      line.add(word);
    } else {
      rest.add(word);
    }
  }
  return _NodeWords(line, rest);
}
