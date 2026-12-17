enum ConcordWarningSeverity { info, warning }

final class ConcordCompatibilityWarning {
  final String proxyName;
  final String code;
  final ConcordWarningSeverity severity;
  final String message;

  const ConcordCompatibilityWarning({
    required this.proxyName,
    required this.code,
    required this.severity,
    required this.message,
  });

  @override
  bool operator ==(Object other) {
    return other is ConcordCompatibilityWarning &&
        other.proxyName == proxyName &&
        other.code == code &&
        other.severity == severity &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(proxyName, code, severity, message);
}

const concordSupportedOutboundTypes = <String>{
  'http',
  'socks5',
  'ss',
  'ssr',
  'vmess',
  'vless',
  'trojan',
  'hysteria',
  'hysteria2',
  'tuic',
  'anytls',
  'naive',
  'wireguard',
  'ssh',
  'mieru',
  'masque',
  'snell',
};

const concordServerlessTypes = <String>{
  'direct',
  'reject',
  'reject-drop',
  'rejectdrop',
  'dns',
  'pass',
  'passrule',
  'pass-rule',
  'rematch',
  'compatible',
  'myntra-udp',
};

const concordReservedProxyNames = <String>{
  'GLOBAL',
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'PASS',
  'Myntra',
  'Myntra UDP',
  'Safeguard',
  'Myntra-Select',
};

bool isConcordServerlessType(String type) {
  return concordServerlessTypes.contains(type.toLowerCase());
}

bool isConcordSupportedOutboundType(String type) {
  return concordSupportedOutboundTypes.contains(type.toLowerCase());
}

bool _hasTruthy(Map<Object?, Object?> map, String key) {
  final value = map[key];
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  return false;
}

bool _hasNonEmptyString(Map<Object?, Object?> map, String key) {
  final value = map[key];
  return value is String && value.trim().isNotEmpty;
}

List<ConcordCompatibilityWarning> analyzeOutboundCompatibility(
  List<Map<String, dynamic>> proxies,
) {
  final warnings = <ConcordCompatibilityWarning>[];
  for (final proxy in proxies) {
    final name = (proxy['name'] as String?) ?? '';
    final type = ((proxy['type'] as String?) ?? '').toLowerCase();
    if (type.isEmpty) {
      continue;
    }
    if (!isConcordSupportedOutboundType(type) &&
        !isConcordServerlessType(type)) {
      warnings.add(
        ConcordCompatibilityWarning(
          proxyName: name,
          code: 'unsupported_protocol',
          severity: ConcordWarningSeverity.warning,
          message: 'Outbound type "$type" is not supported by Concord.',
        ),
      );
      continue;
    }
    if (type == 'naive') {
      final tls = proxy['tls'];
      final hasCustomRoot =
          _hasNonEmptyString(proxy, 'certificate') ||
          _hasNonEmptyString(proxy, 'ca') ||
          (tls is Map &&
              (_hasNonEmptyString(tls, 'certificate') ||
                  _hasNonEmptyString(tls, 'certificate_path')));
      if (hasCustomRoot) {
        warnings.add(
          ConcordCompatibilityWarning(
            proxyName: name,
            code: 'naive_custom_root_unsupported',
            severity: ConcordWarningSeverity.warning,
            message:
                'Concord Naive does not support custom root certificates; pin with fingerprint or set skip-cert-verify.',
          ),
        );
      }
      if (_hasTruthy(proxy, 'quic')) {
        warnings.add(
          ConcordCompatibilityWarning(
            proxyName: name,
            code: 'naive_quic_stack',
            severity: ConcordWarningSeverity.info,
            message:
                'Concord Naive QUIC uses quinn/rustls rather than Chromium BoringSSL.',
          ),
        );
      }
      if (!_hasTruthy(proxy, 'udp-over-tcp')) {
        warnings.add(
          ConcordCompatibilityWarning(
            proxyName: name,
            code: 'naive_udp_requires_pairing',
            severity: ConcordWarningSeverity.info,
            message:
                'Naive without udp-over-tcp relies on a same-server Hysteria2/TUIC/Hysteria carrier for UDP or rejects UDP.',
          ),
        );
      }
    }
  }
  return warnings;
}

bool proxySupportsUdpByConfig(Map<String, dynamic> proxy) {
  final type = ((proxy['type'] as String?) ?? '').toLowerCase();
  if (isConcordServerlessType(type)) {
    return false;
  }
  switch (type) {
    case 'http':
      return false;
    case 'naive':
      return _hasTruthy(proxy, 'udp-over-tcp');
    case 'hysteria2':
    case 'hysteria':
    case 'tuic':
    case 'wireguard':
    case 'masque':
      return proxy['udp'] != false;
    default:
      return _hasTruthy(proxy, 'udp');
  }
}
