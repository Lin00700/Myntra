import 'dart:convert';

import 'concord_session_rpc.dart';

Future<List<List<Map<String, dynamic>>>> decodeConcordShareLinks(
  ConcordRpc rpc,
  List<String> links,
) async {
  final result = await rpc.call('convert.decodeLinks', {'lines': links});
  return normalizeConcordLinks(links, result['results'] as List);
}

List<List<Map<String, dynamic>>> normalizeConcordLinks(
  List<String> links,
  List<dynamic> results,
) {
  if (results.length != links.length) {
    throw const FormatException('Unexpected Concord link results');
  }
  return [
    for (final (index, line) in results.indexed)
      [
        for (final proxy in line as List)
          _normalizeProxyLink(links[index], proxy as Map<String, dynamic>),
      ],
  ];
}

Map<String, dynamic> _normalizeProxyLink(
  String link,
  Map<String, dynamic> proxy,
) {
  if (proxy['type'] == 'http' && proxy['tls'] == true) {
    return {...proxy, 'skip-cert-verify': false};
  }
  return _restoreSocksPassword(link, proxy);
}

Map<String, dynamic> _restoreSocksPassword(
  String link,
  Map<String, dynamic> proxy,
) {
  if (proxy['type'] != 'socks5' || proxy['password'] != '') return proxy;
  final uri = Uri.tryParse(link);
  if (uri == null ||
      !const {'socks', 'socks5', 'socks5h'}.contains(uri.scheme)) {
    return proxy;
  }
  final userInfo = uri.userInfo;
  final String username;
  final String password;
  try {
    final separator = userInfo.indexOf(':');
    if (separator >= 0) {
      username = Uri.decodeComponent(userInfo.substring(0, separator));
      password = Uri.decodeComponent(userInfo.substring(separator + 1));
    } else {
      final encoded = Uri.decodeComponent(userInfo);
      final decoded = base64.decode(base64.normalize(encoded));
      final canonical = base64.encode(decoded);
      if (encoded != canonical && encoded != canonical.split('=').first) {
        return proxy;
      }
      final credentials = utf8.decode(decoded);
      final split = credentials.indexOf(':');
      if (split < 0) return proxy;
      username = credentials.substring(0, split);
      password = credentials.substring(split + 1);
    }
  } on FormatException {
    return proxy;
  }
  if (username != proxy['username'] || !password.contains(':')) return proxy;
  return {...proxy, 'password': password};
}
