import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:async/async.dart';
import 'package:fl_clash/common/yaml.dart';
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart' show YamlException;

import 'concord_network.dart';
import 'ipc_auth.dart';
import 'launcher.dart';
import 'model.dart';

const _timeout = Duration(seconds: 10);

final class ConcordDesktop {
  final String executable;

  const ConcordDesktop(this.executable);

  Future<String?> validate(String path) => _run((rpc, home) async {
    final profile = await File(path).copy('${home.path}/profile.yaml');
    return rpc.validate(profile.path).timeout(_timeout);
  });

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> links,
  ) => _run((rpc, _) => rpc.decodeShareLinks(links));

  Future<void> validateProxies(List<Map<String, dynamic>> proxies) =>
      _run((rpc, _) async {
        final result = await rpc
            ._call('validate.proxies', {'proxies': proxies})
            .timeout(_timeout);
        if ((result['issues'] as List).isNotEmpty) {
          throw const FormatException('Invalid Concord profile');
        }
      });

  Future<void> forwardLocal({
    required int proxyPort,
    required int originPort,
    required Future<void> Function() whileRunning,
  }) => _run((rpc, home) async {
    final config = File('${home.path}/config.yaml');
    await config.writeAsString(
      'mixed-port: $proxyPort\n'
      'allow-lan: false\n'
      'bind-address: 127.0.0.1\n'
      'rules:\n'
      '  - AND,((IP-CIDR,127.0.0.1/32,no-resolve),(DST-PORT,$originPort)),DIRECT\n'
      '  - MATCH,REJECT\n',
    );
    final issue = await rpc.validate(config.path).timeout(_timeout);
    if (issue != null) {
      throw FormatException(issue);
    }
    await rpc.command('config.apply');
    await rpc.command('engine.start');
    await whileRunning();
    await rpc.command('engine.stop');
  });

  Future<ConcordProfile> load(String path) async =>
      loadContent(await File(path).readAsString());

  Future<ConcordProfile> loadContent(String source) async {
    final port = await reserveLoopbackPort();
    final config = await Isolate.run(() => buildConcordProfile(source, port));
    final rpc = await _open();
    try {
      await _protectProfileHome(rpc.home);
      final file = File('${rpc.home.path}/config.yaml');
      await file.writeAsString(config.content);
      final issue = await rpc.validate(file.path).timeout(_timeout);
      if (issue != null) {
        throw const FormatException('Invalid Concord profile');
      }
      await rpc.command('config.apply');
      await file.delete();
      final group = await rpc.group();
      if (!listEquals(group.nodes, config.names) ||
          !group.nodes.contains(group.selected)) {
        throw const FormatException('Missing selector');
      }
      await rpc.command('engine.start');
      final engine = (await rpc.hello())['engine'] as Map;
      if (engine['state'] != 'running' ||
          (engine['faults'] as List?)?.isNotEmpty == true) {
        throw StateError('Concord could not start its listener');
      }
      return _Profile(rpc, port, group.nodes, group.selected);
    } catch (_) {
      await rpc.close();
      rethrow;
    }
  }

  Future<T> _run<T>(Future<T> Function(_Session, Directory) action) async {
    final rpc = await _open();
    try {
      return await action(rpc, rpc.home);
    } finally {
      await rpc.close();
    }
  }

  Future<_Session> _open() async {
    final home = await Directory.systemTemp.createTemp('myntra-concord-');
    CoreProcessLease? lease;
    Socket? socket;
    try {
      final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      try {
        final token = createCoreSessionId();
        final process = await Process.start(executable, ['${listener.port}']);
        lease = DirectCoreLease(sessionId: token, process: process);
        unawaited(process.stdout.drain<void>());
        unawaited(process.stderr.drain<void>());
        process.stdin.writeln(token);
        await process.stdin.close().timeout(_timeout);
        socket = await listener.first.timeout(_timeout);
        final rpc = _Session(socket, home, lease, process.exitCode);
        await rpc.connect(token).timeout(_timeout);
        return rpc;
      } finally {
        await listener.close();
      }
    } catch (_) {
      socket?.destroy();
      await _release(home, lease);
      rethrow;
    }
  }
}

@visibleForTesting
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

@visibleForTesting
String concordPowerShellPath(String? systemRoot) => p.windows.join(
  systemRoot != null && RegExp(r'^[a-zA-Z]:[\\/]').hasMatch(systemRoot)
      ? systemRoot
      : r'C:\Windows',
  'System32',
  'WindowsPowerShell',
  'v1.0',
  'powershell.exe',
);

Future<void> _protectProfileHome(Directory home) async {
  final result = Platform.isWindows
      ? await Process.run(
          concordPowerShellPath(Platform.environment['SystemRoot']),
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
Set-Acl -LiteralPath $env:MYNTRA_CONCORD_SESSION_HOME -AclObject $acl
''',
          ],
          environment: {'MYNTRA_CONCORD_SESSION_HOME': home.path},
        )
      : await Process.run('/bin/chmod', ['700', home.path]);
  if (result.exitCode != 0) {
    throw const FileSystemException('Could not protect Concord session home');
  }
}

Future<void> _release(Directory home, CoreProcessLease? lease) async {
  try {
    if (lease != null && !(await lease.stop(_timeout)).exitConfirmed) {
      throw StateError('Concord did not stop');
    }
  } finally {
    await home.delete(recursive: true);
  }
}

Future<int> reserveLoopbackPort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

const _selector = 'Myntra-Select';

/// Import inline outbounds only; never inherit the source's network settings.
@visibleForTesting
({String content, List<String> names}) buildConcordProfile(
  String source,
  int port, {
  ConcordNetworkOptions? network,
}) {
  final Object? document;
  try {
    document = loadPlainYaml(source);
  } on YamlException {
    throw const FormatException('Invalid YAML');
  }
  final nodes = document is Map ? document['proxies'] : null;
  if (nodes is! List || nodes.isEmpty) {
    throw const FormatException('No inline proxies');
  }
  final names = <String>{};
  for (final node in nodes) {
    if (node is! Map ||
        node['server'] is! String ||
        node['type'] is! String ||
        (node['type'] as String).toLowerCase() == 'direct') {
      throw const FormatException('Invalid proxy');
    }
    final name = node['name'];
    if (name is! String ||
        name.trim().isEmpty ||
        !names.add(name) ||
        const {
          _selector,
          'GLOBAL',
          'DIRECT',
          'REJECT',
          'PASS',
        }.contains(name)) {
      throw const FormatException('Invalid proxy name');
    }
  }
  final content = jsonEncode({
    'mixed-port': port,
    'bind-address': '127.0.0.1',
    'allow-lan': false,
    if (network != null) ...buildConcordNetworkConfig(network),
    'proxies': nodes,
    'proxy-groups': [
      {'name': _selector, 'type': 'select', 'proxies': names.toList()},
    ],
    'rules': [
      'NETWORK,TCP,$_selector',
      'NETWORK,UDP,$_selector',
      'MATCH,REJECT',
    ],
  });
  return (content: content, names: names.toList());
}

abstract interface class ConcordProfile {
  int get port;
  List<String> get nodes;
  String get selected;
  Future<int> get exitCode;
  Future<void> select(String name);
  Future<void> close();
}

final class _Profile implements ConcordProfile {
  final _Session _rpc;
  @override
  final int port;
  @override
  final List<String> nodes;
  @override
  String selected;
  @override
  Future<int> get exitCode => _rpc.exitCode;
  bool _selecting = false;

  _Profile(this._rpc, this.port, this.nodes, this.selected);

  @override
  Future<void> select(String name) async {
    if (_selecting || !nodes.contains(name)) {
      throw StateError('Invalid selection');
    }
    _selecting = true;
    try {
      await _rpc
          ._call('proxy.select', {'group': _selector, 'proxy': name})
          .timeout(_timeout);
      final group = await _rpc.group();
      if (group.selected != name) {
        throw StateError('Selection was not applied');
      }
      selected = name;
    } catch (_) {
      await close();
      rethrow;
    } finally {
      _selecting = false;
    }
  }

  @override
  Future<void> close() => _rpc.close();
}

final class _Session {
  final Socket socket;
  final Directory home;
  final CoreProcessLease lease;
  final Future<int> exitCode;
  final ChunkedStreamReader<int> input;
  int _id = 0;
  Future<void>? _closing;

  _Session(this.socket, this.home, this.lease, this.exitCode)
    : input = ChunkedStreamReader<int>(socket);

  Future<void> close() => _closing ??= _close();

  Future<void> _close() async {
    socket.destroy();
    try {
      await input.cancel();
    } finally {
      await _release(home, lease);
    }
  }

  Future<void> connect(String token) async {
    final auth = IpcHandshake(token);
    await _send(auth.receive(await _read(16))!);
    auth.receive(await _read(32));
    if ((await hello())['protocol'] != 1) {
      throw const FormatException('Unsupported Concord protocol');
    }
    await _call('core.init', {'home': home.path});
  }

  Future<Map<String, dynamic>> hello() => _call('core.hello', {
    'protocol': {'min': 1, 'max': 1},
    'client': {'name': 'Myntra', 'version': 'developer'},
  }).timeout(_timeout);

  Future<({List<String> nodes, String selected})> group() async {
    final result = await _call('proxy.groups', {}).timeout(_timeout);
    final group = (result['groups'] as List).singleWhere(
      (item) => item['name'] == _selector,
    );
    return (
      nodes: List<String>.unmodifiable(group['all'] as List),
      selected: group['now'] as String,
    );
  }

  Future<String?> validate(String path) async {
    final result = await _call('config.validate', {
      'profile': {'path': path},
    });
    final issues = result['issues'] as List;
    return issues.isEmpty
        ? null
        : issues.map((issue) => issue['message'] as String).join('\n');
  }

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> links,
  ) async {
    final result = await _call('convert.decodeLinks', {
      'lines': links,
    }).timeout(_timeout);
    return normalizeConcordLinks(links, result['results'] as List);
  }

  Future<void> command(String method) async {
    await _call(method, {}).timeout(_timeout);
  }

  Future<Map<String, dynamic>> _call(
    String method,
    Map<String, Object> params,
  ) async {
    final id = ++_id;
    await _send(
      utf8.encode(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': id,
          'method': method,
          'params': params,
        }),
      ),
    );
    final reply = jsonDecode(utf8.decode(await _read(1 << 20))) as Map;
    if (reply['jsonrpc'] != '2.0' || reply['id'] != id) {
      throw const FormatException('Unexpected Concord response');
    }
    if (reply.containsKey('error')) {
      throw StateError('Concord rejected $method');
    }
    return reply['result'] as Map<String, dynamic>;
  }

  Future<void> _send(List<int> body) {
    final header = ByteData(4)..setUint32(0, body.length, Endian.little);
    socket.add(header.buffer.asUint8List());
    socket.add(body);
    return socket.flush();
  }

  Future<Uint8List> _read(int limit) async {
    final header = await input.readBytes(4);
    if (header.length != 4) {
      throw const FormatException('Missing Concord frame header');
    }
    final length = ByteData.sublistView(header).getUint32(0, Endian.little);
    if (length == 0 || length > limit) {
      throw const FormatException('Invalid Concord frame length');
    }
    final body = await input.readBytes(length);
    if (body.length != length) {
      throw const FormatException('Truncated Concord frame');
    }
    return body;
  }
}
