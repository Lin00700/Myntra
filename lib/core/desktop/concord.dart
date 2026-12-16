import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:async/async.dart';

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

  Future<T> _run<T>(Future<T> Function(_Session, Directory) action) async {
    final home = await Directory.systemTemp.createTemp('myntra-concord-');
    try {
      final listener = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      try {
        return await _launch(listener, home, action);
      } finally {
        await listener.close();
      }
    } finally {
      await home.delete(recursive: true);
    }
  }

  Future<T> _launch<T>(
    ServerSocket listener,
    Directory home,
    Future<T> Function(_Session, Directory) action,
  ) async {
    final token = createCoreSessionId();
    final process = await Process.start(executable, ['${listener.port}']);
    final lease = DirectCoreLease(sessionId: token, process: process);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    try {
      process.stdin.writeln(token);
      await process.stdin.close().timeout(_timeout);
      final socket = await listener.first.timeout(_timeout);
      final rpc = _Session(socket);
      try {
        await rpc.connect(token, home.path).timeout(_timeout);
        return await action(rpc, home);
      } finally {
        socket.destroy();
        await rpc.input.cancel();
      }
    } finally {
      await _stop(lease);
    }
  }

  Future<void> _stop(CoreProcessLease lease) async {
    final result = await lease.stop(_timeout);
    if (!result.exitConfirmed) {
      throw StateError('Concord did not stop');
    }
  }
}

final class _Session {
  final Socket socket;
  final ChunkedStreamReader<int> input;
  int _id = 0;

  _Session(this.socket) : input = ChunkedStreamReader<int>(socket);

  Future<void> connect(String token, String home) async {
    final auth = IpcHandshake(token);
    await _send(auth.receive(await _read(16))!);
    auth.receive(await _read(32));
    final hello = await _call('core.hello', {
      'protocol': {'min': 1, 'max': 1},
      'client': {'name': 'Myntra', 'version': 'developer'},
    });
    if (hello['protocol'] != 1) {
      throw const FormatException('Unsupported Concord protocol');
    }
    await _call('core.init', {'home': home});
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
