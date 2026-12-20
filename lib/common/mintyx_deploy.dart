import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart' show Ed25519;
import 'package:dartssh2/dartssh2.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/mintyx_deploy_scripts.dart';
import 'package:fl_clash/common/pairing_inbox.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_ssh.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/request.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

const mintyxDefaultReleaseTag = String.fromEnvironment('MINTYX_RELEASE_TAG');
const mintyxDefaultLinuxAmd64Sha256 = String.fromEnvironment(
  'MINTYX_LINUX_AMD64_SHA256',
);
const mintyxDefaultLinuxArm64Sha256 = String.fromEnvironment(
  'MINTYX_LINUX_ARM64_SHA256',
);
const mintyxDefaultReleaseBase = String.fromEnvironment(
  'MINTYX_RELEASE_BASE',
  defaultValue: 'https://github.com/Link2theWorld/mintyx/releases/download',
);

const mintyxRegions = ['jp', 'kr', 'hk', 'tw', 'sg', 'us', 'eu', 'other'];

enum MintyxDeployStep {
  inspect,
  panel,
  xray,
  service,
  setup,
  line,
  firewall,
  myntra,
}

enum MintyxStepStatus { pending, running, done, skipped, failed }

typedef MintyxStepReport =
    void Function(
      MintyxDeployStep step,
      MintyxStepStatus status,
      String detail,
    );

sealed class MintyxSshAuth {
  const MintyxSshAuth();
}

final class MintyxPasswordAuth extends MintyxSshAuth {
  const MintyxPasswordAuth(this.password);

  final String password;
}

final class MintyxKeyAuth extends MintyxSshAuth {
  const MintyxKeyAuth({
    required this.privateKeyPem,
    this.passphrase,
    this.sudoPassword,
  });

  final String privateKeyPem;
  final String? passphrase;
  final String? sudoPassword;
}

typedef MintyxHostKeyPrompt =
    Future<bool> Function({
      required String host,
      required int port,
      required String keyType,
      required String fingerprint,
      String? previousFingerprint,
    });

class MintyxDeployRequest {
  const MintyxDeployRequest({
    required this.host,
    this.port = 22,
    this.user = 'root',
    required this.auth,
    this.serverName = '',
    this.region = '',
    this.domain = '',
    this.skipFirstLine = false,
    this.pairWithMyntra = true,
    this.localPanelBinaryPath,
    this.previousTokenSha256,
    this.previousPublicKey,
    this.adminUser = mintyxDefaultAdminUser,
    this.adminPassword = '',
    this.geoDir = '',
    this.updateGeo = false,
  });

  final String host;
  final int port;
  final String user;
  final MintyxSshAuth auth;
  final String serverName;
  final String region;
  final String domain;
  final bool skipFirstLine;
  final bool pairWithMyntra;
  final String? localPanelBinaryPath;
  final String? previousTokenSha256;
  final String? previousPublicKey;
  final String adminUser;
  final String adminPassword;
  final String geoDir;
  final bool updateGeo;
}

class MintyxDeployResult {
  const MintyxDeployResult({
    required this.arch,
    required this.alreadyDeployed,
    required this.adminUser,
    required this.adminPassword,
    this.shareLink,
    this.lineName,
    this.port,
    required this.firewall,
    required this.lineSkipped,
    this.pairedServerId,
    this.importedLinks = 0,
    this.previousTokenRevoked = false,
    this.previousKeyRemoved = false,
    this.domainLines = '',
    this.naivePort,
    this.hysteria2Port,
    this.domainError,
  });

  final String arch;
  final bool alreadyDeployed;
  final String adminUser;
  final String adminPassword;
  final String? shareLink;
  final String? lineName;
  final int? port;
  final String firewall;
  final bool lineSkipped;
  final String? pairedServerId;
  final int importedLinks;
  final bool previousTokenRevoked;
  final bool previousKeyRemoved;
  final String domainLines;
  final int? naivePort;
  final int? hysteria2Port;
  final String? domainError;
}

class MintyxRepairRequest {
  const MintyxRepairRequest({
    required this.host,
    this.port = 22,
    this.user = 'root',
    required this.auth,
    required this.serverName,
    this.noClient = true,
    this.previousTokenSha256,
    this.previousPublicKey,
  });

  final String host;
  final int port;
  final String user;
  final MintyxSshAuth auth;
  final String serverName;
  final bool noClient;
  final String? previousTokenSha256;
  final String? previousPublicKey;
}

class MintyxRepairResult {
  const MintyxRepairResult({
    required this.serverId,
    required this.importedLinks,
    required this.panelAddress,
    required this.previousTokenRevoked,
    required this.previousKeyRemoved,
  });

  final String serverId;
  final int importedLinks;
  final String panelAddress;
  final bool previousTokenRevoked;
  final bool previousKeyRemoved;
}

class MintyxUpgradeRequest {
  const MintyxUpgradeRequest({
    required this.host,
    this.port = 22,
    this.user = 'root',
    required this.auth,
    this.updateGeo = false,
    this.localPanelBinaryPath,
  });

  final String host;
  final int port;
  final String user;
  final MintyxSshAuth auth;
  final bool updateGeo;
  final String? localPanelBinaryPath;
}

class MintyxUpgradeResult {
  const MintyxUpgradeResult({
    required this.arch,
    required this.panelDetail,
    required this.xrayDetail,
    required this.caddyDetail,
  });

  final String arch;
  final String panelDetail;
  final String xrayDetail;
  final String caddyDetail;
}

class MintyxResetPasswordResult {
  const MintyxResetPasswordResult({
    required this.adminUser,
    required this.adminPassword,
    required this.totpDisabled,
  });

  final String adminUser;
  final String adminPassword;
  final bool totpDisabled;
}

enum MintyxDeployErrorCode {
  invalidInput,
  unreachable,
  authFailed,
  hostKeyChanged,
  needsRoot,
  passphraseRequired,
  passphraseWrong,
  badKey,
  unsupportedServer,
  noPayload,
  uploadCorrupt,
  noCoverSite,
  panelNotAnswering,
  panelTaken,
  panelError,
  notDeployed,
  panelTooOld,
  tooManyTokens,
  panelServesTls,
  sshdForwardingDisabled,
  linkVerifyFailed,
  pairingFailed,
  timeout,
  canceled,
  unknown,
}

class MintyxDeployException implements Exception {
  const MintyxDeployException(this.code, this.message, {this.partialResult});

  final MintyxDeployErrorCode code;
  final String message;
  final MintyxDeployResult? partialResult;

  MintyxDeployException withPartialResult(MintyxDeployResult? partial) =>
      MintyxDeployException(
        code,
        message,
        partialResult: partial ?? partialResult,
      );

  @override
  String toString() => 'MintyxDeployException(${code.name}: $message)';
}

({String? tokenSha256, String? publicKey}) previousPairingCredentialsOf(
  PanelSecrets? secrets,
) {
  if (secrets == null) {
    return (tokenSha256: null, publicKey: null);
  }
  final trimmedToken = secrets.token.trim();
  final tokenSha256 = trimmedToken.isEmpty
      ? null
      : sha256.convert(utf8.encode(trimmedToken)).toString();
  final trimmedKey = secrets.privateKey.trim();
  String? publicKey;
  if (trimmedKey.isNotEmpty) {
    try {
      final pair = parsePanelSshPrivateKey(trimmedKey);
      final blob = pair.toPublicKey().encode();
      publicKey = '${pair.name} ${base64.encode(blob)}';
    } on PanelSshException {
      publicKey = null;
    }
  }
  return (tokenSha256: tokenSha256, publicKey: publicKey);
}

class MintyxKnownHostEntry {
  const MintyxKnownHostEntry({
    required this.keyType,
    required this.fingerprint,
    required this.addedAt,
    this.hostKey,
  });

  final String keyType;
  final String fingerprint;
  final DateTime addedAt;
  final String? hostKey;

  Map<String, Object?> toJson() => {
    'keyType': keyType,
    'fingerprint': fingerprint,
    'addedAt': addedAt.toUtc().toIso8601String(),
    if (hostKey != null && hostKey!.isNotEmpty) 'hostKey': hostKey,
  };

  static MintyxKnownHostEntry? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final keyType = raw['keyType'];
    final fingerprint = raw['fingerprint'];
    final addedAtRaw = raw['addedAt'];
    final hostKey = raw['hostKey'];
    if (keyType is! String ||
        keyType.isEmpty ||
        fingerprint is! String ||
        fingerprint.isEmpty) {
      return null;
    }
    final parsedDate = addedAtRaw is String
        ? DateTime.tryParse(addedAtRaw)?.toUtc()
        : null;
    return MintyxKnownHostEntry(
      keyType: keyType,
      fingerprint: fingerprint,
      addedAt:
          parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      hostKey: hostKey is String && hostKey.isNotEmpty ? hostKey : null,
    );
  }
}

String mintyxKnownHostAddress(String host, int port) =>
    host.contains(':') ? '[$host]:$port' : '$host:$port';

abstract interface class MintyxKnownHosts {
  factory MintyxKnownHosts.inMemory([
    Map<String, MintyxKnownHostEntry>? initial,
  ]) = InMemoryMintyxKnownHosts;

  factory MintyxKnownHosts.file(File file) = FileMintyxKnownHosts;

  factory MintyxKnownHosts.appSupport({
    Future<String> Function()? homeDirResolver,
  }) = AppSupportMintyxKnownHosts;

  Future<MintyxKnownHostEntry?> lookup(String address);

  Future<void> remember(String address, MintyxKnownHostEntry entry);

  Future<void> forget(String address);
}

class InMemoryMintyxKnownHosts implements MintyxKnownHosts {
  InMemoryMintyxKnownHosts([Map<String, MintyxKnownHostEntry>? initial])
    : _entries = {...?initial};

  final Map<String, MintyxKnownHostEntry> _entries;

  Map<String, MintyxKnownHostEntry> get entries => Map.unmodifiable(_entries);

  @override
  Future<MintyxKnownHostEntry?> lookup(String address) async =>
      _entries[address];

  @override
  Future<void> remember(String address, MintyxKnownHostEntry entry) async {
    _entries[address] = entry;
  }

  @override
  Future<void> forget(String address) async {
    _entries.remove(address);
  }
}

class FileMintyxKnownHosts implements MintyxKnownHosts {
  FileMintyxKnownHosts(this.file);

  final File file;
  Future<void> _serial = Future<void>.value();

  Future<T> _synchronized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _serial = _serial.whenComplete(() async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<Map<String, MintyxKnownHostEntry>> _loadUnlocked() async {
    if (!await file.exists()) {
      return <String, MintyxKnownHostEntry>{};
    }
    final content = await file.readAsString();
    if (content.trim().isEmpty) {
      return <String, MintyxKnownHostEntry>{};
    }
    final Object? decoded;
    try {
      decoded = json.decode(content);
    } on FormatException catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.unknown,
        'Known hosts file is damaged: ${error.message}',
      );
    }
    if (decoded is! Map) {
      return <String, MintyxKnownHostEntry>{};
    }
    final hostsRaw = decoded['hosts'];
    if (hostsRaw is! Map) {
      return <String, MintyxKnownHostEntry>{};
    }
    final result = <String, MintyxKnownHostEntry>{};
    hostsRaw.forEach((key, value) {
      if (key is String) {
        final entry = MintyxKnownHostEntry.fromJson(value);
        if (entry != null) {
          result[key] = entry;
        }
      }
    });
    return result;
  }

  Future<void> _saveUnlocked(Map<String, MintyxKnownHostEntry> hosts) async {
    final parent = file.parent;
    if (!await parent.exists()) {
      await parent.create(recursive: true);
    }
    final encoded = const JsonEncoder.withIndent('  ').convert({
      'hosts': {
        for (final MapEntry(:key, :value) in hosts.entries) key: value.toJson(),
      },
    });
    final suffix = Random.secure().nextInt(1 << 30).toRadixString(16);
    final tmp = File('${file.path}.$suffix.tmp');
    try {
      await tmp.writeAsString('$encoded\n', flush: true);
      await tmp.rename(file.path);
    } catch (_) {
      try {
        if (await tmp.exists()) {
          await tmp.delete();
        }
      } on FileSystemException {
        // Best-effort cleanup of unrenamed temp file.
      }
      rethrow;
    }
  }

  @override
  Future<MintyxKnownHostEntry?> lookup(String address) =>
      _synchronized(() async => (await _loadUnlocked())[address]);

  @override
  Future<void> remember(String address, MintyxKnownHostEntry entry) =>
      _synchronized(() async {
        final hosts = await _loadUnlocked();
        hosts[address] = entry;
        await _saveUnlocked(hosts);
      });

  @override
  Future<void> forget(String address) => _synchronized(() async {
    final hosts = await _loadUnlocked();
    if (hosts.remove(address) != null) {
      await _saveUnlocked(hosts);
    }
  });
}

class AppSupportMintyxKnownHosts implements MintyxKnownHosts {
  AppSupportMintyxKnownHosts({Future<String> Function()? homeDirResolver})
    : _homeDirResolver = homeDirResolver ?? (() => appPath.homeDirPath);

  final Future<String> Function() _homeDirResolver;
  FileMintyxKnownHosts? _delegate;

  Future<FileMintyxKnownHosts> _ensureDelegate() async {
    if (_delegate case final existing?) {
      return existing;
    }
    final dir = await _homeDirResolver();
    final created = FileMintyxKnownHosts(
      File(p.join(dir, 'mintyx_known_hosts.json')),
    );
    _delegate = created;
    return created;
  }

  @override
  Future<MintyxKnownHostEntry?> lookup(String address) async =>
      (await _ensureDelegate()).lookup(address);

  @override
  Future<void> remember(String address, MintyxKnownHostEntry entry) async =>
      (await _ensureDelegate()).remember(address, entry);

  @override
  Future<void> forget(String address) async =>
      (await _ensureDelegate()).forget(address);
}

@visibleForTesting
typedef MintyxExecOutcome = ({
  int? exitCode,
  Uint8List stdout,
  Uint8List stderr,
});

@visibleForTesting
abstract interface class MintyxSshSessionHandle {
  PinnedHostKey? get verifiedHostKey;

  String get hostKeyType;

  String get hostKeyFingerprint;

  Future<MintyxExecOutcome> execute(String command, {Stream<List<int>>? stdin});

  Future<SSHSocket> forwardLocal(String remoteHost, int remotePort);

  Future<void> close();
}

@visibleForTesting
typedef MintyxSshConnector =
    Future<MintyxSshSessionHandle> Function({
      required String host,
      required int port,
      required String user,
      required List<SSHKeyPair>? identities,
      required String? password,
      required List<SSHHostkeyType>? hostkeyAlgorithms,
      required bool Function(
        String negotiatedType,
        Uint8List fingerprint,
        PinnedHostKey? wireHostKey,
      )
      onVerifyHostKey,
      required Duration connectTimeout,
    });

List<SSHKeyPair> parseMintyxSshKeyAuth(MintyxKeyAuth auth) {
  final pem = auth.privateKeyPem.trim();
  if (pem.isEmpty) {
    throw const MintyxDeployException(
      MintyxDeployErrorCode.badKey,
      'SSH private key is empty',
    );
  }
  final bool encrypted;
  try {
    encrypted = SSHKeyPair.isEncryptedPem(pem);
  } catch (error) {
    throw MintyxDeployException(
      MintyxDeployErrorCode.badKey,
      'The private key could not be read: $error',
    );
  }
  final passphrase = auth.passphrase;
  if (encrypted && (passphrase == null || passphrase.isEmpty)) {
    throw const MintyxDeployException(
      MintyxDeployErrorCode.passphraseRequired,
      'The private key is protected by a passphrase',
    );
  }
  try {
    final keys = encrypted
        ? SSHKeyPair.fromPem(pem, passphrase)
        : SSHKeyPair.fromPem(pem);
    if (keys.isEmpty) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.badKey,
        'The private key file holds no usable key',
      );
    }
    return keys;
  } on MintyxDeployException {
    rethrow;
  } on SSHKeyDecryptError {
    if (encrypted) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.passphraseWrong,
        'The passphrase does not unlock the private key',
      );
    }
    throw const MintyxDeployException(
      MintyxDeployErrorCode.badKey,
      'The private key could not be read',
    );
  } on SSHKeyDecodeError catch (error) {
    if (encrypted) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.passphraseWrong,
        'The passphrase does not unlock the private key',
      );
    }
    throw MintyxDeployException(
      MintyxDeployErrorCode.badKey,
      'The private key could not be read: ${error.message}',
    );
  } catch (error) {
    throw MintyxDeployException(
      MintyxDeployErrorCode.badKey,
      'The private key could not be read: $error',
    );
  }
}

String canonicalSshKeyType(String negotiatedType) => switch (negotiatedType) {
  'rsa-sha2-512' || 'rsa-sha2-256' => 'ssh-rsa',
  _ => negotiatedType,
};

@visibleForTesting
List<PinnedHostKey> extractPreNewKeysHostKeys(Uint8List serverBytes) {
  final found = <PinnedHostKey>[];
  var offset = 0;
  var bannerPassed = false;
  while (offset < serverBytes.length) {
    final nl = serverBytes.indexOf(10, offset);
    if (nl == -1) {
      return found;
    }
    final line = latin1.decode(serverBytes.sublist(offset, nl));
    offset = nl + 1;
    if (line.startsWith('SSH-')) {
      bannerPassed = true;
      break;
    }
  }
  if (!bannerPassed) {
    return found;
  }
  final view = ByteData.sublistView(serverBytes);
  while (offset + 5 <= serverBytes.length) {
    final packetLen = view.getUint32(offset);
    if (packetLen < 2 || packetLen > 256 * 1024) {
      break;
    }
    final packetEnd = offset + 4 + packetLen;
    if (packetEnd > serverBytes.length) {
      break;
    }
    final padLen = serverBytes[offset + 4];
    final payloadLen = packetLen - padLen - 1;
    if (payloadLen < 1) {
      break;
    }
    final payloadStart = offset + 5;
    final msgId = serverBytes[payloadStart];
    if (msgId == 21) {
      break;
    }
    if ((msgId == 31 || msgId == 33) && payloadLen >= 5) {
      final ksLen = view.getUint32(payloadStart + 1);
      if (5 + ksLen <= payloadLen && ksLen >= 4) {
        final ks = Uint8List.sublistView(
          serverBytes,
          payloadStart + 5,
          payloadStart + 5 + ksLen,
        );
        final candidate = _tryParseHostKeyBlob(ks);
        if (candidate != null) {
          found.add(candidate);
        }
      }
    }
    offset = packetEnd;
  }
  return found;
}

PinnedHostKey? _tryParseHostKeyBlob(Uint8List blob) {
  try {
    final keyType = SSHHostKey.getType(blob);
    if (!PinnedHostKey.supportedTypes.contains(keyType)) {
      return null;
    }
    return PinnedHostKey.tryParse('$keyType ${base64.encode(blob)}');
  } catch (_) {
    return null;
  }
}

class _KexHostKeyCaptureSocket implements SSHSocket {
  _KexHostKeyCaptureSocket(this._inner) {
    _subscription = _inner.stream.listen(
      _onData,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: false,
    );
  }

  static const _maxInspectBytes = 128 * 1024;

  final SSHSocket _inner;
  final _controller = StreamController<Uint8List>();
  final _preNewKeys = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _subscription;
  var _inspecting = true;
  var _closed = false;

  PinnedHostKey? matchVerified(String negotiatedType, Uint8List fingerprint) {
    final bytes = _preNewKeys.toBytes();
    for (final candidate in extractPreNewKeysHostKeys(bytes)) {
      if (candidate.verifyFingerprint(negotiatedType, fingerprint)) {
        _stopInspecting();
        return candidate;
      }
    }
    return null;
  }

  void _stopInspecting() {
    _inspecting = false;
    _preNewKeys.clear();
  }

  void _onData(Uint8List chunk) {
    if (_inspecting) {
      if (_preNewKeys.length + chunk.length <= _maxInspectBytes) {
        _preNewKeys.add(chunk);
      } else {
        _stopInspecting();
      }
    }
    if (!_controller.isClosed) {
      _controller.add(chunk);
    }
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (!_controller.isClosed) {
      _controller.addError(error, stackTrace);
    }
  }

  void _onDone() {
    unawaited(_closeController());
  }

  Future<void> _closeController() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  @override
  Stream<Uint8List> get stream => _controller.stream;

  @override
  StreamSink<List<int>> get sink => _inner.sink;

  @override
  Future<void> get done => _inner.done;

  @override
  Future<void> flush() => _inner.flush();

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    _stopInspecting();
    await _subscription?.cancel();
    _subscription = null;
    await _closeController();
    await _inner.close();
  }

  @override
  void destroy() {
    if (_closed) {
      return;
    }
    _closed = true;
    _stopInspecting();
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(_closeController());
    _inner.destroy();
  }
}

class _DartMintyxSshSessionHandle implements MintyxSshSessionHandle {
  _DartMintyxSshSessionHandle({
    required SSHClient client,
    required SSHSocket socket,
    required this.verifiedHostKey,
    required this.hostKeyType,
    required this.hostKeyFingerprint,
  }) : _client = client,
       _socket = socket;

  static const _maxCapturedBytes = 1 << 20;

  final SSHClient _client;
  final SSHSocket _socket;

  @override
  final PinnedHostKey? verifiedHostKey;

  @override
  final String hostKeyType;

  @override
  final String hostKeyFingerprint;

  @override
  Future<MintyxExecOutcome> execute(
    String command, {
    Stream<List<int>>? stdin,
  }) async {
    final session = await _client.execute(command);
    final stdoutFuture = _collectCapped(session.stdout, _maxCapturedBytes);
    final stderrFuture = _collectCapped(session.stderr, _maxCapturedBytes);
    try {
      if (stdin != null) {
        await for (final chunk in stdin) {
          session.stdin.add(
            chunk is Uint8List ? chunk : Uint8List.fromList(chunk),
          );
        }
      }
      await session.stdin.close();
    } catch (_) {
      session.close();
      rethrow;
    }
    final results = await Future.wait<Object?>([
      stdoutFuture,
      stderrFuture,
      session.done,
    ]);
    return (
      exitCode: session.exitCode,
      stdout: results[0]! as Uint8List,
      stderr: results[1]! as Uint8List,
    );
  }

  static Future<Uint8List> _collectCapped(
    Stream<Uint8List> stream,
    int maxBytes,
  ) async {
    final builder = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      final remaining = maxBytes - builder.length;
      if (remaining <= 0) {
        continue;
      }
      if (chunk.length <= remaining) {
        builder.add(chunk);
      } else {
        builder.add(Uint8List.sublistView(chunk, 0, remaining));
      }
    }
    return builder.takeBytes();
  }

  @override
  Future<SSHSocket> forwardLocal(String remoteHost, int remotePort) =>
      _client.forwardLocal(remoteHost, remotePort);

  @override
  Future<void> close() async {
    await _client.close().catchError((Object _) {});
    await _socket.close().catchError((Object _) {});
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

enum _RootMode { unknown, direct, sudo, sudoPassword }

class _RemoteExitException implements Exception {
  const _RemoteExitException({
    required this.what,
    required this.code,
    required this.stdout,
    required this.stderr,
  });

  final String what;
  final int code;
  final String stdout;
  final String stderr;

  MintyxCommandOutput get output =>
      MintyxCommandOutput(stdout: stdout, stderr: stderr);

  @override
  String toString() {
    final tail = output.lastStderrLines();
    if (tail.isEmpty) {
      return '$what failed on the server (exit $code)';
    }
    return '$what failed on the server (exit $code): $tail';
  }
}

class _DeploySshConnection {
  _DeploySshConnection({
    required this.host,
    required this.port,
    required this.user,
    required this.sudoPassword,
    required this.handle,
  });

  static const _cmdWhoami = 'id -u';
  static const _cmdShell = 'sh -s';
  static const _cmdSudoProbe = 'sudo -k -n true';
  static const _cmdSudoShell = 'sudo -n sh -s';
  static const _cmdSudoPasswordTest = "sudo -k -S -p '' true";
  static const _cmdSudoPasswordSh =
      "sudo -k -S -p '' sh -c 'IFS= read -r _; exec sh -s'";

  final String host;
  final int port;
  final String user;
  final String? sudoPassword;
  final MintyxSshSessionHandle handle;

  _RootMode _rootMode = _RootMode.unknown;
  PinnedHostKey? _resolvedHostKey;

  Future<void> close() => handle.close();

  Future<MintyxCommandOutput> runCommand(
    String what,
    String command, {
    Stream<List<int>>? stdin,
  }) async {
    final MintyxExecOutcome outcome;
    try {
      outcome = await handle.execute(command, stdin: stdin);
    } on TimeoutException {
      throw MintyxDeployException(
        MintyxDeployErrorCode.timeout,
        '$what timed out',
      );
    } catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.unreachable,
        '$what: SSH session failed: $error',
      );
    }
    final stdoutText = utf8.decode(outcome.stdout, allowMalformed: true);
    final stderrText = utf8.decode(outcome.stderr, allowMalformed: true);
    if (outcome.exitCode != 0) {
      throw _RemoteExitException(
        what: what,
        code: outcome.exitCode ?? -1,
        stdout: stdoutText,
        stderr: stderrText,
      );
    }
    return MintyxCommandOutput(stdout: stdoutText, stderr: stderrText);
  }

  Future<_RootMode> ensureRoot() async {
    if (_rootMode != _RootMode.unknown) {
      return _rootMode;
    }
    final whoami = await runCommand('id -u', _cmdWhoami);
    if (whoami.stdout.trim() == '0') {
      _rootMode = _RootMode.direct;
      return _rootMode;
    }
    try {
      await runCommand('sudo', _cmdSudoProbe);
      _rootMode = _RootMode.sudo;
      return _rootMode;
    } on _RemoteExitException {
      // Needs a password for sudo.
    }
    final pw = sudoPassword ?? '';
    if (pw.isEmpty) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.needsRoot,
        'User $user cannot run commands as root: '
        'sudo asks for a password and none was given',
      );
    }
    if (pw.contains('\r') || pw.contains('\n')) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.needsRoot,
        'User $user cannot run commands as root: '
        'the password contains a line break',
      );
    }
    try {
      await runCommand(
        'sudo',
        _cmdSudoPasswordTest,
        stdin: Stream<List<int>>.value(utf8.encode('$pw\n')),
      );
    } on _RemoteExitException {
      throw MintyxDeployException(
        MintyxDeployErrorCode.needsRoot,
        'User $user cannot run commands as root: '
        'sudo refused the password, or this user is not allowed to use sudo',
      );
    }
    _rootMode = _RootMode.sudoPassword;
    return _rootMode;
  }

  Future<MintyxCommandOutput> runRoot(MintyxScript script) async {
    final mode = await ensureRoot();
    final rendered = script.render();
    return switch (mode) {
      _RootMode.direct => runCommand(
        script.name,
        _cmdShell,
        stdin: Stream<List<int>>.value(utf8.encode(rendered)),
      ),
      _RootMode.sudo => runCommand(
        script.name,
        _cmdSudoShell,
        stdin: Stream<List<int>>.value(utf8.encode(rendered)),
      ),
      _RootMode.sudoPassword || _RootMode.unknown => runCommand(
        script.name,
        _cmdSudoPasswordSh,
        stdin: Stream<List<int>>.value(
          utf8.encode('${sudoPassword!}\n\n$rendered'),
        ),
      ),
    };
  }

  Future<String> remoteSha256(String remotePath) async {
    final out = await runRoot(
      MintyxScript(
        name: 'file-sha256',
        body: mintyxFileSha256Body,
        vars: [('FILE', remotePath)],
      ),
    );
    return out.values['sha256'] ?? '';
  }

  Future<void> uploadStream(
    Stream<List<int>> data, {
    required String dest,
    required String mode,
    String? expectedSha256,
  }) async {
    await ensureRoot();
    final sink = _DigestSink();
    final hasher = sha256.startChunkedConversion(sink);
    final teeStream = data.map((chunk) {
      hasher.add(chunk);
      return chunk;
    });
    String? validTmp;
    try {
      final uploadOut = await runCommand(
        'upload',
        mintyxCmdUpload,
        stdin: teeStream,
      );
      hasher.close();
      final actualSha256 = sink.value!.toString();
      if (expectedSha256 != null &&
          expectedSha256.isNotEmpty &&
          actualSha256 != expectedSha256.toLowerCase()) {
        final candidateTmp = uploadOut.stdout.trim();
        if (_isValidUploadTmp(candidateTmp)) {
          validTmp = candidateTmp;
        }
        throw const MintyxDeployException(
          MintyxDeployErrorCode.uploadCorrupt,
          'Local binary digest changed while uploading',
        );
      }
      final tmp = uploadOut.stdout.trim();
      if (!_isValidUploadTmp(tmp)) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.unknown,
          'Unexpected temporary upload path: $tmp',
        );
      }
      validTmp = tmp;
      await runRoot(
        MintyxScript(
          name: 'install-file',
          body: mintyxInstallFileBody,
          vars: [
            ('SRC', tmp),
            ('DEST', dest),
            ('SHA256', actualSha256),
            ('MODE', mode),
          ],
        ),
      );
      validTmp = null;
    } on _RemoteExitException catch (error) {
      if (error.code == mintyxUploadMismatchExit ||
          error.output.values['checksum'] == 'mismatch') {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.uploadCorrupt,
          'The uploaded file arrived damaged',
        );
      }
      rethrow;
    } finally {
      hasher.close();
      if (validTmp != null) {
        await _removeUploadBestEffort(validTmp);
      }
    }
  }

  static bool _isValidUploadTmp(String tmp) =>
      tmp.startsWith(mintyxUploadTmpPrefix) &&
      !RegExp(r'''[\s'"]''').hasMatch(tmp);

  Future<void> _removeUploadBestEffort(String tmp) async {
    try {
      await runCommand('upload cleanup', "rm -f '$tmp'");
    } catch (_) {
      // Best-effort cleanup of /tmp upload on failed install.
    }
  }

  Future<PinnedHostKey> resolvePinnedHostKey() async {
    if (_resolvedHostKey case final cached?) {
      return cached;
    }
    if (handle.verifiedHostKey case final wireKey?) {
      _resolvedHostKey = wireKey;
      return wireKey;
    }
    final out = await runRoot(
      const MintyxScript(
        name: 'host-public-keys',
        body: mintyxHostPublicKeysBody,
      ),
    );
    final fpBytes = Uint8List.fromList(utf8.encode(handle.hostKeyFingerprint));
    for (final line in out.stdout.split('\n')) {
      final parsed = PinnedHostKey.tryParse(line);
      if (parsed != null &&
          parsed.verifyFingerprint(handle.hostKeyType, fpBytes)) {
        _resolvedHostKey = parsed;
        return parsed;
      }
    }
    throw const MintyxDeployException(
      MintyxDeployErrorCode.linkVerifyFailed,
      'Could not resolve the verified SSH host public key for pairing',
    );
  }
}

class _DeployPanelHttpClient {
  _DeployPanelHttpClient({
    required this.panelAddress,
    required this.serverHost,
    required SshChannelOpener channelOpener,
    this.bearerToken,
  }) : _adapter = SshHttpClientAdapter(
         panelAddress: panelAddress,
         serverHost: serverHost,
         channelOpener: channelOpener,
       ) {
    _dio = Dio(
      BaseOptions(
        baseUrl: 'http://${panelAddress.hostHeader}',
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
        followRedirects: false,
        responseType: ResponseType.plain,
        validateStatus: (_) => true,
      ),
    )..httpClientAdapter = _adapter;
  }

  final PanelAddress panelAddress;
  final String serverHost;
  final String? bearerToken;
  final SshHttpClientAdapter _adapter;
  late final Dio _dio;
  final Map<String, String> _cookies = <String, String>{};

  Future<Object?> requestJson(
    String method,
    String path, {
    Object? body,
    Duration? receiveTimeout,
  }) async {
    final headers = <String, Object?>{
      HttpHeaders.acceptHeader: 'application/json',
    };
    if (body != null) {
      headers[HttpHeaders.contentTypeHeader] = 'application/json';
    }
    final token = bearerToken;
    if (token != null && token.isNotEmpty) {
      headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    } else {
      if (method.toUpperCase() != 'GET') {
        headers['X-Mintyx'] = '1';
      }
      if (_cookies.isNotEmpty) {
        headers[HttpHeaders.cookieHeader] = [
          for (final MapEntry(:key, :value) in _cookies.entries) '$key=$value',
        ].join('; ');
      }
    }
    final Response<String> response;
    try {
      response = await _dio.request<String>(
        path,
        data: body == null ? null : json.encode(body),
        options: Options(
          method: method,
          headers: headers,
          receiveTimeout: receiveTimeout,
        ),
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.timeout,
          'Panel HTTP request timed out ($method $path)',
        );
      }
      throw MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Could not reach panel over SSH tunnel: ${error.message ?? error.error}',
      );
    }
    if (token == null || token.isEmpty) {
      _storeCookies(response.headers[HttpHeaders.setCookieHeader]);
    }
    final status = response.statusCode ?? 0;
    final rawText = response.data ?? '';
    if (status >= 400) {
      throw _parsePanelError(status, rawText);
    }
    if (rawText.trim().isEmpty) {
      return null;
    }
    try {
      return json.decode(rawText);
    } on FormatException catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel returned invalid JSON ($method $path): ${error.message}',
      );
    }
  }

  void _storeCookies(List<String>? setCookieHeaders) {
    if (setCookieHeaders == null) {
      return;
    }
    for (final header in setCookieHeaders) {
      final firstPair = header.split(';').first.trim();
      final eq = firstPair.indexOf('=');
      if (eq > 0) {
        final name = firstPair.substring(0, eq).trim();
        final value = firstPair.substring(eq + 1).trim();
        if (name.isNotEmpty) {
          if (value.isEmpty) {
            _cookies.remove(name);
          } else {
            _cookies[name] = value;
          }
        }
      }
    }
  }

  static MintyxDeployException _parsePanelError(int status, String rawBody) {
    var code = '';
    var message = '';
    var field = '';
    try {
      final decoded = json.decode(rawBody);
      if (decoded is Map) {
        final errObj = decoded['error'];
        if (errObj is Map) {
          code = '${errObj['code'] ?? ''}';
          message = '${errObj['message'] ?? ''}';
          field = '${errObj['field'] ?? ''}';
        }
      }
    } on FormatException {
      // Non-JSON error body from panel.
    }
    final detail = StringBuffer('Panel answered HTTP $status');
    if (code.isNotEmpty) {
      detail.write(' $code');
    }
    if (message.isNotEmpty) {
      detail.write(': $message');
    }
    if (field.isNotEmpty) {
      detail.write(' ($field)');
    }
    return MintyxDeployException(
      MintyxDeployErrorCode.panelError,
      detail.toString(),
    );
  }

  void close() {
    _dio.close(force: true);
  }
}

class _MutableDeployProgress {
  var hasProgress = false;
  var arch = '';
  var alreadyDeployed = false;
  var adminUser = '';
  var adminPassword = '';
  String? shareLink;
  String? lineName;
  int? port;
  var firewall = '';
  var lineSkipped = false;
  String? pairedServerId;
  var importedLinks = 0;
  var previousTokenRevoked = false;
  var previousKeyRemoved = false;
  var domainLines = '';
  int? naivePort;
  int? hysteria2Port;
  String? domainError;

  MintyxDeployResult toResult() => MintyxDeployResult(
    arch: arch,
    alreadyDeployed: alreadyDeployed,
    adminUser: adminUser,
    adminPassword: adminPassword,
    shareLink: shareLink,
    lineName: lineName,
    port: port,
    firewall: firewall,
    lineSkipped: lineSkipped,
    pairedServerId: pairedServerId,
    importedLinks: importedLinks,
    previousTokenRevoked: previousTokenRevoked,
    previousKeyRemoved: previousKeyRemoved,
    domainLines: domainLines,
    naivePort: naivePort,
    hysteria2Port: hysteria2Port,
    domainError: domainError,
  );
}

class MintyxDeployer {
  MintyxDeployer({
    PanelProxyResolver? findProxy,
    MintyxKnownHosts? knownHosts,
    this.onHostKeyChanged,
    this.onPair,
    Dio? downloadDio,
    this.connectTimeout = const Duration(seconds: 15),
    this.panelWaitTimeout = const Duration(seconds: 45),
    this.panelPollInterval = const Duration(milliseconds: 500),
    this.certWaitTimeout = const Duration(minutes: 4),
    this.releaseBase = mintyxDefaultReleaseBase,
    this.releaseTag = mintyxDefaultReleaseTag,
    this.linuxAmd64Sha256 = mintyxDefaultLinuxAmd64Sha256,
    this.linuxArm64Sha256 = mintyxDefaultLinuxArm64Sha256,
    DateTime Function()? now,
    @visibleForTesting MintyxSshConnector? sshConnector,
    @visibleForTesting SshSocketOpener? socketOpener,
  }) : _findProxy = findProxy ?? request.proxyFor,
       _knownHosts = knownHosts ?? MintyxKnownHosts.appSupport(),
       _downloadDio = downloadDio,
       _now = now ?? DateTime.now,
       _sshConnector = sshConnector,
       _socketOpener = socketOpener;

  static const _maxLabelRunes = 64;
  static const _reloadRetryWindow = Duration(seconds: 5);
  static const _reloadRetryStep = Duration(milliseconds: 100);

  final PanelProxyResolver _findProxy;
  final MintyxKnownHosts _knownHosts;
  final MintyxHostKeyPrompt? onHostKeyChanged;
  final PairingHandler? onPair;
  final Dio? _downloadDio;
  final Duration connectTimeout;
  final Duration panelWaitTimeout;
  final Duration panelPollInterval;
  final Duration certWaitTimeout;
  final String releaseBase;
  final String releaseTag;
  final String linuxAmd64Sha256;
  final String linuxArm64Sha256;
  final DateTime Function() _now;
  final MintyxSshConnector? _sshConnector;
  final SshSocketOpener? _socketOpener;

  static Dio _buildProxyDio(PanelProxyResolver findProxy) {
    final dio = Dio(BaseOptions(headers: {'User-Agent': 'Myntra'}));
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () => HttpClient()
        ..badCertificateCallback = ((_, _, _) => false)
        ..findProxy = findProxy,
    );
    return dio;
  }

  Future<MintyxDeployResult> deploy(
    MintyxDeployRequest deployRequest, {
    MintyxStepReport? onStep,
    PairingHandler? onPair,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) async {
    final host = _validateHost(deployRequest.host);
    final port = _validatePort(deployRequest.port);
    final user = _validateUser(deployRequest.user);
    final serverName = _validateLabel('serverName', deployRequest.serverName);
    final adminUser = deployRequest.adminUser.trim().isEmpty
        ? mintyxDefaultAdminUser
        : _validateLabel('adminUser', deployRequest.adminUser);
    var region = '';
    var domain = '';
    if (!deployRequest.skipFirstLine) {
      final rawRegion = deployRequest.region.trim().toLowerCase();
      region = rawRegion == 'unsure' ? '' : rawRegion;
      if (region.isNotEmpty && !mintyxRegions.contains(region)) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.invalidInput,
          'Unknown server region: ${deployRequest.region}',
        );
      }
      var rawDomain = deployRequest.domain.trim().toLowerCase();
      if (rawDomain.endsWith('.')) {
        rawDomain = rawDomain.substring(0, rawDomain.length - 1);
      }
      if (rawDomain.isNotEmpty && !isValidMintyxDomain(rawDomain)) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.invalidInput,
          'Invalid domain name: ${deployRequest.domain}',
        );
      }
      domain = rawDomain;
    }
    if (deployRequest.geoDir.isNotEmpty &&
        !isValidMintyxGeoDir(deployRequest.geoDir)) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Invalid geo directory: ${deployRequest.geoDir}',
      );
    }
    final pairHandler = onPair ?? this.onPair;
    if (deployRequest.pairWithMyntra && pairHandler == null) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Pairing handler is required when pairWithMyntra is enabled',
      );
    }
    final localBinary = await _prepareLocalPanelBinary(
      deployRequest.localPanelBinaryPath,
    );

    final progress = _MutableDeployProgress();
    void report(
      MintyxDeployStep step,
      MintyxStepStatus status, [
      String detail = '',
    ]) {
      onStep?.call(step, status, detail);
    }

    Future<String> runStep(
      MintyxDeployStep step,
      Future<String> Function() action,
    ) async {
      report(step, MintyxStepStatus.running);
      try {
        final detail = await action();
        report(step, MintyxStepStatus.done, detail);
        return detail;
      } catch (error) {
        final mapped = _mapException(error, partialResult: _partial(progress));
        report(step, MintyxStepStatus.failed, mapped.message);
        throw mapped;
      }
    }

    final conn = await _connectSsh(
      host: host,
      port: port,
      user: user,
      auth: deployRequest.auth,
      onHostKeyChanged: onHostKeyChanged ?? this.onHostKeyChanged,
    );
    try {
      await conn.ensureRoot();

      await runStep(MintyxDeployStep.inspect, () async {
        final inspection = await _inspectServer(conn);
        if (localBinary != null && localBinary.arch != inspection.arch) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.noPayload,
            'Local panel binary is built for linux/${localBinary.arch}, '
            'server is linux/${inspection.arch}',
          );
        }
        progress
          ..arch = inspection.arch
          ..hasProgress = true;
        return 'linux/${inspection.arch}';
      });

      var restartService = false;
      await runStep(MintyxDeployStep.panel, () async {
        final installed = await _installPanelBinary(
          conn,
          arch: progress.arch,
          destPath: mintyxPanelBinaryPath,
          localBinary: localBinary,
        );
        if (installed.changed) {
          restartService = true;
        }
        return installed.detail;
      });

      await runStep(MintyxDeployStep.xray, () async {
        final xray = await _installXray(
          conn,
          arch: progress.arch,
          updateGeo: deployRequest.updateGeo,
        );
        final cleanGeo = deployRequest.geoDir.isEmpty
            ? ''
            : p.posix.normalize(deployRequest.geoDir);
        if ((cleanGeo.isEmpty || cleanGeo == mintyxXrayDir) &&
            (xray.geo == 'updated' || xray.geo == 'installed')) {
          restartService = true;
        }
        final caddy = await _installCaddy(conn, arch: progress.arch);
        if (caddy.replaced) {
          restartService = true;
        }
        return '$mintyxXrayVersion ${xray.xray}, geo files ${xray.geo}; '
            '${caddy.detail}';
      });

      final panelAddr = PanelAddress.tryParse(mintyxDefaultPanelAddr)!;
      final panelHttp = _DeployPanelHttpClient(
        panelAddress: panelAddr,
        serverHost: host,
        channelOpener: conn.handle.forwardLocal,
      );
      try {
        var needsSetup = false;
        var newDatabase = false;
        await runStep(MintyxDeployStep.service, () async {
          final out = await conn.runRoot(
            MintyxScript(
              name: 'service',
              body: mintyxServiceBody,
              vars: [
                ('DATA', mintyxDataDir),
                ('UNIT_PATH', mintyxUnitPath),
                ('UNIT', mintyxUnitFor(deployRequest.geoDir)),
                ('RESTART', restartService ? '1' : '0'),
                ('BIN', mintyxPanelBinaryPath),
                ('PROC', '/proc'),
              ],
            ),
          );
          newDatabase = out.values['database'] == 'new';
          needsSetup = await _waitForPanelSession(conn, panelHttp);
          return out.values['service'] ?? 'started';
        });

        if (!needsSetup && newDatabase) {
          await runStep(MintyxDeployStep.setup, () async {
            throw const MintyxDeployException(
              MintyxDeployErrorCode.panelTaken,
              'Someone else set up the panel while it was being installed: '
              'it had no database before starting, yet it already has an admin',
            );
          });
        }

        if (!needsSetup && deployRequest.adminPassword.isEmpty) {
          progress.alreadyDeployed = true;
          report(MintyxDeployStep.setup, MintyxStepStatus.skipped);
          report(MintyxDeployStep.line, MintyxStepStatus.skipped);
          report(MintyxDeployStep.firewall, MintyxStepStatus.skipped);
        } else {
          await runStep(MintyxDeployStep.setup, () async {
            if (needsSetup) {
              final setupKey = await _readSetupKey(conn);
              final generatedPassword = _generateAdminPassword();
              await panelHttp.requestJson(
                'POST',
                '/api/setup',
                body: {
                  'username': adminUser,
                  'password': generatedPassword,
                  'setupKey': setupKey,
                },
              );
              progress
                ..adminUser = adminUser
                ..adminPassword = generatedPassword
                ..hasProgress = true;
              await panelHttp.requestJson(
                'PUT',
                '/api/settings',
                body: {'publicHost': host, 'subscriptionBaseUrl': ''},
              );
              return adminUser;
            }
            progress
              ..adminUser = adminUser
              ..adminPassword = deployRequest.adminPassword
              ..hasProgress = true;
            await panelHttp.requestJson(
              'POST',
              '/api/login',
              body: {
                'username': adminUser,
                'password': deployRequest.adminPassword,
              },
            );
            final current = await panelHttp.requestJson('GET', '/api/settings');
            final publicHost = current is Map
                ? '${current['publicHost'] ?? ''}'
                : '';
            final subBase = current is Map
                ? '${current['subscriptionBaseUrl'] ?? ''}'
                : '';
            if (publicHost.isEmpty) {
              await panelHttp.requestJson(
                'PUT',
                '/api/settings',
                body: {'publicHost': host, 'subscriptionBaseUrl': subBase},
              );
            }
            return 'resumed';
          });

          if (deployRequest.skipFirstLine) {
            progress.lineSkipped = true;
            report(MintyxDeployStep.line, MintyxStepStatus.skipped);
            report(MintyxDeployStep.firewall, MintyxStepStatus.skipped);
          } else {
            await runStep(MintyxDeployStep.line, () async {
              final visitorName = deployRequest.pairWithMyntra
                  ? mintyxDefaultMyntraClientName
                  : '';
              final detail = await _createFirstLineAndVisitor(
                panelHttp,
                progress: progress,
                region: region,
                domain: domain,
                visitorName: visitorName,
              );
              return detail;
            });

            await runStep(MintyxDeployStep.firewall, () async {
              final out = await conn.runRoot(
                MintyxScript(
                  name: 'firewall',
                  body: mintyxFirewallBody,
                  vars: [('PORT', '${progress.port!}')],
                ),
              );
              final fw = out.values['firewall'] ?? 'none';
              progress.firewall = fw;
              return fw;
            });
          }
        }
      } finally {
        panelHttp.close();
      }

      if (!deployRequest.pairWithMyntra) {
        report(MintyxDeployStep.myntra, MintyxStepStatus.skipped);
      } else {
        await runStep(MintyxDeployStep.myntra, () async {
          final displayName = serverName.isEmpty ? host : serverName;
          final paired = await _pairServerWithMyntra(
            conn,
            displayName: displayName,
            skipVisitor: deployRequest.skipFirstLine,
            previousTokenSha256: deployRequest.previousTokenSha256,
            previousPublicKey: deployRequest.previousPublicKey,
            pairHandler: pairHandler!,
          );
          progress
            ..pairedServerId = paired.serverId
            ..importedLinks = paired.importedLinks
            ..previousTokenRevoked = paired.previousTokenRevoked
            ..previousKeyRemoved = paired.previousKeyRemoved;
          return displayName;
        });
      }

      return progress.toResult();
    } catch (error) {
      throw _mapException(error, partialResult: _partial(progress));
    } finally {
      await conn.close();
    }
  }

  Future<MintyxRepairResult> repairPairing(
    MintyxRepairRequest repairRequest, {
    PairingHandler? onPair,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) async {
    final host = _validateHost(repairRequest.host);
    final port = _validatePort(repairRequest.port);
    final user = _validateUser(repairRequest.user);
    final serverName = _validateLabel('serverName', repairRequest.serverName);
    final pairHandler = onPair ?? this.onPair;
    if (pairHandler == null) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Pairing handler is required for repairPairing',
      );
    }

    final conn = await _connectSsh(
      host: host,
      port: port,
      user: user,
      auth: repairRequest.auth,
      onHostKeyChanged: onHostKeyChanged ?? this.onHostKeyChanged,
    );
    try {
      await conn.ensureRoot();
      final displayName = serverName.isEmpty ? host : serverName;
      return await _pairServerWithMyntra(
        conn,
        displayName: displayName,
        skipVisitor: repairRequest.noClient,
        previousTokenSha256: repairRequest.previousTokenSha256,
        previousPublicKey: repairRequest.previousPublicKey,
        pairHandler: pairHandler,
      );
    } catch (error) {
      throw _mapException(error);
    } finally {
      await conn.close();
    }
  }

  Future<MintyxUpgradeResult> upgradeServer(
    MintyxUpgradeRequest upgradeRequest, {
    MintyxStepReport? onStep,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) async {
    final host = _validateHost(upgradeRequest.host);
    final port = _validatePort(upgradeRequest.port);
    final user = _validateUser(upgradeRequest.user);
    final localBinary = await _prepareLocalPanelBinary(
      upgradeRequest.localPanelBinaryPath,
    );

    void report(
      MintyxDeployStep step,
      MintyxStepStatus status, [
      String detail = '',
    ]) {
      onStep?.call(step, status, detail);
    }

    final conn = await _connectSsh(
      host: host,
      port: port,
      user: user,
      auth: upgradeRequest.auth,
      onHostKeyChanged: onHostKeyChanged ?? this.onHostKeyChanged,
    );
    try {
      await conn.ensureRoot();

      report(MintyxDeployStep.inspect, MintyxStepStatus.running);
      final ({String arch, MintyxDiscoveredPanelInfo info}) target;
      try {
        final inspection = await _inspectServer(conn);
        if (localBinary != null && localBinary.arch != inspection.arch) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.noPayload,
            'Local panel binary is built for linux/${localBinary.arch}, '
            'server is linux/${inspection.arch}',
          );
        }
        final info = await _discoverPanelInfo(conn);
        final checkOut = await conn.runRoot(
          MintyxScript(
            name: 'upgrade-check',
            body: mintyxUpgradeCheckBody,
            vars: [('DATA', info.dataDir)],
          ),
        );
        if (checkOut.values['deployed'] != '1') {
          throw const MintyxDeployException(
            MintyxDeployErrorCode.notDeployed,
            'This server has no Mintyx panel installed',
          );
        }
        target = (arch: inspection.arch, info: info);
        report(
          MintyxDeployStep.inspect,
          MintyxStepStatus.done,
          'linux/${inspection.arch}',
        );
      } catch (error) {
        final mapped = _mapException(error);
        report(
          MintyxDeployStep.inspect,
          MintyxStepStatus.failed,
          mapped.message,
        );
        throw mapped;
      }

      var restartService = false;
      report(MintyxDeployStep.panel, MintyxStepStatus.running);
      final String panelDetail;
      try {
        final installed = await _installPanelBinary(
          conn,
          arch: target.arch,
          destPath: target.info.binary,
          localBinary: localBinary,
        );
        if (installed.changed) {
          restartService = true;
        }
        panelDetail = installed.detail;
        report(MintyxDeployStep.panel, MintyxStepStatus.done, panelDetail);
      } catch (error) {
        final mapped = _mapException(error);
        report(MintyxDeployStep.panel, MintyxStepStatus.failed, mapped.message);
        throw mapped;
      }

      report(MintyxDeployStep.xray, MintyxStepStatus.running);
      final String xrayDetail;
      final String caddyDetail;
      try {
        final xray = await _installXray(
          conn,
          arch: target.arch,
          updateGeo: upgradeRequest.updateGeo,
        );
        if (xray.xray == 'installed' ||
            xray.geo == 'updated' ||
            xray.geo == 'installed') {
          restartService = true;
        }
        xrayDetail = '$mintyxXrayVersion ${xray.xray}, geo files ${xray.geo}';
        final caddy = await _installCaddy(conn, arch: target.arch);
        if (caddy.replaced) {
          restartService = true;
        }
        caddyDetail = caddy.detail;
        report(
          MintyxDeployStep.xray,
          MintyxStepStatus.done,
          '$xrayDetail; $caddyDetail',
        );
      } catch (error) {
        final mapped = _mapException(error);
        report(MintyxDeployStep.xray, MintyxStepStatus.failed, mapped.message);
        throw mapped;
      }

      report(MintyxDeployStep.service, MintyxStepStatus.running);
      try {
        final out = await conn.runRoot(
          MintyxScript(
            name: 'upgrade-restart',
            body: mintyxUpgradeRestartBody,
            vars: [
              ('RESTART', restartService ? '1' : '0'),
              ('BIN', target.info.binary),
              ('PROC', '/proc'),
            ],
          ),
        );
        if (!target.info.hasTls) {
          final panelAddr =
              PanelAddress.tryParse(target.info.listenAddr) ??
              PanelAddress.tryParse(mintyxDefaultPanelAddr)!;
          final panelHttp = _DeployPanelHttpClient(
            panelAddress: panelAddr,
            serverHost: host,
            channelOpener: conn.handle.forwardLocal,
          );
          try {
            await _waitForPanelSession(conn, panelHttp);
          } finally {
            panelHttp.close();
          }
        }
        report(
          MintyxDeployStep.service,
          MintyxStepStatus.done,
          out.values['service'] ?? 'started',
        );
      } catch (error) {
        final mapped = _mapException(error);
        report(
          MintyxDeployStep.service,
          MintyxStepStatus.failed,
          mapped.message,
        );
        throw mapped;
      }

      return MintyxUpgradeResult(
        arch: target.arch,
        panelDetail: panelDetail,
        xrayDetail: xrayDetail,
        caddyDetail: caddyDetail,
      );
    } catch (error) {
      throw _mapException(error);
    } finally {
      await conn.close();
    }
  }

  Future<MintyxResetPasswordResult> resetPassword({
    required String host,
    int port = 22,
    String user = 'root',
    required MintyxSshAuth auth,
    bool disableTotp = false,
    MintyxHostKeyPrompt? onHostKeyChanged,
  }) async {
    final normalizedHost = _validateHost(host);
    final validatedPort = _validatePort(port);
    final validatedUser = _validateUser(user);

    final conn = await _connectSsh(
      host: normalizedHost,
      port: validatedPort,
      user: validatedUser,
      auth: auth,
      onHostKeyChanged: onHostKeyChanged ?? this.onHostKeyChanged,
    );
    try {
      await conn.ensureRoot();
      final info = await _discoverPanelInfo(conn);
      final out = await conn.runRoot(
        MintyxScript(
          name: 'reset-password',
          body: mintyxResetPasswordBody,
          vars: [
            ('BIN', info.binary),
            ('DATA', info.dataDir),
            ('DISABLE_TOTP', disableTotp ? '1' : '0'),
          ],
        ),
      );
      final values = out.values;
      switch (values['problem']) {
        case 'not-installed':
          throw const MintyxDeployException(
            MintyxDeployErrorCode.notDeployed,
            'This server has no Mintyx panel installed',
          );
        case 'too-old':
          throw const MintyxDeployException(
            MintyxDeployErrorCode.panelTooOld,
            'The panel installed on this server is too old to disable 2FA '
            'from reset-password; upgrade the server components first',
          );
      }
      final resetUser = values['user'] ?? '';
      final resetPw = values['password'] ?? '';
      if (resetUser.isEmpty || resetPw.isEmpty) {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'The panel program did not return the new admin password',
        );
      }
      return MintyxResetPasswordResult(
        adminUser: resetUser,
        adminPassword: resetPw,
        totpDisabled: values['totp_disabled'] == '1',
      );
    } catch (error) {
      throw _mapException(error);
    } finally {
      await conn.close();
    }
  }

  MintyxDeployResult? _partial(_MutableDeployProgress progress) =>
      progress.hasProgress || progress.adminPassword.isNotEmpty
      ? progress.toResult()
      : null;

  static String _validateHost(String rawHost) {
    final normalized = normalizeSshHost(rawHost);
    if (normalized == null || normalized.isEmpty) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Invalid server host: $rawHost',
      );
    }
    return normalized;
  }

  static int _validatePort(int port) {
    if (port < 1 || port > 65535) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Invalid SSH port: $port',
      );
    }
    return port;
  }

  static String _validateUser(String rawUser) {
    final trimmed = rawUser.trim();
    if (trimmed.isEmpty || RegExp(r'[\s\x00-\x1f\x7f]').hasMatch(trimmed)) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Invalid SSH user: $rawUser',
      );
    }
    return trimmed;
  }

  static String _validateLabel(String field, String raw) {
    final trimmed = raw.trim();
    if (trimmed.runes.length > _maxLabelRunes) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        '$field exceeds $_maxLabelRunes characters',
      );
    }
    for (final rune in trimmed.runes) {
      if (rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f)) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.invalidInput,
          '$field contains control characters',
        );
      }
    }
    return trimmed;
  }

  Future<({File file, String arch})?> _prepareLocalPanelBinary(
    String? localPath,
  ) async {
    final trimmed = localPath?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final file = File(trimmed);
    if (!await file.exists()) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Panel binary file not found: $trimmed',
      );
    }
    final RandomAccessFile raf;
    try {
      raf = await file.open();
    } on FileSystemException catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Could not read panel binary: ${error.message}',
      );
    }
    final List<int> header;
    try {
      header = await raf.read(64);
    } finally {
      await raf.close();
    }
    final inspected = inspectElfHeader(header);
    return switch (inspected.status) {
      MintyxElfInspectStatus.amd64 ||
      MintyxElfInspectStatus.arm64 => (file: file, arch: inspected.arch!),
      MintyxElfInspectStatus.unsupportedMachine => throw MintyxDeployException(
        MintyxDeployErrorCode.noPayload,
        'Panel binary is built for unsupported ELF machine '
        '${inspected.machine}; only x86_64 and arm64 are supported',
      ),
      MintyxElfInspectStatus.notElf => throw const MintyxDeployException(
        MintyxDeployErrorCode.invalidInput,
        'Selected panel binary is not a Linux ELF executable',
      ),
    };
  }

  ({List<SSHKeyPair>? identities, String? password, String? sudoPassword})
  _resolveAuth(MintyxSshAuth auth) {
    switch (auth) {
      case MintyxPasswordAuth(:final password):
        if (password.isEmpty) {
          throw const MintyxDeployException(
            MintyxDeployErrorCode.invalidInput,
            'An SSH password or private key is required',
          );
        }
        return (identities: null, password: password, sudoPassword: password);
      case MintyxKeyAuth():
        final keys = parseMintyxSshKeyAuth(auth);
        return (
          identities: keys,
          password: null,
          sudoPassword: auth.sudoPassword,
        );
    }
  }

  Future<_DeploySshConnection> _connectSsh({
    required String host,
    required int port,
    required String user,
    required MintyxSshAuth auth,
    required MintyxHostKeyPrompt? onHostKeyChanged,
  }) async {
    final resolvedAuth = _resolveAuth(auth);
    final address = mintyxKnownHostAddress(host, port);
    final known = await _knownHosts.lookup(address);

    if (known == null) {
      String? seenType;
      String? seenFp;
      PinnedHostKey? seenWireKey;
      final handle = await _dialOnce(
        host: host,
        port: port,
        user: user,
        identities: resolvedAuth.identities,
        password: resolvedAuth.password,
        hostkeyAlgorithms: null,
        onVerifyHostKey: (negotiatedType, fingerprint, wireHostKey) {
          seenType = canonicalSshKeyType(negotiatedType);
          seenFp = utf8.decode(fingerprint, allowMalformed: true);
          seenWireKey = wireHostKey;
          return true;
        },
      );
      if (seenType != null && seenFp != null) {
        await _knownHosts.remember(
          address,
          MintyxKnownHostEntry(
            keyType: seenType!,
            fingerprint: seenFp!,
            addedAt: _now().toUtc(),
            hostKey: seenWireKey?.canonical,
          ),
        );
      }
      return _DeploySshConnection(
        host: host,
        port: port,
        user: user,
        sudoPassword: resolvedAuth.sudoPassword,
        handle: handle,
      );
    }

    String? mismatchedType;
    String? mismatchedFp;
    PinnedHostKey? mismatchedWireKey;
    var hostKeyRejected = false;
    List<SSHHostkeyType>? pinnedAlgos;
    try {
      pinnedAlgos = sshHostkeyAlgorithmsFor(known.keyType);
    } on PanelSshException {
      pinnedAlgos = null;
    }

    try {
      final handle = await _dialOnce(
        host: host,
        port: port,
        user: user,
        identities: resolvedAuth.identities,
        password: resolvedAuth.password,
        hostkeyAlgorithms: pinnedAlgos,
        onVerifyHostKey: (negotiatedType, fingerprint, wireHostKey) {
          final fp = utf8.decode(fingerprint, allowMalformed: true);
          if (fp == known.fingerprint) {
            return true;
          }
          hostKeyRejected = true;
          mismatchedType = canonicalSshKeyType(negotiatedType);
          mismatchedFp = fp;
          mismatchedWireKey = wireHostKey;
          return false;
        },
      );
      return _DeploySshConnection(
        host: host,
        port: port,
        user: user,
        sudoPassword: resolvedAuth.sudoPassword,
        handle: handle,
      );
    } on _AlgorithmMismatchOnPinnedHostKey {
      final probed = await _probeUnpinnedHostKey(
        host: host,
        port: port,
        user: user,
        identities: resolvedAuth.identities,
        password: resolvedAuth.password,
      );
      hostKeyRejected = true;
      mismatchedType = probed.keyType;
      mismatchedFp = probed.fingerprint;
      mismatchedWireKey = probed.wireKey;
    } on MintyxDeployException catch (error) {
      if (!hostKeyRejected ||
          error.code != MintyxDeployErrorCode.hostKeyChanged) {
        rethrow;
      }
    }

    final newType = mismatchedType ?? 'unknown';
    final newFp = mismatchedFp ?? 'a different key type';
    if (onHostKeyChanged == null ||
        mismatchedFp == null ||
        !await onHostKeyChanged(
          host: host,
          port: port,
          keyType: newType,
          fingerprint: newFp,
          previousFingerprint: known.fingerprint,
        )) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.hostKeyChanged,
        'The host key of $address changed '
        '(remembered ${known.fingerprint}, presented $newFp)',
      );
    }

    await _knownHosts.remember(
      address,
      MintyxKnownHostEntry(
        keyType: newType,
        fingerprint: newFp,
        addedAt: _now().toUtc(),
        hostKey: mismatchedWireKey?.canonical,
      ),
    );

    List<SSHHostkeyType>? updatedAlgos;
    try {
      updatedAlgos = sshHostkeyAlgorithmsFor(newType);
    } on PanelSshException {
      updatedAlgos = null;
    }
    final reconnected = await _dialOnce(
      host: host,
      port: port,
      user: user,
      identities: resolvedAuth.identities,
      password: resolvedAuth.password,
      hostkeyAlgorithms: updatedAlgos,
      onVerifyHostKey: (_, fingerprint, _) =>
          utf8.decode(fingerprint, allowMalformed: true) == newFp,
    );
    return _DeploySshConnection(
      host: host,
      port: port,
      user: user,
      sudoPassword: resolvedAuth.sudoPassword,
      handle: reconnected,
    );
  }

  Future<({String keyType, String fingerprint, PinnedHostKey? wireKey})>
  _probeUnpinnedHostKey({
    required String host,
    required int port,
    required String user,
    required List<SSHKeyPair>? identities,
    required String? password,
  }) async {
    String? probedType;
    String? probedFp;
    PinnedHostKey? probedWire;
    try {
      final handle = await _dialOnce(
        host: host,
        port: port,
        user: user,
        identities: identities,
        password: password,
        hostkeyAlgorithms: null,
        onVerifyHostKey: (negotiatedType, fingerprint, wireHostKey) {
          probedType = canonicalSshKeyType(negotiatedType);
          probedFp = utf8.decode(fingerprint, allowMalformed: true);
          probedWire = wireHostKey;
          return false;
        },
      );
      await handle.close();
    } on MintyxDeployException catch (error) {
      if (error.code != MintyxDeployErrorCode.hostKeyChanged) {
        rethrow;
      }
    }
    if (probedType == null || probedFp == null) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.hostKeyChanged,
        'The host key of ${mintyxKnownHostAddress(host, port)} changed to an '
        'incompatible algorithm',
      );
    }
    return (keyType: probedType!, fingerprint: probedFp!, wireKey: probedWire);
  }

  Future<MintyxSshSessionHandle> _dialOnce({
    required String host,
    required int port,
    required String user,
    required List<SSHKeyPair>? identities,
    required String? password,
    required List<SSHHostkeyType>? hostkeyAlgorithms,
    required bool Function(
      String negotiatedType,
      Uint8List fingerprint,
      PinnedHostKey? wireHostKey,
    )
    onVerifyHostKey,
  }) async {
    var rejectedByCallback = false;
    try {
      if (_sshConnector case final connector?) {
        return await connector(
          host: host,
          port: port,
          user: user,
          identities: identities,
          password: password,
          hostkeyAlgorithms: hostkeyAlgorithms,
          onVerifyHostKey: (negotiatedType, fingerprint, wireHostKey) {
            final ok = onVerifyHostKey(
              negotiatedType,
              fingerprint,
              wireHostKey,
            );
            if (!ok) {
              rejectedByCallback = true;
            }
            return ok;
          },
          connectTimeout: connectTimeout,
        );
      }

      final opener =
          _socketOpener ??
          ((h, p, timeout) =>
              connectSshSocket(h, p, findProxy: _findProxy, timeout: timeout));
      final rawSocket = await opener(host, port, connectTimeout);
      final captureSocket = _KexHostKeyCaptureSocket(rawSocket);
      PinnedHostKey? matchedWireKey;
      var verifiedType = '';
      var verifiedFp = '';
      var kbdAnsweredOnce = false;
      final client = SSHClient(
        captureSocket,
        username: user,
        identities: identities,
        onPasswordRequest: password == null ? null : () => password,
        onUserInfoRequest: password == null
            ? null
            : (infoReq) {
                if (infoReq.prompts.isEmpty) {
                  return const <String>[];
                }
                if (kbdAnsweredOnce) {
                  return null;
                }
                kbdAnsweredOnce = true;
                return List<String>.filled(infoReq.prompts.length, password);
              },
        algorithms: hostkeyAlgorithms == null
            ? const SSHAlgorithms()
            : SSHAlgorithms(hostkey: hostkeyAlgorithms),
        onVerifyHostKey: (type, fingerprint) {
          matchedWireKey = captureSocket.matchVerified(type, fingerprint);
          verifiedType = type;
          verifiedFp = utf8.decode(fingerprint, allowMalformed: true);
          final ok = onVerifyHostKey(type, fingerprint, matchedWireKey);
          if (!ok) {
            rejectedByCallback = true;
          }
          return ok;
        },
        keepAliveInterval: const Duration(seconds: 20),
        handshakeTimeout: connectTimeout,
        authTimeout: connectTimeout,
      );
      try {
        await client.authenticated;
      } catch (error) {
        unawaited(client.close().catchError((Object _) {}));
        await captureSocket.close().catchError((Object _) {});
        rethrow;
      }
      return _DartMintyxSshSessionHandle(
        client: client,
        socket: captureSocket,
        verifiedHostKey: matchedWireKey,
        hostKeyType: verifiedType,
        hostKeyFingerprint: verifiedFp,
      );
    } catch (error) {
      if (hostkeyAlgorithms != null && _isNoCommonHostKeyAlgorithm(error)) {
        throw const _AlgorithmMismatchOnPinnedHostKey();
      }
      throw _classifyDialError(
        error,
        host: host,
        port: port,
        rejectedByCallback: rejectedByCallback,
      );
    }
  }

  static bool _isNoCommonHostKeyAlgorithm(Object error) {
    final text = error.toString();
    return text.contains('No matching host key algorithm') ||
        text.contains('no common algorithm for host key');
  }

  static MintyxDeployException _classifyDialError(
    Object error, {
    required String host,
    required int port,
    required bool rejectedByCallback,
  }) {
    if (error is MintyxDeployException) {
      return error;
    }
    final addr = mintyxKnownHostAddress(host, port);
    if (rejectedByCallback || error is SSHHostkeyError) {
      return MintyxDeployException(
        MintyxDeployErrorCode.hostKeyChanged,
        'The host key of $addr did not match the remembered key',
      );
    }
    if (error is SSHAuthFailError) {
      return const MintyxDeployException(
        MintyxDeployErrorCode.authFailed,
        'The server refused this user name, password, or key',
      );
    }
    if (error is SSHAuthAbortError && error.reason is SSHHostkeyError) {
      return MintyxDeployException(
        MintyxDeployErrorCode.hostKeyChanged,
        'The host key of $addr did not match the remembered key',
      );
    }
    if (error is TimeoutException) {
      return MintyxDeployException(
        MintyxDeployErrorCode.timeout,
        'Timed out connecting to $addr',
      );
    }
    return MintyxDeployException(
      MintyxDeployErrorCode.unreachable,
      'Cannot reach $addr: $error',
    );
  }

  Future<({String os, String machine, String arch})> _inspectServer(
    _DeploySshConnection conn,
  ) async {
    final out = await conn.runRoot(
      const MintyxScript(name: 'inspect', body: mintyxInspectBody),
    );
    final values = out.values;
    final os = values['os'] ?? '';
    final machine = values['arch'] ?? '';
    final systemd = values['systemd'] == '1';
    final arch = mintyxGoArch(machine);
    if (os != 'Linux') {
      throw MintyxDeployException(
        MintyxDeployErrorCode.unsupportedServer,
        'Unsupported server: it runs $os, not Linux',
      );
    }
    if (arch == null) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.unsupportedServer,
        'Unsupported server: its CPU is $machine; '
        'only x86_64 and arm64 are supported',
      );
    }
    if (!systemd) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.unsupportedServer,
        'Unsupported server: it does not use systemd',
      );
    }
    return (os: os, machine: machine, arch: arch);
  }

  String _pinnedPanelSha256For(String arch) => switch (arch) {
    'amd64' => linuxAmd64Sha256.trim().toLowerCase(),
    'arm64' => linuxArm64Sha256.trim().toLowerCase(),
    _ => '',
  };

  Future<({String detail, bool changed})> _installPanelBinary(
    _DeploySshConnection conn, {
    required String arch,
    required String destPath,
    required ({File file, String arch})? localBinary,
  }) async {
    if (localBinary != null) {
      final localSha256 = (await sha256.bind(localBinary.file.openRead()).first)
          .toString();
      final remoteHave = await conn.remoteSha256(destPath);
      if (remoteHave == localSha256) {
        return (detail: 'unchanged', changed: false);
      }
      await conn.uploadStream(
        localBinary.file.openRead(),
        dest: destPath,
        mode: '0755',
        expectedSha256: localSha256,
      );
      return (detail: 'uploaded', changed: true);
    }

    final assetName = 'mintyx-linux-$arch';
    final pinnedSha256 = _pinnedPanelSha256For(arch);
    final assetUrl = mintyxReleaseAssetUrl(
      releaseBase: releaseBase,
      releaseTag: releaseTag,
      assetName: assetName,
    );
    final sumsUrl = mintyxReleaseAssetUrl(
      releaseBase: releaseBase,
      releaseTag: releaseTag,
      assetName: 'SHA256SUMS.txt',
    );

    try {
      final out = await conn.runRoot(
        MintyxScript(
          name: 'panel-download',
          body: mintyxPanelDownloadBody,
          vars: [
            ('DEST', destPath),
            ('ASSET', assetName),
            ('ASSET_URL', assetUrl),
            ('SUMS_URL', sumsUrl),
            ('PINNED', pinnedSha256),
          ],
        ),
      );
      final state = out.values['panel'] ?? 'downloaded';
      return (detail: state, changed: state != 'unchanged');
    } on _RemoteExitException catch (remoteErr) {
      final problem = remoteErr.output.values['problem'] ?? '';
      if (problem == 'not-runnable') {
        throw MintyxDeployException(
          MintyxDeployErrorCode.unsupportedServer,
          'Downloaded Mintyx panel binary does not run on this server: '
          '$remoteErr',
        );
      }
      return _fallbackClientPanelUpload(
        conn,
        assetName: assetName,
        assetUrl: assetUrl,
        sumsUrl: sumsUrl,
        pinnedSha256: pinnedSha256,
        destPath: destPath,
        remoteFailure: remoteErr,
      );
    }
  }

  Future<({String detail, bool changed})> _fallbackClientPanelUpload(
    _DeploySshConnection conn, {
    required String assetName,
    required String assetUrl,
    required String sumsUrl,
    required String pinnedSha256,
    required String destPath,
    required Object remoteFailure,
  }) async {
    final ownedDio = _downloadDio == null ? _buildProxyDio(_findProxy) : null;
    final dio = _downloadDio ?? ownedDio!;
    try {
      var expectedSha256 = pinnedSha256;
      if (expectedSha256.isEmpty) {
        final String sumsText;
        try {
          final resp = await dio.get<String>(
            sumsUrl,
            options: Options(responseType: ResponseType.plain),
          );
          sumsText = resp.data ?? '';
        } catch (error) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.noPayload,
            'Server could not download $assetName ($remoteFailure) and client '
            'could not fetch release checksums: $error',
          );
        }
        final parsed = parseSha256SumsForAsset(sumsText, assetName);
        if (parsed == null) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.noPayload,
            'Release SHA256SUMS.txt holds no checksum for $assetName',
          );
        }
        expectedSha256 = parsed;
      }

      final remoteHave = await conn.remoteSha256(destPath);
      if (remoteHave == expectedSha256) {
        return (detail: 'unchanged', changed: false);
      }

      final Uint8List bytes;
      try {
        final resp = await dio.get<List<int>>(
          assetUrl,
          options: Options(responseType: ResponseType.bytes),
        );
        final data = resp.data;
        if (data == null || data.isEmpty) {
          throw const FormatException('Empty binary download');
        }
        bytes = data is Uint8List ? data : Uint8List.fromList(data);
      } catch (error) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.noPayload,
          'Server could not download $assetName ($remoteFailure) and client '
          'download failed: $error',
        );
      }

      final actualSha256 = sha256.convert(bytes).toString();
      if (actualSha256 != expectedSha256) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.uploadCorrupt,
          'Downloaded $assetName digest $actualSha256 did not match '
          'expected $expectedSha256',
        );
      }

      await conn.uploadStream(
        Stream<List<int>>.value(bytes),
        dest: destPath,
        mode: '0755',
        expectedSha256: expectedSha256,
      );
      return (detail: 'uploaded', changed: true);
    } finally {
      ownedDio?.close(force: true);
    }
  }

  Future<({String xray, String geo})> _installXray(
    _DeploySshConnection conn, {
    required String arch,
    required bool updateGeo,
  }) async {
    final asset = mintyxXrayAssets[arch];
    if (asset == null) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.noPayload,
        'No Xray release asset configured for $arch',
      );
    }
    try {
      final out = await conn.runRoot(
        MintyxScript(
          name: 'xray-install',
          body: mintyxXrayInstallBody,
          vars: [
            ('DIR', mintyxXrayDir),
            ('VERSION', mintyxXrayVersion),
            ('BASE', mintyxXrayReleaseBase),
            ('ASSET', asset.name),
            ('PINNED', asset.sha256),
            ('UPDATE_GEO', updateGeo ? '1' : '0'),
          ],
        ),
      );
      final values = out.values;
      return (
        xray: values['xray'] ?? 'installed',
        geo: values['geo'] ?? 'kept',
      );
    } on _RemoteExitException catch (error) {
      final problem = error.output.values['problem'];
      final message = switch (problem) {
        'no-downloader' =>
          'The server has neither curl nor wget and none could be installed: '
              '$error',
        'download' => 'The server could not download Xray from GitHub: $error',
        'digest' =>
          'The Xray download does not match its published checksum: $error',
        'unpack' => 'The server could not unpack the Xray archive: $error',
        'not-runnable' =>
          'Xray was installed but does not run on this server: $error',
        _ => '$error',
      };
      throw MintyxDeployException(
        problem == 'digest'
            ? MintyxDeployErrorCode.uploadCorrupt
            : MintyxDeployErrorCode.unknown,
        message,
      );
    }
  }

  Future<({String detail, bool replaced})> _installCaddy(
    _DeploySshConnection conn, {
    required String arch,
  }) async {
    final asset = mintyxCaddyAssets[arch];
    if (asset == null) {
      return (detail: 'no Caddy for Naive lines on $arch', replaced: false);
    }
    try {
      final out = await conn.runRoot(
        MintyxScript(
          name: 'caddy-install',
          body: mintyxCaddyInstallBody,
          vars: [
            ('DIR', mintyxXrayDir),
            ('BASE', mintyxCaddyReleaseBase),
            ('TAG', mintyxCaddyNaiveTag),
            ('ASSET', asset.name),
            ('PINNED', asset.sha256),
          ],
        ),
      );
      final state = out.values['caddy'] ?? 'installed';
      return (
        detail: 'Caddy $mintyxCaddyNaiveVersion $state',
        replaced: state == 'updated',
      );
    } on _RemoteExitException catch (error) {
      final problem = switch (error.output.values['problem']) {
        'no-downloader' =>
          'the server has neither curl nor wget and none could be installed',
        'download' => 'the server could not download Caddy from GitHub',
        'digest' => 'the Caddy download does not match its pinned checksum',
        'not-runnable' => 'Caddy does not run on this server',
        _ => '$error',
      };
      return (detail: 'Naive lines unavailable: $problem', replaced: false);
    }
  }

  Future<bool> _waitForPanelSession(
    _DeploySshConnection conn,
    _DeployPanelHttpClient panelHttp,
  ) async {
    final deadline = DateTime.now().add(panelWaitTimeout);
    Object? lastError;
    while (true) {
      try {
        final data = await panelHttp.requestJson('GET', '/api/session');
        if (data is Map) {
          return data['needsSetup'] == true;
        }
        return false;
      } catch (error) {
        lastError = error;
      }
      if (DateTime.now().isAfter(deadline)) {
        var detail = '$lastError';
        try {
          final logOut = await conn.runRoot(
            const MintyxScript(name: 'service-log', body: mintyxServiceLogBody),
          );
          final tail = logOut.lastStdoutLines();
          if (tail.isNotEmpty) {
            detail = '$detail\n$tail';
          }
        } catch (_) {
          // Journal tail is supplemental.
        }
        throw MintyxDeployException(
          MintyxDeployErrorCode.panelNotAnswering,
          'The panel was started but does not answer: $detail',
        );
      }
      await Future<void>.delayed(panelPollInterval);
    }
  }

  Future<String> _readSetupKey(_DeploySshConnection conn) async {
    final out = await conn.runRoot(
      const MintyxScript(
        name: 'setup-key',
        body: mintyxSetupKeyBody,
        vars: [('DATA', mintyxDataDir)],
      ),
    );
    final key = (out.values['key'] ?? '').trim();
    if (key.isEmpty) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'The panel keeps no setup key in /var/lib/mintyx/setup-key; '
        'restart mintyx.service and try again',
      );
    }
    return key;
  }

  static String _generateAdminPassword() {
    final random = Random.secure();
    final bytes = Uint8List.fromList([
      for (var i = 0; i < 18; i++) random.nextInt(256),
    ]);
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  Future<String> _createFirstLineAndVisitor(
    _DeployPanelHttpClient panelHttp, {
    required _MutableDeployProgress progress,
    required String region,
    required String domain,
    required String visitorName,
  }) async {
    final linesData = await panelHttp.requestJson('GET', '/api/lines');
    final rawLines = linesData is Map ? linesData['lines'] : null;
    final lineItems = rawLines is List ? rawLines : const <Object?>[];

    var hasReality = false;
    final enabledReality = <({int id, String name, int port})>[];
    for (final item in lineItems) {
      if (item is! Map) {
        continue;
      }
      if (item['protocol'] != 'vless-reality') {
        continue;
      }
      hasReality = true;
      if (item['enabled'] == true) {
        final id = item['id'];
        final port = item['port'];
        if (id is int && port is int) {
          enabledReality.add((
            id: id,
            name: '${item['name'] ?? ''}',
            port: port,
          ));
        }
      }
    }

    if (enabledReality.isEmpty) {
      if (hasReality) {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'All existing REALITY lines are disabled; '
          'enable one in the panel before retrying',
        );
      }
      final created = await _draftAndCreateRealityLine(
        panelHttp,
        region: region,
      );
      enabledReality.add(created);
    }

    if (domain.isNotEmpty) {
      try {
        await _addDomainLines(panelHttp, domain: domain, progress: progress);
        progress.domainLines = domain;
      } catch (error) {
        progress.domainError = _mapException(error).message;
      }
    }

    final clientsData = await panelHttp.requestJson('GET', '/api/clients');
    final rawClients = clientsData is Map ? clientsData['clients'] : null;
    final clientItems = rawClients is List ? rawClients : const <Object?>[];

    int? clientId;
    for (final item in clientItems) {
      if (item is! Map) {
        continue;
      }
      final id = item['id'];
      final itemName = '${item['name'] ?? ''}';
      if (id is int &&
          (visitorName.isEmpty || itemName == visitorName) &&
          (clientId == null || id < clientId)) {
        clientId = id;
        if (visitorName.isNotEmpty) {
          break;
        }
      }
    }

    final effectiveVisitorName = visitorName.isEmpty ? 'Device 1' : visitorName;
    if (clientId == null) {
      final createdClient = await panelHttp.requestJson(
        'POST',
        '/api/clients',
        body: {
          'name': effectiveVisitorName,
          'quotaBytes': 0,
          'expiresAt': null,
        },
      );
      final createdId = createdClient is Map ? createdClient['id'] : null;
      if (createdId is! int) {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'Panel did not return an id for the created visitor',
        );
      }
      clientId = createdId;
    }

    final shareData = await panelHttp.requestJson(
      'GET',
      '/api/clients/$clientId/share',
    );
    final rawLinks = shareData is Map ? shareData['links'] : null;
    final linkItems = rawLinks is List ? rawLinks : const <Object?>[];
    final vlessByLineId = <int, String>{};
    for (final item in linkItems) {
      if (item is! Map) {
        continue;
      }
      final lineId = item['lineId'];
      final uri = '${item['uri'] ?? ''}'.trim();
      if (lineId is int && uri.startsWith('vless://')) {
        vlessByLineId[lineId] = uri;
      }
    }

    for (final line in enabledReality) {
      final link = vlessByLineId[line.id];
      if (link != null && link.isNotEmpty) {
        progress
          ..lineName = line.name
          ..port = line.port
          ..shareLink = link;
        if (progress.domainLines.isNotEmpty) {
          return 'port ${line.port}, ${progress.domainLines}';
        }
        return 'port ${line.port}';
      }
    }
    throw const MintyxDeployException(
      MintyxDeployErrorCode.panelError,
      'The selected visitor has no share link for an enabled REALITY line',
    );
  }

  Future<({int id, String name, int port})> _draftAndCreateRealityLine(
    _DeployPanelHttpClient panelHttp, {
    required String region,
  }) async {
    final draft = await panelHttp.requestJson(
      'POST',
      '/api/lines/draft',
      body: {
        'protocol': 'vless-reality',
        if (region.isNotEmpty) 'region': region,
      },
      receiveTimeout: const Duration(seconds: 90),
    );
    if (draft is! Map) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel returned invalid REALITY line draft',
      );
    }
    final reality = draft['reality'];
    final serverName = reality is Map ? '${reality['serverName'] ?? ''}' : '';
    if (serverName.trim().isEmpty) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.noCoverSite,
        'The panel found no reachable cover site for REALITY',
      );
    }
    final created = await panelHttp.requestJson(
      'POST',
      '/api/lines',
      body: draft,
      receiveTimeout: const Duration(seconds: 90),
    );
    if (created is! Map) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel returned invalid REALITY line response',
      );
    }
    final id = created['id'];
    final port = created['port'];
    if (id is! int || port is! int) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel returned invalid REALITY line response',
      );
    }
    return (id: id, name: '${created['name'] ?? ''}', port: port);
  }

  Future<void> _addDomainLines(
    _DeployPanelHttpClient panelHttp, {
    required String domain,
    required _MutableDeployProgress progress,
  }) async {
    final linesData = await panelHttp.requestJson('GET', '/api/lines');
    final rawLines = linesData is Map ? linesData['lines'] : null;
    final lineItems = rawLines is List ? rawLines : const <Object?>[];

    int? naivePort;
    int? hysteria2Port;
    for (final item in lineItems) {
      if (item is! Map) {
        continue;
      }
      final port = item['port'];
      if (port is! int || port <= 0) {
        continue;
      }
      final naive = item['naive'];
      if (naive is Map && '${naive['domain'] ?? ''}'.toLowerCase() == domain) {
        naivePort = port;
      }
      final hy2 = item['hysteria2'];
      if (hy2 is Map && '${hy2['domain'] ?? ''}'.toLowerCase() == domain) {
        hysteria2Port = port;
      }
    }

    for (final protocol in const ['naive', 'hysteria2']) {
      final existingPort = protocol == 'naive' ? naivePort : hysteria2Port;
      if (existingPort != null) {
        continue;
      }
      final draftRaw = await panelHttp.requestJson(
        'POST',
        '/api/lines/draft',
        body: {'protocol': protocol},
      );
      if (draftRaw is! Map) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'Panel returned invalid $protocol draft',
        );
      }
      final draft = Map<String, Object?>.from(draftRaw);
      final blockRaw = draft[protocol];
      if (blockRaw is! Map) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'Panel $protocol draft holds no $protocol parameters',
        );
      }
      final block = Map<String, Object?>.from(blockRaw);
      block['domain'] = domain;
      block['autoCert'] = true;
      draft[protocol] = block;
      if (protocol == 'hysteria2') {
        draft['host'] = domain;
      }
      final created = await panelHttp.requestJson(
        'POST',
        '/api/lines',
        body: draft,
        receiveTimeout: certWaitTimeout,
      );
      final createdPort = created is Map ? created['port'] : null;
      if (createdPort is! int) {
        throw MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'Panel did not return a port for the created $protocol line',
        );
      }
      if (protocol == 'naive') {
        naivePort = createdPort;
      } else {
        hysteria2Port = createdPort;
      }
    }

    progress
      ..naivePort = naivePort
      ..hysteria2Port = hysteria2Port;
  }

  Future<MintyxDiscoveredPanelInfo> _discoverPanelInfo(
    _DeploySshConnection conn,
  ) async {
    final out = await conn.runRoot(
      const MintyxScript(
        name: 'panel-info',
        body: mintyxPanelInfoBody,
        vars: [
          ('BIN', mintyxPanelBinaryPath),
          ('DATA', mintyxDataDir),
          ('UNIT_PATH', mintyxUnitPath),
          ('PROC', '/proc'),
        ],
      ),
    );
    final values = out.values;
    try {
      return parseMintyxPanelInfo(
        execLine: values['exec'] ?? '',
        cmdline: values['cmdline'] ?? '',
      );
    } on FormatException catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        error.message,
      );
    }
  }

  Future<({int id, String name, String token})> _createPanelToken(
    _DeploySshConnection conn,
    MintyxDiscoveredPanelInfo info, {
    required String name,
    required String scope,
  }) async {
    final out = await conn.runRoot(
      MintyxScript(
        name: 'token-create',
        body: mintyxTokenCreateBody,
        vars: [
          ('BIN', info.binary),
          ('DATA', info.dataDir),
          ('NAME', name),
          ('SCOPE', scope),
        ],
      ),
    );
    final values = out.values;
    switch (values['problem']) {
      case 'not-installed' || 'not-deployed':
        throw const MintyxDeployException(
          MintyxDeployErrorCode.notDeployed,
          'This server has no Mintyx panel set up yet',
        );
      case 'too-old':
        throw const MintyxDeployException(
          MintyxDeployErrorCode.panelTooOld,
          'The panel installed on this server is too old to create API tokens '
          'from the command line',
        );
      case 'too-many-tokens':
        throw const MintyxDeployException(
          MintyxDeployErrorCode.tooManyTokens,
          'The panel already has 50 API tokens; revoke an unused token first',
        );
    }
    final rawJson = (values['token_json'] ?? '').trim();
    if (rawJson.isEmpty) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel token command returned no token',
      );
    }
    final Object? decoded;
    try {
      decoded = json.decode(rawJson);
    } on FormatException catch (error) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Could not parse panel token output: ${error.message}',
      );
    }
    if (decoded is! Map) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel token output is not a JSON object',
      );
    }
    final id = decoded['id'];
    final tokName = '${decoded['name'] ?? ''}'.trim();
    final tokSecret = '${decoded['token'] ?? ''}'.trim();
    if (id is! int || tokName.isEmpty || !isPanelToken(tokSecret)) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Panel returned an invalid API token',
      );
    }
    return (id: id, name: tokName, token: tokSecret);
  }

  Future<bool> _ensureLinkSshdForwarding(_DeploySshConnection conn) async {
    final out = await conn.runRoot(
      const MintyxScript(
        name: 'myntra-link-sshd',
        body: mintyxLinkSshdBody,
        vars: [
          ('USER', mintyxLinkUser),
          ('DROPIN', mintyxLinkSshdDropIn),
          ('SSHD_CONFIG', mintyxSshdConfigPath),
        ],
      ),
    );
    return switch (out.values['result']) {
      'already-allowed' || 'unknown' => false,
      'applied' => true,
      'no-include' => throw const MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'Global TCP forwarding is off and /etc/ssh/sshd_config does not '
        'include /etc/ssh/sshd_config.d/',
      ),
      'invalid' => throw MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'sshd rejected the Match User drop-in: ${out.lastStderrLines(3)}',
      ),
      'leaked' => throw const MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'A Match User drop-in would change forwarding settings for other '
        'accounts; sshd was left unchanged',
      ),
      'still-off' => throw const MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'Another sshd configuration keeps TCP forwarding disabled for '
        '$mintyxLinkUser',
      ),
      'reload-failed' => throw const MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'sshd could not be reloaded after adding the drop-in',
      ),
      final other => throw MintyxDeployException(
        MintyxDeployErrorCode.sshdForwardingDisabled,
        'Unexpected sshd forwarding check result: ${other ?? out.stdout.trim()}',
      ),
    };
  }

  static Future<
    ({
      OpenSSHEd25519KeyPair pair,
      String privateKeyPem,
      String publicKeyAuthorized,
    })
  >
  _generateLinkEd25519KeyPair() async {
    final algorithm = Ed25519();
    final generated = await algorithm.newKeyPair();
    final seed = Uint8List.fromList(await generated.extractPrivateKeyBytes());
    final pub = Uint8List.fromList((await generated.extractPublicKey()).bytes);
    final pair = OpenSSHEd25519KeyPair(
      pub,
      Uint8List.fromList([...seed, ...pub]),
      '',
    );
    final blob = pair.toPublicKey().encode();
    return (
      pair: pair,
      privateKeyPem: pair.toPem(),
      publicKeyAuthorized: 'ssh-ed25519 ${base64.encode(blob)}',
    );
  }

  static String _newPairingId() {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  Future<MintyxRepairResult> _pairServerWithMyntra(
    _DeploySshConnection conn, {
    required String displayName,
    required bool skipVisitor,
    required String? previousTokenSha256,
    required String? previousPublicKey,
    required PairingHandler pairHandler,
  }) async {
    final pinnedHostKey = await conn.resolvePinnedHostKey();
    final info = await _discoverPanelInfo(conn);
    if (info.hasTls) {
      throw const MintyxDeployException(
        MintyxDeployErrorCode.panelServesTls,
        'The panel serves HTTPS itself (-tls-cert), which pairing through '
        'the SSH tunnel does not support',
      );
    }
    final panelAddress = PanelAddress.tryParse(info.listenAddr);
    if (panelAddress == null) {
      throw MintyxDeployException(
        MintyxDeployErrorCode.panelError,
        'Invalid panel listen address: ${info.listenAddr}',
      );
    }

    final currentTime = _now().toUtc();
    final generatedKey = await _generateLinkEd25519KeyPair();
    final authLine = formatMintyxAuthorizedKeyLine(
      panelAddr: panelAddress.hostHeader,
      publicKeyAuthorized: generatedKey.publicKeyAuthorized,
      displayName: displayName,
      now: currentTime,
    );

    final createdToken = await _createPanelToken(
      conn,
      info,
      name: mintyxDefaultMyntraClientName,
      scope: 'write',
    );

    Future<void> undoProvisioned() async {
      try {
        await conn.runRoot(
          MintyxScript(
            name: 'myntra-link-remove-key',
            body: mintyxLinkRemoveKeyBody,
            vars: mintyxLinkKeyVars('PUBKEY', generatedKey.publicKeyAuthorized),
          ),
        );
      } catch (_) {
        // Best-effort rollback of newly added key.
      }
      try {
        await conn.runRoot(
          MintyxScript(
            name: 'token-revoke',
            body: mintyxTokenRevokeBody,
            vars: [
              ('BIN', info.binary),
              ('DATA', info.dataDir),
              ('ID', '${createdToken.id}'),
            ],
          ),
        );
      } catch (_) {
        // Best-effort rollback of newly created token.
      }
    }

    final List<String> links;
    try {
      await conn.runRoot(
        MintyxScript(
          name: 'myntra-link-user',
          body: mintyxLinkUserBody,
          vars: mintyxLinkKeyVars('KEY', authLine),
        ),
      );
      final sshdReloaded = await _ensureLinkSshdForwarding(conn);
      links = await _verifyLinkAndFetchLinks(
        host: conn.host,
        port: conn.port,
        pinnedHostKey: pinnedHostKey,
        linkKeyPair: generatedKey.pair,
        panelAddress: panelAddress,
        token: createdToken.token,
        visitorName: skipVisitor ? '' : mintyxDefaultMyntraClientName,
        reloadRetriable: sshdReloaded,
      );
    } catch (error) {
      await undoProvisioned();
      rethrow;
    }

    final pairingReq = PairingRequest(
      id: _newPairingId(),
      createdAt: currentTime,
      name: displayName,
      sshHost: conn.host,
      sshPort: conn.port,
      sshUser: mintyxLinkUser,
      sshHostKey: pinnedHostKey.canonical,
      sshPrivateKey: generatedKey.privateKeyPem,
      panelAddress: panelAddress.hostHeader,
      panelToken: createdToken.token,
      links: links,
    );

    final PairingSuccess pairSuccess;
    try {
      pairSuccess = await pairHandler(pairingReq);
    } catch (error) {
      await undoProvisioned();
      if (error is MintyxDeployException) {
        rethrow;
      }
      final classified = classifyPairingFailure(error);
      throw MintyxDeployException(
        MintyxDeployErrorCode.pairingFailed,
        'Pairing failed (${classified.code.name}): ${classified.message}',
      );
    }

    var previousKeyRemoved = false;
    final oldPubKey = previousPublicKey?.trim() ?? '';
    if (oldPubKey.isNotEmpty && oldPubKey != generatedKey.publicKeyAuthorized) {
      try {
        final removed = await conn.runRoot(
          MintyxScript(
            name: 'myntra-link-remove-key',
            body: mintyxLinkRemoveKeyBody,
            vars: mintyxLinkKeyVars('PUBKEY', oldPubKey),
          ),
        );
        final keyAnswer = removed.values['key'];
        previousKeyRemoved = keyAnswer == 'removed' || keyAnswer == 'absent';
      } catch (_) {
        previousKeyRemoved = false;
      }
    }

    var previousTokenRevoked = false;
    final oldSha = previousTokenSha256?.trim().toLowerCase() ?? '';
    final newSha = sha256.convert(utf8.encode(createdToken.token)).toString();
    if (oldSha.isNotEmpty && oldSha != newSha) {
      try {
        final revoked = await conn.runRoot(
          MintyxScript(
            name: 'token-revoke-hash',
            body: mintyxTokenRevokeHashBody,
            vars: [
              ('BIN', info.binary),
              ('DATA', info.dataDir),
              ('SHA256', oldSha),
            ],
          ),
        );
        final answer = revoked.values['revoked'];
        previousTokenRevoked = answer == 'yes' || answer == 'gone';
      } catch (_) {
        previousTokenRevoked = false;
      }
    }

    return MintyxRepairResult(
      serverId: pairSuccess.serverId,
      importedLinks: pairSuccess.importedLinks,
      panelAddress: panelAddress.hostHeader,
      previousTokenRevoked: previousTokenRevoked,
      previousKeyRemoved: previousKeyRemoved,
    );
  }

  Future<List<String>> _verifyLinkAndFetchLinks({
    required String host,
    required int port,
    required PinnedHostKey pinnedHostKey,
    required OpenSSHEd25519KeyPair linkKeyPair,
    required PanelAddress panelAddress,
    required String token,
    required String visitorName,
    required bool reloadRetriable,
  }) async {
    Future<MintyxSshSessionHandle> dialLink() => _dialOnce(
      host: host,
      port: port,
      user: mintyxLinkUser,
      identities: [linkKeyPair],
      password: null,
      hostkeyAlgorithms: sshHostkeyAlgorithmsFor(pinnedHostKey.type),
      onVerifyHostKey: (negotiatedType, fingerprint, _) =>
          pinnedHostKey.verifyFingerprint(negotiatedType, fingerprint),
    );

    MintyxSshSessionHandle? linkHandle;
    final start = DateTime.now();
    while (true) {
      try {
        linkHandle = await dialLink();
        break;
      } on MintyxDeployException catch (error) {
        final canRetry =
            reloadRetriable &&
            error.code == MintyxDeployErrorCode.unreachable &&
            DateTime.now().difference(start) < _reloadRetryWindow;
        if (!canRetry) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.linkVerifyFailed,
            'Verification of $mintyxLinkUser failed: cannot log in '
            '(${error.message})',
          );
        }
        await Future<void>.delayed(_reloadRetryStep);
      }
    }

    try {
      final linkPanel = _DeployPanelHttpClient(
        panelAddress: panelAddress,
        serverHost: host,
        channelOpener: linkHandle.forwardLocal,
        bearerToken: token,
      );
      try {
        final Object? statusPayload;
        try {
          statusPayload = await linkPanel.requestJson('GET', '/api/status');
        } catch (error) {
          throw MintyxDeployException(
            MintyxDeployErrorCode.linkVerifyFailed,
            'Verification of $mintyxLinkUser failed: cannot reach panel '
            'through restricted SSH tunnel ($error)',
          );
        }
        if (statusPayload is! Map) {
          throw const MintyxDeployException(
            MintyxDeployErrorCode.linkVerifyFailed,
            'Verification of $mintyxLinkUser failed: '
            'panel /api/status did not return a JSON object',
          );
        }

        var shellAllowed = false;
        try {
          final execOut = await linkHandle.execute('true');
          if (execOut.exitCode == 0) {
            shellAllowed = true;
          }
        } catch (_) {
          // Expected when sshd rejects session/exec on a nologin/restricted user.
        }
        if (shellAllowed) {
          throw const MintyxDeployException(
            MintyxDeployErrorCode.linkVerifyFailed,
            'Verification of $mintyxLinkUser failed: '
            'restricted account was able to execute a shell command',
          );
        }

        if (visitorName.isEmpty) {
          return const <String>[];
        }
        return await _fetchMyntraShareLinks(linkPanel, visitorName);
      } finally {
        linkPanel.close();
      }
    } finally {
      await linkHandle.close();
    }
  }

  static Future<List<String>> _fetchMyntraShareLinks(
    _DeployPanelHttpClient linkPanel,
    String visitorName,
  ) async {
    final clientsData = await linkPanel.requestJson('GET', '/api/clients');
    final rawClients = clientsData is Map ? clientsData['clients'] : null;
    final clientItems = rawClients is List ? rawClients : const <Object?>[];

    int? clientId;
    for (final item in clientItems) {
      if (item is Map && item['name'] == visitorName && item['id'] is int) {
        clientId = item['id'] as int;
        break;
      }
    }
    if (clientId == null) {
      final created = await linkPanel.requestJson(
        'POST',
        '/api/clients',
        body: {'name': visitorName, 'quotaBytes': 0, 'expiresAt': null},
      );
      final id = created is Map ? created['id'] : null;
      if (id is! int) {
        throw const MintyxDeployException(
          MintyxDeployErrorCode.panelError,
          'Panel did not return an id for visitor',
        );
      }
      clientId = id;
    }

    final shareData = await linkPanel.requestJson(
      'GET',
      '/api/clients/$clientId/share',
    );
    final rawLinks = shareData is Map ? shareData['links'] : null;
    final linkItems = rawLinks is List ? rawLinks : const <Object?>[];
    final result = <String>[];
    for (final item in linkItems) {
      if (item is Map) {
        final uri = '${item['uri'] ?? ''}'.trim();
        if (uri.isNotEmpty) {
          result.add(uri);
        }
      }
    }
    return result;
  }

  static MintyxDeployException _mapException(
    Object error, {
    MintyxDeployResult? partialResult,
  }) {
    if (error is MintyxDeployException) {
      return error.withPartialResult(partialResult);
    }
    if (error is TimeoutException) {
      return MintyxDeployException(
        MintyxDeployErrorCode.timeout,
        error.message ?? 'Operation timed out',
        partialResult: partialResult,
      );
    }
    if (error is _RemoteExitException) {
      return MintyxDeployException(
        MintyxDeployErrorCode.unknown,
        error.toString(),
        partialResult: partialResult,
      );
    }
    return MintyxDeployException(
      MintyxDeployErrorCode.unknown,
      '$error',
      partialResult: partialResult,
    );
  }
}

class _AlgorithmMismatchOnPinnedHostKey implements Exception {
  const _AlgorithmMismatchOnPinnedHostKey();
}
