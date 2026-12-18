import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dartssh2/dartssh2.dart';
import 'package:dio/dio.dart';
import 'package:fl_clash/common/mintyx_deploy.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_ssh.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../helpers/app_paths.dart';
import '../helpers/fake_panel.dart';

class _LoopbackSshChannel implements SSHSocket {
  _LoopbackSshChannel(this._onRequest) {
    _outgoing.stream.listen((chunk) async {
      final bytes = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
      _requestBuffer.add(bytes);
      final data = _requestBuffer.toBytes();
      final text = latin1.decode(data);
      final headerEnd = text.indexOf('\r\n\r\n');
      if (headerEnd == -1) {
        return;
      }
      var contentLen = 0;
      for (final line in text.substring(0, headerEnd).split('\r\n')) {
        if (line.toLowerCase().startsWith('content-length:')) {
          contentLen = int.tryParse(line.split(':').last.trim()) ?? 0;
        }
      }
      if (data.length < headerEnd + 4 + contentLen || _handled) {
        return;
      }
      _handled = true;
      await _onRequest(data, _incoming);
    });
  }

  final Future<void> Function(
    Uint8List requestBytes,
    StreamController<Uint8List> response,
  )
  _onRequest;
  final _incoming = StreamController<Uint8List>();
  final _outgoing = StreamController<List<int>>();
  final _requestBuffer = BytesBuilder(copy: false);
  final _done = Completer<void>();
  var _handled = false;
  var _closed = false;

  @override
  Stream<Uint8List> get stream => _incoming.stream;

  @override
  StreamSink<List<int>> get sink => _outgoing.sink;

  @override
  Future<void> get done => _done.future;

  @override
  Future<void> flush() async {}

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _outgoing.close();
    if (!_incoming.isClosed) {
      await _incoming.close();
    }
    if (!_done.isCompleted) {
      _done.complete();
    }
  }

  @override
  void destroy() {
    unawaited(close());
  }
}

Uint8List _buildElfBinary(int machine, String marker) {
  final header = Uint8List(64);
  header[0] = 0x7f;
  header[1] = 0x45;
  header[2] = 0x4c;
  header[3] = 0x46;
  header[4] = 2;
  header[5] = 1;
  header[6] = 1;
  final view = ByteData.sublistView(header);
  view.setUint16(16, 2, Endian.little);
  view.setUint16(18, machine, Endian.little);
  final tail = utf8.encode(marker);
  return Uint8List.fromList([...header, ...tail]);
}

Uint8List _sshBinaryPacket(int msgId, List<int> body) {
  final payloadLen = 1 + body.length;
  var padLen = 8 - ((4 + 1 + payloadLen) % 8);
  if (padLen < 4) {
    padLen += 8;
  }
  final packetLen = 1 + payloadLen + padLen;
  final out = Uint8List(4 + packetLen);
  final view = ByteData.sublistView(out);
  view.setUint32(0, packetLen);
  out[4] = padLen;
  out[5] = msgId;
  out.setRange(6, 6 + body.length, body);
  return out;
}

class _FakeDioAdapter implements HttpClientAdapter {
  _FakeDioAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _handler(options);

  @override
  void close({bool force = false}) {}
}

enum _SudoBehavior { passwordless, requiresPassword, denied }

class _MockMintyxVps {
  _MockMintyxVps({
    PinnedHostKey? hostKey,
    this.os = 'Linux',
    this.unameArch = 'x86_64',
    this.systemd = true,
  }) : hostKey = hostKey ?? PinnedHostKey.tryParse(fakeSshHostKey)!;

  PinnedHostKey hostKey;
  var supplyWireHostKey = true;
  String os;
  String unameArch;
  bool systemd;

  var rootPassword = 'root-secret';
  var sudoUser = 'ubuntu';
  var sudoPassword = 'sudo-secret';
  var sudoBehavior = _SudoBehavior.requiresPassword;
  final allowedRootKeys = <String>{};

  var remotePanelDownloadProblem = '';
  var corruptNextUpload = false;
  var hasDatabase = false;
  var needsSetup = true;
  var setupKey = 'setup_key_abc123';
  var panelAnswering = true;
  var realityCoverSite = 'www.example.com';
  var failFirewall = false;
  var failDomainCert = false;
  var firewallBackend = 'ufw';
  var panelHasTls = false;
  var panelTooOld = false;
  var tooManyTokens = false;
  var sshdForwardResult = 'applied';
  var failFirstLinkDialAfterReload = false;
  var allowLinkShellExecution = false;
  var failLinkStatus = false;

  String? adminUser;
  String? adminPassword;
  String publicHost = '';
  final installedFiles = <String, Uint8List>{};
  final tempUploads = <String, Uint8List>{};
  final linkAuthorizedLines = <String>[];
  final activeTokensById =
      <int, ({String name, String token, String sha256})>{};
  final revokedTokenIds = <int>[];
  final revokedTokenSha256s = <String>[];
  final executedScripts = <String>[];
  final lines = <Map<String, Object?>>[];
  final visitors = <Map<String, Object?>>[];

  var _nextTokenId = 10;
  var _nextLineId = 1;
  var _nextVisitorId = 1;
  var _linkDialCount = 0;

  void seedExistingPairedToken(String token, String pubKeyAuthorized) {
    final digest = sha256.convert(utf8.encode(token)).toString();
    final id = _nextTokenId++;
    activeTokensById[id] = (name: 'Myntra', token: token, sha256: digest);
    linkAuthorizedLines.add(
      'restrict,port-forwarding,permitopen="127.0.0.1:8088" '
      '$pubKeyAuthorized myntra old 2026-01-01',
    );
  }

  MintyxSshConnector get connector =>
      ({
        required host,
        required port,
        required user,
        required identities,
        required password,
        required hostkeyAlgorithms,
        required onVerifyHostKey,
        required connectTimeout,
      }) async {
        if (hostkeyAlgorithms != null) {
          final allowedNames = {
            for (final algo in hostkeyAlgorithms) algo.name,
          };
          final matchesAny = hostKey.allowedNegotiatedTypes.any(
            allowedNames.contains,
          );
          if (!matchesAny) {
            return Future<MintyxSshSessionHandle>.error(
              SSHHandshakeError('No matching host key algorithm'),
            );
          }
        }
        final negotiatedType = hostKey.allowedNegotiatedTypes.first;
        final wireKey = supplyWireHostKey ? hostKey : null;
        if (!onVerifyHostKey(
          negotiatedType,
          hostKey.sha256FingerprintBytes,
          wireKey,
        )) {
          return Future<MintyxSshSessionHandle>.error(
            SSHHostkeyError('Host key rejected'),
          );
        }

        if (user == 'mintyx-link') {
          _linkDialCount++;
          if (failFirstLinkDialAfterReload && _linkDialCount == 1) {
            throw const SocketException('sshd reloading');
          }
          final authed = _authenticateLink(identities);
          if (!authed) {
            return Future<MintyxSshSessionHandle>.error(
              SSHAuthFailError('mintyx-link key not authorized'),
            );
          }
          return _MockSshHandle(this, user: user, wireHostKey: wireKey);
        }

        final authed = _authenticateAdmin(user, identities, password);
        if (!authed) {
          return Future<MintyxSshSessionHandle>.error(
            SSHAuthFailError('Bad credentials for $user'),
          );
        }
        return _MockSshHandle(this, user: user, wireHostKey: wireKey);
      };

  bool _authenticateLink(List<SSHKeyPair>? identities) {
    if (identities == null || identities.isEmpty) {
      return false;
    }
    for (final key in identities) {
      final pub = '${key.name} ${base64.encode(key.toPublicKey().encode())}';
      if (linkAuthorizedLines.any((line) => line.contains(pub))) {
        return true;
      }
    }
    return false;
  }

  bool _authenticateAdmin(
    String user,
    List<SSHKeyPair>? identities,
    String? password,
  ) {
    if (identities != null && identities.isNotEmpty) {
      for (final key in identities) {
        final pub = '${key.name} ${base64.encode(key.toPublicKey().encode())}';
        if (allowedRootKeys.contains(pub)) {
          return true;
        }
      }
    }
    if (user == 'root' && password == rootPassword) {
      return true;
    }
    if (user == sudoUser && password == sudoPassword) {
      return true;
    }
    return false;
  }

  Future<MintyxExecOutcome> handleExec(
    String loginUser,
    String command,
    Uint8List stdinBytes,
  ) async {
    if (loginUser == 'mintyx-link') {
      return (
        exitCode: allowLinkShellExecution ? 0 : 1,
        stdout: Uint8List(0),
        stderr: Uint8List.fromList(
          utf8.encode('This account is currently not available.\n'),
        ),
      );
    }
    if (command == 'id -u') {
      final uid = loginUser == 'root' ? '0\n' : '1000\n';
      return (
        exitCode: 0,
        stdout: Uint8List.fromList(utf8.encode(uid)),
        stderr: Uint8List(0),
      );
    }
    if (command == 'sudo -k -n true') {
      final ok = sudoBehavior == _SudoBehavior.passwordless;
      return (
        exitCode: ok ? 0 : 1,
        stdout: Uint8List(0),
        stderr: Uint8List.fromList(
          utf8.encode(ok ? '' : 'sudo: a password is required\n'),
        ),
      );
    }
    if (command == "sudo -k -S -p '' true") {
      final given = utf8.decode(stdinBytes).trim();
      final ok =
          sudoBehavior == _SudoBehavior.requiresPassword &&
          given == sudoPassword;
      return (
        exitCode: ok ? 0 : 1,
        stdout: Uint8List(0),
        stderr: Uint8List.fromList(
          utf8.encode(ok ? '' : 'sudo: 1 incorrect password attempt\n'),
        ),
      );
    }
    if (command.startsWith('umask 077; t=\$(mktemp /tmp/mintyx-upload.')) {
      final tmpName = '/tmp/mintyx-upload.${tempUploads.length + 1}';
      tempUploads[tmpName] = stdinBytes;
      return (
        exitCode: 0,
        stdout: Uint8List.fromList(utf8.encode('$tmpName\n')),
        stderr: Uint8List(0),
      );
    }
    if (command.startsWith("rm -f '/tmp/mintyx-upload.")) {
      final path = command.substring("rm -f '".length, command.length - 1);
      tempUploads.remove(path);
      return (exitCode: 0, stdout: Uint8List(0), stderr: Uint8List(0));
    }

    var scriptText = utf8.decode(stdinBytes);
    if (command.contains('IFS= read -r _')) {
      final firstNl = scriptText.indexOf('\n');
      final pwLine = firstNl == -1 ? '' : scriptText.substring(0, firstNl);
      if (pwLine != sudoPassword) {
        return (
          exitCode: 1,
          stdout: Uint8List(0),
          stderr: Uint8List.fromList(utf8.encode('sudo password rejected\n')),
        );
      }
      final secondNl = scriptText.indexOf('\n', firstNl + 1);
      scriptText = scriptText.substring(secondNl + 1);
    }

    return _runRootScript(scriptText);
  }

  MintyxExecOutcome _reply(
    String stdout, {
    int exitCode = 0,
    String stderr = '',
  }) => (
    exitCode: exitCode,
    stdout: Uint8List.fromList(utf8.encode(stdout)),
    stderr: Uint8List.fromList(utf8.encode(stderr)),
  );

  Map<String, String> _parseVars(String scriptText) {
    final vars = <String, String>{};
    final pattern = RegExp(r"^([A-Z0-9_]+)='(.*)'$", multiLine: true);
    for (final match in pattern.allMatches(scriptText)) {
      vars[match.group(1)!] = match.group(2)!.replaceAll(r"'\''", "'");
    }
    return vars;
  }

  MintyxExecOutcome _runRootScript(String scriptText) {
    final firstLine = scriptText.split('\n').first.trim();
    final scriptName = firstLine.startsWith('# mintyx:')
        ? firstLine.substring('# mintyx:'.length)
        : 'unknown';
    executedScripts.add(scriptName);
    final vars = _parseVars(scriptText);

    switch (scriptName) {
      case 'inspect':
        return _reply(
          'os=$os\narch=$unameArch\nsystemd=${systemd ? '1' : '0'}\n',
        );
      case 'panel-download':
        if (remotePanelDownloadProblem.isNotEmpty) {
          return _reply(
            'problem=$remotePanelDownloadProblem\n',
            exitCode: 11,
            stderr: 'curl failed\n',
          );
        }
        final dest = vars['DEST']!;
        final had = installedFiles.containsKey(dest);
        installedFiles[dest] = Uint8List.fromList(utf8.encode('mintyx-bin'));
        return _reply('panel=${had ? 'updated' : 'downloaded'}\n');
      case 'file-sha256':
        final file = vars['FILE']!;
        final existing = installedFiles[file];
        final sum = existing == null ? '' : sha256.convert(existing).toString();
        return _reply('sha256=$sum\n');
      case 'install-file':
        final src = vars['SRC']!;
        final dest = vars['DEST']!;
        final expected = vars['SHA256']!;
        final uploaded = tempUploads.remove(src);
        if (uploaded == null) {
          return _reply('', exitCode: 1, stderr: 'missing upload $src\n');
        }
        final actual = sha256.convert(uploaded).toString();
        if (corruptNextUpload || actual != expected) {
          corruptNextUpload = false;
          return _reply('checksum=mismatch\n', exitCode: 3);
        }
        installedFiles[dest] = uploaded;
        return _reply('checksum=ok\n');
      case 'xray-install':
        final updateGeo = vars['UPDATE_GEO'] == '1';
        return _reply(
          'xray=installed\ngeo=${updateGeo ? 'updated' : 'installed'}\n',
        );
      case 'caddy-install':
        return _reply('caddy=installed\n');
      case 'service':
        final dbState = hasDatabase ? 'existing' : 'new';
        hasDatabase = true;
        final restarted = vars['RESTART'] == '1';
        return _reply(
          'database=$dbState\nservice=${restarted ? 'restarted' : 'started'}\n',
        );
      case 'service-log':
        return _reply('mintyx[99]: failed to bind port 8088\n');
      case 'setup-key':
        return _reply('key=${needsSetup ? setupKey : ''}\n');
      case 'firewall':
        if (failFirewall) {
          return _reply('', exitCode: 1, stderr: 'ufw failed\n');
        }
        return _reply('firewall=$firewallBackend\n');
      case 'panel-info':
        final tlsPart = panelHasTls ? ' -tls-cert /etc/mintyx/cert.pem' : '';
        return _reply(
          'exec=/usr/local/bin/mintyx -data /var/lib/mintyx '
          '-listen 127.0.0.1:8088$tlsPart\n',
        );
      case 'host-public-keys':
        return _reply('${hostKey.canonical} root@vps\n');
      case 'token-create':
        if (!hasDatabase || needsSetup) {
          return _reply('problem=not-deployed\n');
        }
        if (panelTooOld) {
          return _reply('problem=too-old\n');
        }
        if (tooManyTokens) {
          return _reply('problem=too-many-tokens\n');
        }
        final id = _nextTokenId++;
        final secret = 'mtx_FreshPairedTokenSecret_${id}_abcdef';
        final digest = sha256.convert(utf8.encode(secret)).toString();
        final name = vars['NAME'] ?? 'Myntra';
        activeTokensById[id] = (name: name, token: secret, sha256: digest);
        final tokenJson = json.encode({
          'id': id,
          'name': name,
          'scope': vars['SCOPE'] ?? 'write',
          'token': secret,
        });
        return _reply('token_json=$tokenJson\n');
      case 'token-revoke':
        final id = int.parse(vars['ID']!);
        activeTokensById.remove(id);
        revokedTokenIds.add(id);
        return _reply('revoked=yes\n');
      case 'token-revoke-hash':
        final targetSha = vars['SHA256']!;
        revokedTokenSha256s.add(targetSha);
        int? matchId;
        for (final MapEntry(:key, :value) in activeTokensById.entries) {
          if (value.sha256 == targetSha) {
            matchId = key;
            break;
          }
        }
        if (matchId == null) {
          return _reply('revoked=gone\n');
        }
        activeTokensById.remove(matchId);
        return _reply('revoked=yes\n');
      case 'myntra-link-user':
        final line = vars['KEY']!;
        if (!linkAuthorizedLines.contains(line)) {
          linkAuthorizedLines.add(line);
        }
        return _reply('home=/var/lib/mintyx-link\nkey=added\n');
      case 'myntra-link-remove-key':
        final pubKey = vars['PUBKEY']!;
        final before = linkAuthorizedLines.length;
        linkAuthorizedLines.removeWhere((line) => line.contains(pubKey));
        return _reply(
          'key=${linkAuthorizedLines.length < before ? 'removed' : 'absent'}\n',
        );
      case 'myntra-link-sshd':
        return _reply(
          'result=$sshdForwardResult\n',
          stderr: 'sshd config check detail\n',
        );
      case 'upgrade-check':
        return _reply('deployed=${hasDatabase ? '1' : '0'}\n');
      case 'upgrade-restart':
        final restarted = vars['RESTART'] == '1';
        return _reply('service=${restarted ? 'restarted' : 'started'}\n');
      case 'reset-password':
        if (!hasDatabase) {
          return _reply('problem=not-installed\n');
        }
        if (vars['DISABLE_TOTP'] == '1' && panelTooOld) {
          return _reply('problem=too-old\n');
        }
        adminUser ??= 'admin';
        adminPassword = 'reset_pw_${_nextTokenId++}';
        return _reply(
          'user=$adminUser\n'
          'password=$adminPassword\n'
          'totp_disabled=${vars['DISABLE_TOTP'] ?? '0'}\n',
        );
      default:
        return _reply('', exitCode: 1, stderr: 'Unhandled script $scriptName');
    }
  }

  Future<SSHSocket> handleForwardLocal(
    String loginUser,
    String remoteHost,
    int remotePort,
  ) async {
    if (!panelAnswering || remoteHost != '127.0.0.1' || remotePort != 8088) {
      return Future<SSHSocket>.error(
        SSHChannelOpenError(2, 'Connection refused'),
      );
    }
    return _LoopbackSshChannel((requestBytes, out) async {
      final raw = utf8.decode(requestBytes);
      final headerEnd = raw.indexOf('\r\n\r\n');
      final headerLines = raw.substring(0, headerEnd).split('\r\n');
      final requestLine = headerLines.first.split(' ');
      final method = requestLine[0];
      final target = requestLine[1];
      final headers = <String, String>{};
      for (final line in headerLines.skip(1)) {
        final colon = line.indexOf(':');
        if (colon > 0) {
          headers[line.substring(0, colon).trim().toLowerCase()] = line
              .substring(colon + 1)
              .trim();
        }
      }
      final bodyStr = raw.substring(headerEnd + 4);
      final bodyJson = bodyStr.trim().isEmpty
          ? null
          : json.decode(bodyStr) as Map<String, Object?>;

      void respond(
        int status,
        Object? payload, {
        Map<String, String> extraHeaders = const {},
      }) {
        final encodedBody = payload == null ? '' : json.encode(payload);
        final bodyBytes = utf8.encode(encodedBody);
        final buf = StringBuffer('HTTP/1.1 $status OK\r\n');
        if (payload != null) {
          buf.write('Content-Type: application/json\r\n');
        }
        buf.write('Content-Length: ${bodyBytes.length}\r\n');
        extraHeaders.forEach((k, v) => buf.write('$k: $v\r\n'));
        buf.write('\r\n');
        out.add(
          Uint8List.fromList([...utf8.encode(buf.toString()), ...bodyBytes]),
        );
        unawaited(out.close());
      }

      bool isAuthenticated() {
        final auth = headers['authorization'] ?? '';
        if (auth.startsWith('Bearer ')) {
          final tok = auth.substring('Bearer '.length).trim();
          return activeTokensById.values.any((entry) => entry.token == tok);
        }
        final cookie = headers['cookie'] ?? '';
        if (!cookie.contains('mintyx_session=valid_cookie')) {
          return false;
        }
        if (method != 'GET' && headers['x-mintyx'] != '1') {
          return false;
        }
        return true;
      }

      if (method == 'GET' && target == '/api/session') {
        respond(200, {'needsSetup': needsSetup});
        return;
      }
      if (method == 'POST' && target == '/api/setup') {
        if (headers['x-mintyx'] != '1' ||
            bodyJson?['setupKey'] != setupKey ||
            !needsSetup) {
          respond(403, {
            'error': {'code': 'forbidden', 'message': 'invalid setup key'},
          });
          return;
        }
        needsSetup = false;
        adminUser = bodyJson!['username']! as String;
        adminPassword = bodyJson['password']! as String;
        respond(
          200,
          {'username': adminUser},
          extraHeaders: {'Set-Cookie': 'mintyx_session=valid_cookie; Path=/'},
        );
        return;
      }
      if (method == 'POST' && target == '/api/login') {
        if (bodyJson?['username'] == adminUser &&
            bodyJson?['password'] == adminPassword) {
          respond(
            200,
            {'username': adminUser},
            extraHeaders: {'Set-Cookie': 'mintyx_session=valid_cookie; Path=/'},
          );
        } else {
          respond(401, {
            'error': {'code': 'unauthorized', 'message': 'wrong password'},
          });
        }
        return;
      }

      if (!isAuthenticated()) {
        respond(401, {
          'error': {'code': 'unauthorized', 'message': 'not signed in'},
        });
        return;
      }

      if (method == 'GET' && target == '/api/status') {
        if (loginUser == 'mintyx-link' && failLinkStatus) {
          respond(500, {
            'error': {'code': 'internal', 'message': 'status broken'},
          });
          return;
        }
        respond(200, {
          'lineCount': lines.length,
          'clientCount': visitors.length,
          'activeClientCount': 0,
          'totalUp': 0,
          'totalDown': 0,
        });
        return;
      }
      if (method == 'GET' && target == '/api/settings') {
        respond(200, {'publicHost': publicHost, 'subscriptionBaseUrl': ''});
        return;
      }
      if (method == 'PUT' && target == '/api/settings') {
        publicHost = '${bodyJson?['publicHost'] ?? ''}';
        respond(200, {'publicHost': publicHost, 'subscriptionBaseUrl': ''});
        return;
      }
      if (method == 'GET' && target == '/api/lines') {
        respond(200, {'lines': lines, 'firewall': firewallBackend});
        return;
      }
      if (method == 'POST' && target == '/api/lines/draft') {
        final protocol = '${bodyJson?['protocol'] ?? ''}';
        if (protocol == 'vless-reality') {
          respond(200, {
            'name': 'REALITY 443',
            'protocol': 'vless-reality',
            'port': 443,
            'enabled': true,
            'reality': {
              'serverName': realityCoverSite,
              'target': '$realityCoverSite:443',
              'shortId': 'a1b2',
            },
          });
          return;
        }
        if (protocol == 'naive') {
          respond(200, {
            'name': 'Naive 8443',
            'protocol': 'naive',
            'port': 8443,
            'enabled': true,
            'naive': {'domain': '', 'cover': 'https://example.org'},
          });
          return;
        }
        if (protocol == 'hysteria2') {
          respond(200, {
            'name': 'Hysteria2 8443',
            'protocol': 'hysteria2',
            'port': 8443,
            'enabled': true,
            'hysteria2': {'domain': ''},
          });
          return;
        }
      }
      if (method == 'POST' && target == '/api/lines') {
        final protocol = '${bodyJson?['protocol'] ?? ''}';
        if ((protocol == 'naive' || protocol == 'hysteria2') &&
            failDomainCert) {
          respond(400, {
            'error': {
              'code': 'certificate',
              'message': 'domain does not resolve to this server',
            },
          });
          return;
        }
        final created = <String, Object?>{...?bodyJson, 'id': _nextLineId++};
        lines.add(created);
        respond(201, created);
        return;
      }
      if (method == 'GET' && target == '/api/clients') {
        respond(200, {'clients': visitors});
        return;
      }
      if (method == 'POST' && target == '/api/clients') {
        final visitor = <String, Object?>{
          'id': _nextVisitorId++,
          'name': bodyJson?['name'] ?? 'Device 1',
        };
        visitors.add(visitor);
        respond(201, visitor);
        return;
      }
      final shareMatch = RegExp(
        r'^/api/clients/(\d+)/share$',
      ).firstMatch(target);
      if (method == 'GET' && shareMatch != null) {
        final hostHeader = (headers['host'] ?? '127.0.0.1:8088')
            .split(':')
            .first;
        final shareHost = publicHost.isNotEmpty ? publicHost : hostHeader;
        final shareLinks = <Map<String, Object?>>[];
        for (final line in lines) {
          final lineId = line['id']! as int;
          final proto = line['protocol']! as String;
          final linePort = line['port']! as int;
          final uri = switch (proto) {
            'vless-reality' => 'vless://uuid@$shareHost:$linePort#Reality',
            'naive' =>
              'naive+https://user:pw@${(line['naive']! as Map)['domain']}:$linePort#Naive',
            'hysteria2' => 'hysteria2://pw@${line['host']}:$linePort#Hy2',
            _ => '',
          };
          if (uri.isNotEmpty) {
            shareLinks.add({'lineId': lineId, 'uri': uri});
          }
        }
        respond(200, {'links': shareLinks});
        return;
      }
      respond(404, {
        'error': {'code': 'not_found', 'message': 'no such endpoint'},
      });
    });
  }
}

class _MockSshHandle implements MintyxSshSessionHandle {
  _MockSshHandle(this._vps, {required this.user, required this.wireHostKey});

  final _MockMintyxVps _vps;
  final String user;
  final PinnedHostKey? wireHostKey;
  var closed = false;

  @override
  PinnedHostKey? get verifiedHostKey => wireHostKey;

  @override
  String get hostKeyType => _vps.hostKey.allowedNegotiatedTypes.first;

  @override
  String get hostKeyFingerprint =>
      utf8.decode(_vps.hostKey.sha256FingerprintBytes);

  @override
  Future<MintyxExecOutcome> execute(
    String command, {
    Stream<List<int>>? stdin,
  }) async {
    final builder = BytesBuilder(copy: false);
    if (stdin != null) {
      await for (final chunk in stdin) {
        builder.add(chunk);
      }
    }
    return _vps.handleExec(user, command, builder.takeBytes());
  }

  @override
  Future<SSHSocket> forwardLocal(String remoteHost, int remotePort) =>
      _vps.handleForwardLocal(user, remoteHost, remotePort);

  @override
  Future<void> close() async {
    closed = true;
  }
}

void main() {
  group('previousPairingCredentialsOf', () {
    test('derives token SHA-256 hex and ssh-ed25519 public key in memory', () {
      expect(previousPairingCredentialsOf(null), (
        tokenSha256: null,
        publicKey: null,
      ));

      final key = fakeEd25519Key();
      final secrets = PanelSecrets(
        token: fakePanelToken,
        privateKey: key.privateKeyPem,
      );
      final derived = previousPairingCredentialsOf(secrets);
      expect(
        derived.tokenSha256,
        sha256.convert(utf8.encode(fakePanelToken)).toString(),
      );
      expect(derived.publicKey, key.publicKeyAuthorized);

      final keyOnly = PanelSecrets(token: '', privateKey: key.privateKeyPem);
      expect(previousPairingCredentialsOf(keyOnly), (
        tokenSha256: null,
        publicKey: key.publicKeyAuthorized,
      ));

      const corruptedKey = PanelSecrets(
        token: fakePanelToken,
        privateKey: 'not-a-valid-pem',
      );
      expect(previousPairingCredentialsOf(corruptedKey).publicKey, isNull);
    });
  });

  group('SSH key parsing and wire KEX host-key extraction', () {
    test(
      'classifies unencrypted, encrypted, wrong-passphrase, and bad keys',
      () {
        final key = fakeEd25519Key();
        expect(
          parseMintyxSshKeyAuth(
            MintyxKeyAuth(
              privateKeyPem: key.privateKeyPem,
              passphrase: 'unused-on-unencrypted',
            ),
          ),
          hasLength(1),
        );

        final encryptedPem = key.pair.toPem(passphrase: 'correct-horse');
        expect(
          () =>
              parseMintyxSshKeyAuth(MintyxKeyAuth(privateKeyPem: encryptedPem)),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.passphraseRequired,
            ),
          ),
        );
        expect(
          () => parseMintyxSshKeyAuth(
            MintyxKeyAuth(
              privateKeyPem: encryptedPem,
              passphrase: 'wrong-passphrase',
            ),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.passphraseWrong,
            ),
          ),
        );
        expect(
          parseMintyxSshKeyAuth(
            MintyxKeyAuth(
              privateKeyPem: encryptedPem,
              passphrase: 'correct-horse',
            ),
          ),
          hasLength(1),
        );
        expect(
          () => parseMintyxSshKeyAuth(
            const MintyxKeyAuth(privateKeyPem: 'garbage'),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.badKey,
            ),
          ),
        );
      },
    );

    test('extracts PinnedHostKey from RFC 4253 pre-NEWKEYS KEX packets', () {
      final expected = PinnedHostKey.tryParse(fakeSshHostKey)!;
      final ksLen = ByteData(4)..setUint32(0, expected.blob.length);
      final kexReplyBody = <int>[
        ...ksLen.buffer.asUint8List(),
        ...expected.blob,
        0,
        0,
        0,
        4,
        1,
        2,
        3,
        4,
      ];
      final second = PinnedHostKey.tryParse(
        fakeEd25519Key().publicKeyAuthorized,
      )!;
      final secondLen = ByteData(4)..setUint32(0, second.blob.length);
      final postNewKeysPacket = _sshBinaryPacket(31, [
        ...secondLen.buffer.asUint8List(),
        ...second.blob,
      ]);

      final streamBytes = Uint8List.fromList([
        ...ascii.encode('Welcome before banner\r\nSSH-2.0-OpenSSH_9.6\r\n'),
        ..._sshBinaryPacket(20, List<int>.filled(24, 0)),
        ..._sshBinaryPacket(31, kexReplyBody),
        ..._sshBinaryPacket(21, const []),
        ...postNewKeysPacket,
      ]);

      final extracted = extractPreNewKeysHostKeys(streamBytes);
      expect(extracted, hasLength(1));
      expect(extracted.single.canonical, expected.canonical);
    });
  });

  group('MintyxKnownHosts TOFU and host-key rotation', () {
    test(
      'persists known hosts in app support dir and prompts on mismatch',
      () async {
        final tempDir = await Directory.systemTemp.createTemp(
          'mintyx_kh_test_',
        );
        addTearDown(() => tempDir.delete(recursive: true));
        await useAppPaths(tempDir);

        final hostKeyA = PinnedHostKey.tryParse(fakeSshHostKey)!;
        final hostKeyB = PinnedHostKey.tryParse(
          fakeEd25519Key().publicKeyAuthorized,
        )!;
        final vps = _MockMintyxVps(hostKey: hostKeyA)..hasDatabase = true;
        final store = MintyxKnownHosts.appSupport();

        final deployer = MintyxDeployer(
          knownHosts: store,
          sshConnector: vps.connector,
          findProxy: (_) => 'DIRECT',
        );

        final firstReset = await deployer.resetPassword(
          host: '203.0.113.10',
          auth: MintyxPasswordAuth(vps.rootPassword),
        );
        expect(firstReset.adminUser, 'admin');

        final savedEntry = await store.lookup('203.0.113.10:22');
        expect(savedEntry, isNotNull);
        expect(
          savedEntry!.fingerprint,
          utf8.decode(hostKeyA.sha256FingerprintBytes),
        );
        expect(
          await File(p.join(tempDir.path, 'mintyx_known_hosts.json')).exists(),
          isTrue,
        );

        vps.hostKey = hostKeyB;

        await expectLater(
          deployer.resetPassword(
            host: '203.0.113.10',
            auth: MintyxPasswordAuth(vps.rootPassword),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.hostKeyChanged,
            ),
          ),
        );

        String? seenOldFp;
        String? seenNewFp;
        final afterAccept = await deployer.resetPassword(
          host: '203.0.113.10',
          auth: MintyxPasswordAuth(vps.rootPassword),
          onHostKeyChanged:
              ({
                required host,
                required port,
                required keyType,
                required fingerprint,
                previousFingerprint,
              }) async {
                seenOldFp = previousFingerprint;
                seenNewFp = fingerprint;
                return true;
              },
        );
        expect(afterAccept.adminPassword, isNotEmpty);
        expect(seenOldFp, utf8.decode(hostKeyA.sha256FingerprintBytes));
        expect(seenNewFp, utf8.decode(hostKeyB.sha256FingerprintBytes));
        expect(
          (await store.lookup('203.0.113.10:22'))!.fingerprint,
          utf8.decode(hostKeyB.sha256FingerprintBytes),
        );
      },
    );

    test('handles host key algorithm change after VPS reinstall', () async {
      final rsaBlob = BytesBuilder()
        ..add(const [0, 0, 0, 7])
        ..add(ascii.encode('ssh-rsa'))
        ..add(const [0, 0, 0, 3, 1, 0, 1])
        ..add(const [0, 0, 0, 65, 0])
        ..add(List<int>.filled(64, 0xab));
      final rsaHostKey = PinnedHostKey.tryParse(
        'ssh-rsa ${base64.encode(rsaBlob.toBytes())}',
      )!;
      final edHostKey = PinnedHostKey.tryParse(fakeSshHostKey)!;

      final store = MintyxKnownHosts.inMemory({
        '203.0.113.11:22': MintyxKnownHostEntry(
          keyType: 'ssh-rsa',
          fingerprint: utf8.decode(rsaHostKey.sha256FingerprintBytes),
          addedAt: DateTime.utc(2026, 1, 1),
        ),
      });
      final vps = _MockMintyxVps(hostKey: edHostKey)..hasDatabase = true;
      final deployer = MintyxDeployer(
        knownHosts: store,
        sshConnector: vps.connector,
        findProxy: (_) => 'DIRECT',
      );

      var promptCalls = 0;
      await deployer.resetPassword(
        host: '203.0.113.11',
        auth: MintyxPasswordAuth(vps.rootPassword),
        onHostKeyChanged:
            ({
              required host,
              required port,
              required keyType,
              required fingerprint,
              previousFingerprint,
            }) async {
              promptCalls++;
              expect(keyType, 'ssh-ed25519');
              expect(
                previousFingerprint,
                utf8.decode(rsaHostKey.sha256FingerprintBytes),
              );
              return true;
            },
      );
      expect(promptCalls, 1);
      expect((await store.lookup('203.0.113.11:22'))!.keyType, 'ssh-ed25519');
    });
  });

  group('MintyxDeployer.deploy', () {
    test(
      'deploys fresh server via sudo, creates REALITY + auto-cert domain lines, '
      'verifies mintyx-link, pairs in memory, and rotates old credentials',
      () async {
        final oldKey = fakeEd25519Key();
        const oldToken = 'mtx_OldPairedTokenToBeRevoked_123456';
        final oldCreds = previousPairingCredentialsOf(
          PanelSecrets(token: oldToken, privateKey: oldKey.privateKeyPem),
        );

        final vps = _MockMintyxVps()
          ..supplyWireHostKey = false
          ..failFirstLinkDialAfterReload = true
          ..seedExistingPairedToken(oldToken, oldKey.publicKeyAuthorized);

        final stepLog = <(MintyxDeployStep, MintyxStepStatus)>[];
        PairingRequest? capturedPairing;

        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: vps.connector,
          findProxy: (_) => 'DIRECT',
          now: () => DateTime.utc(2026, 12, 18, 12),
        );

        final result = await deployer.deploy(
          MintyxDeployRequest(
            host: '203.0.113.20',
            user: vps.sudoUser,
            auth: MintyxPasswordAuth(vps.sudoPassword),
            serverName: 'Tokyo Edge',
            region: 'jp',
            domain: 'Edge.Example.com.',
            previousTokenSha256: oldCreds.tokenSha256,
            previousPublicKey: oldCreds.publicKey,
          ),
          onStep: (step, status, _) => stepLog.add((step, status)),
          onPair: (req) async {
            capturedPairing = req;
            return (serverId: 'srv-tokyo-1', importedLinks: req.links.length);
          },
        );

        expect(result.arch, 'amd64');
        expect(result.alreadyDeployed, isFalse);
        expect(result.adminUser, 'admin');
        expect(result.adminPassword, hasLength(24));
        expect(result.adminPassword, vps.adminPassword);
        expect(result.port, 443);
        expect(result.shareLink, 'vless://uuid@203.0.113.20:443#Reality');
        expect(result.domainLines, 'edge.example.com');
        expect(result.naivePort, 8443);
        expect(result.hysteria2Port, 8443);
        expect(result.domainError, isNull);
        expect(result.firewall, 'ufw');
        expect(result.lineSkipped, isFalse);
        expect(result.pairedServerId, 'srv-tokyo-1');
        expect(result.importedLinks, 3);
        expect(result.previousTokenRevoked, isTrue);
        expect(result.previousKeyRemoved, isTrue);

        expect(capturedPairing, isNotNull);
        expect(capturedPairing!.name, 'Tokyo Edge');
        expect(capturedPairing!.sshUser, 'mintyx-link');
        expect(capturedPairing!.sshHostKey, vps.hostKey.canonical);
        expect(capturedPairing!.panelAddress, '127.0.0.1:8088');
        expect(capturedPairing!.links, hasLength(3));
        expect(
          parsePanelSshPrivateKey(capturedPairing!.sshPrivateKey).name,
          'ssh-ed25519',
        );
        expect(vps.revokedTokenSha256s, [oldCreds.tokenSha256]);
        expect(
          vps.linkAuthorizedLines.any(
            (line) => line.contains(oldKey.publicKeyAuthorized),
          ),
          isFalse,
        );
        expect(vps.visitors, hasLength(1));
        expect(vps.visitors.single['name'], 'Myntra');

        for (final step in MintyxDeployStep.values) {
          expect(stepLog, contains((step, MintyxStepStatus.running)));
          expect(stepLog, contains((step, MintyxStepStatus.done)));
        }
      },
    );

    test(
      'falls back to client Dio download + SSH streaming upload when VPS cannot reach GitHub',
      () async {
        final binaryBytes = _buildElfBinary(62, 'mintyx-release-payload');
        final binarySha = sha256.convert(binaryBytes).toString();
        final sumsBody = '$binarySha  mintyx-linux-amd64\n';

        final requestedUrls = <String>[];
        final fakeDio = Dio()
          ..httpClientAdapter = _FakeDioAdapter((options) {
            final url = options.uri.toString();
            requestedUrls.add(url);
            if (url.endsWith('/SHA256SUMS.txt')) {
              return ResponseBody.fromString(sumsBody, 200);
            }
            if (url.endsWith('/mintyx-linux-amd64')) {
              return ResponseBody.fromBytes(binaryBytes, 200);
            }
            return ResponseBody.fromString('not found', 404);
          });

        final vps = _MockMintyxVps()..remotePanelDownloadProblem = 'download';
        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: vps.connector,
          downloadDio: fakeDio,
          releaseTag: 'v2.1.2',
          findProxy: (_) => 'DIRECT',
        );

        final res = await deployer.deploy(
          MintyxDeployRequest(
            host: '203.0.113.21',
            auth: MintyxPasswordAuth(vps.rootPassword),
            pairWithMyntra: false,
          ),
        );

        expect(res.arch, 'amd64');
        expect(vps.installedFiles['/usr/local/bin/mintyx'], binaryBytes);
        expect(requestedUrls, [
          'https://github.com/Link2theWorld/mintyx/releases/download/v2.1.2/SHA256SUMS.txt',
          'https://github.com/Link2theWorld/mintyx/releases/download/v2.1.2/mintyx-linux-amd64',
        ]);
      },
    );

    test(
      'uploads local ELF panel binary and rejects architecture mismatch or corrupt upload',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('mintyx_elf_');
        addTearDown(() => tempDir.delete(recursive: true));

        final arm64File = File(p.join(tempDir.path, 'mintyx-linux-arm64'));
        final arm64Bytes = _buildElfBinary(183, 'arm64-local-build');
        await arm64File.writeAsBytes(arm64Bytes);

        final amd64Vps = _MockMintyxVps(unameArch: 'x86_64');
        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: amd64Vps.connector,
          findProxy: (_) => 'DIRECT',
        );

        await expectLater(
          deployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.22',
              auth: MintyxPasswordAuth(amd64Vps.rootPassword),
              localPanelBinaryPath: arm64File.path,
              pairWithMyntra: false,
            ),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.noPayload,
            ),
          ),
        );

        final arm64Vps = _MockMintyxVps(unameArch: 'aarch64')
          ..corruptNextUpload = true;
        final armDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: arm64Vps.connector,
          findProxy: (_) => 'DIRECT',
        );

        await expectLater(
          armDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.23',
              auth: MintyxPasswordAuth(arm64Vps.rootPassword),
              localPanelBinaryPath: arm64File.path,
              pairWithMyntra: false,
            ),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.uploadCorrupt,
            ),
          ),
        );
        expect(arm64Vps.tempUploads, isEmpty);

        final okRes = await armDeployer.deploy(
          MintyxDeployRequest(
            host: '203.0.113.23',
            auth: MintyxPasswordAuth(arm64Vps.rootPassword),
            localPanelBinaryPath: arm64File.path,
            pairWithMyntra: false,
          ),
        );
        expect(okRes.arch, 'arm64');
        expect(arm64Vps.installedFiles['/usr/local/bin/mintyx'], arm64Bytes);
      },
    );

    test(
      'NEVER loses adminPassword on partial deploy failures after setup',
      () async {
        final coverFailVps = _MockMintyxVps()..realityCoverSite = '';
        final coverDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: coverFailVps.connector,
          findProxy: (_) => 'DIRECT',
        );

        late MintyxDeployException coverErr;
        try {
          await coverDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.30',
              auth: MintyxPasswordAuth(coverFailVps.rootPassword),
              pairWithMyntra: false,
            ),
          );
          fail('Expected noCoverSite failure');
        } on MintyxDeployException catch (error) {
          coverErr = error;
        }
        expect(coverErr.code, MintyxDeployErrorCode.noCoverSite);
        expect(coverErr.partialResult, isNotNull);
        expect(coverErr.partialResult!.adminUser, 'admin');
        expect(coverErr.partialResult!.adminPassword, isNotEmpty);
        expect(
          coverErr.partialResult!.adminPassword,
          coverFailVps.adminPassword,
        );

        final fwFailVps = _MockMintyxVps()..failFirewall = true;
        final fwDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: fwFailVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        late MintyxDeployException fwErr;
        try {
          await fwDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.31',
              auth: MintyxPasswordAuth(fwFailVps.rootPassword),
              pairWithMyntra: false,
            ),
          );
          fail('Expected firewall failure');
        } on MintyxDeployException catch (error) {
          fwErr = error;
        }
        expect(fwErr.partialResult, isNotNull);
        expect(fwErr.partialResult!.adminPassword, fwFailVps.adminPassword);
        expect(fwErr.partialResult!.shareLink, startsWith('vless://'));

        final pairFailVps = _MockMintyxVps();
        final pairDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: pairFailVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        late MintyxDeployException pairErr;
        try {
          await pairDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.32',
              auth: MintyxPasswordAuth(pairFailVps.rootPassword),
              pairWithMyntra: true,
            ),
            onPair: (_) async => throw const PairingInboxException(
              PairingErrorCode.store,
              'Keychain locked',
            ),
          );
          fail('Expected pairing failure');
        } on MintyxDeployException catch (error) {
          pairErr = error;
        }
        expect(pairErr.code, MintyxDeployErrorCode.pairingFailed);
        expect(pairErr.partialResult, isNotNull);
        expect(pairErr.partialResult!.adminPassword, pairFailVps.adminPassword);
        expect(pairFailVps.activeTokensById, isEmpty);
        expect(pairFailVps.linkAuthorizedLines, isEmpty);
      },
    );

    test(
      'detects panelTaken, alreadyDeployed, skipFirstLine, and rolls back when mintyx-link executes commands',
      () async {
        final takenVps = _MockMintyxVps()
          ..hasDatabase = false
          ..needsSetup = false;
        final takenDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: takenVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectLater(
          takenDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.40',
              auth: MintyxPasswordAuth(takenVps.rootPassword),
              pairWithMyntra: false,
            ),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.panelTaken,
            ),
          ),
        );

        final existingVps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false;
        final existingDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: existingVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        final skippedSteps = <MintyxDeployStep>[];
        final alreadyRes = await existingDeployer.deploy(
          MintyxDeployRequest(
            host: '203.0.113.41',
            auth: MintyxPasswordAuth(existingVps.rootPassword),
            pairWithMyntra: true,
          ),
          onStep: (step, status, _) {
            if (status == MintyxStepStatus.skipped) {
              skippedSteps.add(step);
            }
          },
          onPair: (req) async => (serverId: 'srv-existing', importedLinks: 0),
        );
        expect(alreadyRes.alreadyDeployed, isTrue);
        expect(alreadyRes.pairedServerId, 'srv-existing');
        expect(skippedSteps, [
          MintyxDeployStep.setup,
          MintyxDeployStep.line,
          MintyxDeployStep.firewall,
        ]);

        final migrationVps = _MockMintyxVps();
        final migrationDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: migrationVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        PairingRequest? migrationPairReq;
        final migrationRes = await migrationDeployer.deploy(
          MintyxDeployRequest(
            host: '203.0.113.42',
            auth: MintyxPasswordAuth(migrationVps.rootPassword),
            skipFirstLine: true,
            pairWithMyntra: true,
          ),
          onPair: (req) async {
            migrationPairReq = req;
            return (serverId: 'srv-3xui', importedLinks: 0);
          },
        );
        expect(migrationRes.lineSkipped, isTrue);
        expect(migrationRes.adminPassword, isNotEmpty);
        expect(migrationVps.lines, isEmpty);
        expect(migrationVps.visitors, isEmpty);
        expect(migrationPairReq!.links, isEmpty);

        final unsafeLinkVps = _MockMintyxVps()..allowLinkShellExecution = true;
        final unsafeDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: unsafeLinkVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectLater(
          unsafeDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.43',
              auth: MintyxPasswordAuth(unsafeLinkVps.rootPassword),
              pairWithMyntra: true,
            ),
            onPair: (_) async => (serverId: 'never', importedLinks: 0),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.linkVerifyFailed,
            ),
          ),
        );
        expect(unsafeLinkVps.activeTokensById, isEmpty);
        expect(unsafeLinkVps.linkAuthorizedLines, isEmpty);
      },
    );
  });

  group('repairPairing, upgradeServer, and resetPassword', () {
    test(
      'repairPairing rotates credentials without creating a visitor when noClient is true',
      () async {
        final oldKey = fakeEd25519Key();
        const oldToken = 'mtx_PreviousRepairToken_abcdef012345';
        final oldCreds = previousPairingCredentialsOf(
          PanelSecrets(token: oldToken, privateKey: oldKey.privateKeyPem),
        );

        final vps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false
          ..seedExistingPairedToken(oldToken, oldKey.publicKeyAuthorized);

        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: vps.connector,
          findProxy: (_) => 'DIRECT',
        );

        PairingRequest? seenReq;
        final repaired = await deployer.repairPairing(
          MintyxRepairRequest(
            host: '203.0.113.50',
            auth: MintyxPasswordAuth(vps.rootPassword),
            serverName: 'Osaka',
            noClient: true,
            previousTokenSha256: oldCreds.tokenSha256,
            previousPublicKey: oldCreds.publicKey,
          ),
          onPair: (req) async {
            seenReq = req;
            return (serverId: 'srv-osaka', importedLinks: 0);
          },
        );

        expect(repaired.serverId, 'srv-osaka');
        expect(repaired.importedLinks, 0);
        expect(repaired.panelAddress, '127.0.0.1:8088');
        expect(repaired.previousTokenRevoked, isTrue);
        expect(repaired.previousKeyRemoved, isTrue);
        expect(seenReq!.links, isEmpty);
        expect(vps.visitors, isEmpty);
        expect(vps.activeTokensById, hasLength(1));
        expect(vps.linkAuthorizedLines, hasLength(1));
      },
    );

    test(
      'upgradeServer updates components and refuses undeployed hosts',
      () async {
        final undeployedVps = _MockMintyxVps()..hasDatabase = false;
        final undeployedDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: undeployedVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectLater(
          undeployedDeployer.upgradeServer(
            MintyxUpgradeRequest(
              host: '203.0.113.60',
              auth: MintyxPasswordAuth(undeployedVps.rootPassword),
            ),
          ),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              MintyxDeployErrorCode.notDeployed,
            ),
          ),
        );

        final vps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false;
        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: vps.connector,
          findProxy: (_) => 'DIRECT',
        );
        final upgraded = await deployer.upgradeServer(
          MintyxUpgradeRequest(
            host: '203.0.113.61',
            auth: MintyxPasswordAuth(vps.rootPassword),
            updateGeo: true,
          ),
        );
        expect(upgraded.arch, 'amd64');
        expect(upgraded.panelDetail, 'downloaded');
        expect(upgraded.xrayDetail, contains('geo files updated'));
        expect(upgraded.caddyDetail, contains('Caddy'));
      },
    );

    test(
      'resetPassword resets admin password and optionally disables TOTP',
      () async {
        final vps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false;
        final deployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: vps.connector,
          findProxy: (_) => 'DIRECT',
        );

        final res1 = await deployer.resetPassword(
          host: '203.0.113.70',
          auth: MintyxPasswordAuth(vps.rootPassword),
        );
        expect(res1.adminUser, 'admin');
        expect(res1.adminPassword, isNotEmpty);
        expect(res1.totpDisabled, isFalse);

        final res2 = await deployer.resetPassword(
          host: '203.0.113.70',
          auth: MintyxPasswordAuth(vps.rootPassword),
          disableTotp: true,
        );
        expect(res2.totpDisabled, isTrue);
        expect(res2.adminPassword, isNot(res1.adminPassword));
      },
    );

    test(
      'classifies authFailed, needsRoot, unsupportedServer, panelNotAnswering, '
      'panelServesTls, tooManyTokens, and sshdForwardingDisabled',
      () async {
        Future<void> expectCode(
          Future<Object?> Function() run,
          MintyxDeployErrorCode expected,
        ) => expectLater(
          run(),
          throwsA(
            isA<MintyxDeployException>().having(
              (e) => e.code,
              'code',
              expected,
            ),
          ),
        );

        final authVps = _MockMintyxVps();
        final authDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: authVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => authDeployer.resetPassword(
            host: '203.0.113.80',
            auth: const MintyxPasswordAuth('wrong'),
          ),
          MintyxDeployErrorCode.authFailed,
        );

        final noSudoVps = _MockMintyxVps()..sudoBehavior = _SudoBehavior.denied;
        final noSudoDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: noSudoVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => noSudoDeployer.resetPassword(
            host: '203.0.113.81',
            user: noSudoVps.sudoUser,
            auth: MintyxPasswordAuth(noSudoVps.sudoPassword),
          ),
          MintyxDeployErrorCode.needsRoot,
        );

        for (final badVps in [
          _MockMintyxVps(os: 'FreeBSD'),
          _MockMintyxVps(systemd: false),
        ]) {
          final d = MintyxDeployer(
            knownHosts: MintyxKnownHosts.inMemory(),
            sshConnector: badVps.connector,
            findProxy: (_) => 'DIRECT',
          );
          await expectCode(
            () => d.deploy(
              MintyxDeployRequest(
                host: '203.0.113.82',
                auth: MintyxPasswordAuth(badVps.rootPassword),
                pairWithMyntra: false,
              ),
            ),
            MintyxDeployErrorCode.unsupportedServer,
          );
        }

        final silentPanelVps = _MockMintyxVps()..panelAnswering = false;
        final silentDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: silentPanelVps.connector,
          panelWaitTimeout: const Duration(milliseconds: 30),
          panelPollInterval: const Duration(milliseconds: 10),
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => silentDeployer.deploy(
            MintyxDeployRequest(
              host: '203.0.113.83',
              auth: MintyxPasswordAuth(silentPanelVps.rootPassword),
              pairWithMyntra: false,
            ),
          ),
          MintyxDeployErrorCode.panelNotAnswering,
        );

        final tlsVps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false
          ..panelHasTls = true;
        final tlsDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: tlsVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => tlsDeployer.repairPairing(
            MintyxRepairRequest(
              host: '203.0.113.84',
              auth: MintyxPasswordAuth(tlsVps.rootPassword),
              serverName: 'TLS Panel',
            ),
            onPair: (_) async => (serverId: 'x', importedLinks: 0),
          ),
          MintyxDeployErrorCode.panelServesTls,
        );

        final tokensVps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false
          ..tooManyTokens = true;
        final tokensDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: tokensVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => tokensDeployer.repairPairing(
            MintyxRepairRequest(
              host: '203.0.113.85',
              auth: MintyxPasswordAuth(tokensVps.rootPassword),
              serverName: 'Full Tokens',
            ),
            onPair: (_) async => (serverId: 'x', importedLinks: 0),
          ),
          MintyxDeployErrorCode.tooManyTokens,
        );

        final fwdOffVps = _MockMintyxVps()
          ..hasDatabase = true
          ..needsSetup = false
          ..sshdForwardResult = 'no-include';
        final fwdOffDeployer = MintyxDeployer(
          knownHosts: MintyxKnownHosts.inMemory(),
          sshConnector: fwdOffVps.connector,
          findProxy: (_) => 'DIRECT',
        );
        await expectCode(
          () => fwdOffDeployer.repairPairing(
            MintyxRepairRequest(
              host: '203.0.113.86',
              auth: MintyxPasswordAuth(fwdOffVps.rootPassword),
              serverName: 'No Fwd',
            ),
            onPair: (_) async => (serverId: 'x', importedLinks: 0),
          ),
          MintyxDeployErrorCode.sshdForwardingDisabled,
        );
        expect(fwdOffVps.activeTokensById, isEmpty);
        expect(fwdOffVps.linkAuthorizedLines, isEmpty);
      },
    );
  });
}
