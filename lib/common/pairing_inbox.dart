import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/concord_edition.dart';
import 'package:fl_clash/common/diagnostics.dart';
import 'package:fl_clash/common/panel.dart';
import 'package:fl_clash/common/panel_client.dart';
import 'package:fl_clash/common/panel_ssh.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/secret_store.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:path/path.dart' as p;

const pairingContractVersion = 1;
const pairingMaxFileBytes = 64 * 1024;
const pairingMaxPastAge = Duration(minutes: 10);
const pairingMaxFutureSkew = Duration(minutes: 5);

enum PairingErrorCode {
  invalid,
  expired,
  unsupported,
  ssh,
  panel,
  store,
  import,
}

class PairingInboxException implements Exception {
  const PairingInboxException(this.code, this.message);

  final PairingErrorCode code;
  final String message;

  @override
  String toString() => 'PairingInboxException(${code.name})';
}

class PairingRequest {
  const PairingRequest({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.sshHost,
    required this.sshPort,
    required this.sshUser,
    required this.sshHostKey,
    required this.sshPrivateKey,
    required this.panelAddress,
    required this.panelToken,
    required this.links,
  });

  final String id;
  final DateTime createdAt;
  final String name;
  final String sshHost;
  final int sshPort;
  final String sshUser;
  final String sshHostKey;
  final String sshPrivateKey;
  final String panelAddress;
  final String panelToken;
  final List<String> links;

  /// Whether [name] only repeats the SSH host, as the deployer names a server
  /// it was given no name for.
  bool get namedAfterHost {
    final host = normalizeSshHost(sshHost);
    return host != null && normalizeSshHost(name) == host;
  }

  @override
  String toString() => 'PairingRequest($id, $name, $sshHost:$sshPort)';
}

typedef PairingSuccess = ({String serverId, int importedLinks});

typedef PairingHandler =
    Future<PairingSuccess> Function(PairingRequest request);

final _requestFileName = RegExp(r'^([0-9a-f]{32})\.json$');
final _hexId = RegExp(r'^[0-9a-f]{32}$');
final _leftoverFileName = RegExp(
  r'^[0-9a-f]{32}\.(?:json\.tmp|result\.json(?:\.tmp)?)$',
);
const _leftoverAge = Duration(minutes: 10);
final _rfc3339 = RegExp(
  r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})$',
);
final _invalidUserChars = RegExp(r'[\s\x00-\x1f\x7f]');

Directory? defaultPairingInboxDir({
  Map<String, String>? environment,
  bool? isWindows,
  bool? isMacOS,
  bool? isConcord,
}) {
  final env = environment ?? Platform.environment;
  final win = isWindows ?? system.isWindows;
  final mac = isMacOS ?? system.isMacOS;
  final folder = pairingInboxAppFolder(isConcord: isConcord);
  if (win) {
    final base = env['LOCALAPPDATA'];
    if (base == null || base.isEmpty) {
      return null;
    }
    return Directory(p.join(base, folder, 'pairing'));
  }
  if (mac) {
    final home = env['HOME'];
    if (home == null || home.isEmpty) {
      return null;
    }
    return Directory(
      p.join(home, 'Library', 'Application Support', folder, 'pairing'),
    );
  }
  return null;
}

PairingRequest parsePairingRequest(
  List<int> bytes, {
  required String expectedId,
  DateTime? now,
}) {
  if (bytes.length > pairingMaxFileBytes) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Pairing request exceeds 64 KiB',
    );
  }
  final Object? decoded;
  try {
    decoded = json.decode(utf8.decode(bytes));
  } on FormatException {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Pairing request is not valid UTF-8 JSON',
    );
  }
  if (decoded is! Map<String, Object?>) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Pairing request must be a JSON object',
    );
  }
  final version = decoded['version'];
  if (version is! int) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Missing or invalid version',
    );
  }
  if (version != pairingContractVersion) {
    throw PairingInboxException(
      PairingErrorCode.unsupported,
      'Unsupported pairing version: $version',
    );
  }
  final id = decoded['id'];
  if (id is! String || !_hexId.hasMatch(id) || id != expectedId) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Pairing id does not match file name',
    );
  }
  final rawCreatedAt = decoded['createdAt'];
  if (rawCreatedAt is! String || !_rfc3339.hasMatch(rawCreatedAt)) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Missing or malformed createdAt timestamp',
    );
  }
  final createdAt = DateTime.tryParse(rawCreatedAt)?.toUtc();
  if (createdAt == null) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Malformed createdAt timestamp',
    );
  }
  final current = (now ?? DateTime.now()).toUtc();
  final age = current.difference(createdAt);
  if (age > pairingMaxPastAge || age < -pairingMaxFutureSkew) {
    throw const PairingInboxException(
      PairingErrorCode.expired,
      'Pairing request is outside the allowed time window',
    );
  }
  final rawName = decoded['name'];
  if (rawName != null && rawName is! String) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Server name must be a string',
    );
  }
  final ssh = decoded['ssh'];
  if (ssh is! Map<String, Object?>) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Missing ssh section',
    );
  }
  final rawHost = ssh['host'];
  final host = rawHost is String ? normalizeSshHost(rawHost) : null;
  if (host == null) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid ssh.host',
    );
  }
  final port = ssh['port'];
  if (port is! int || port < 1 || port > 65535) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid ssh.port',
    );
  }
  final rawUser = ssh['user'];
  if (rawUser is! String ||
      rawUser.isEmpty ||
      _invalidUserChars.hasMatch(rawUser)) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid ssh.user',
    );
  }
  final rawHostKey = ssh['hostKey'];
  final hostKey = rawHostKey is String
      ? PinnedHostKey.tryParse(rawHostKey)
      : null;
  if (hostKey == null) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid ssh.hostKey',
    );
  }
  final rawPrivateKey = ssh['privateKey'];
  if (rawPrivateKey is! String) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Missing ssh.privateKey',
    );
  }
  try {
    parsePanelSshPrivateKey(rawPrivateKey);
  } on PanelSshException {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid OpenSSH ed25519 private key',
    );
  }
  final panel = decoded['panel'];
  if (panel is! Map<String, Object?>) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Missing panel section',
    );
  }
  final rawAddress = panel['address'];
  final address = rawAddress is String
      ? PanelAddress.tryParse(rawAddress)
      : null;
  if (address == null) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid panel.address',
    );
  }
  final rawToken = panel['token'];
  final token = rawToken is String ? rawToken.trim() : '';
  if (!isPanelToken(token)) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'Invalid panel.token',
    );
  }
  final rawLinks = decoded['links'];
  if (rawLinks is! List<Object?>) {
    throw const PairingInboxException(
      PairingErrorCode.invalid,
      'links must be a JSON array',
    );
  }
  final links = <String>[];
  for (final item in rawLinks) {
    if (item is! String || item.trim().isEmpty) {
      throw const PairingInboxException(
        PairingErrorCode.invalid,
        'Each entry in links must be a non-empty string',
      );
    }
    links.add(item.trim());
  }
  final trimmedName = (rawName as String? ?? '').trim();
  return PairingRequest(
    id: id,
    createdAt: createdAt,
    name: trimmedName.isEmpty ? host : trimmedName,
    sshHost: host,
    sshPort: port,
    sshUser: rawUser,
    sshHostKey: hostKey.canonical,
    sshPrivateKey: rawPrivateKey,
    panelAddress: address.hostHeader,
    panelToken: token,
    links: links,
  );
}

class PairingInbox {
  PairingInbox({
    required this.directory,
    required this.onRequest,
    DateTime Function()? now,
    bool? restrictPosixMode,
  }) : _now = now ?? DateTime.now,
       _restrictPosixMode = restrictPosixMode ?? Platform.isMacOS;

  final Directory directory;
  final PairingHandler onRequest;
  final DateTime Function() _now;
  final bool _restrictPosixMode;

  StreamSubscription<FileSystemEvent>? _watchSubscription;
  Future<void>? _activeScan;
  var _scanAgain = false;
  var _closed = false;

  Future<void> start() async {
    if (_closed) {
      return;
    }
    await ensureDirectory();
    if (_closed) {
      return;
    }
    await _watchSubscription?.cancel();
    _watchSubscription = directory
        .watch(
          events:
              FileSystemEvent.create |
              FileSystemEvent.move |
              FileSystemEvent.modify,
        )
        .listen(
          _onWatchEvent,
          onError: (Object error) {
            commonPrint.log(
              'pairing inbox watch error: ${compactError(error)}',
              logLevel: LogLevel.warning,
            );
          },
        );
    await scan();
  }

  Future<void> ensureDirectory() async {
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    if (_restrictPosixMode) {
      await _chmod('0700', directory.path);
    }
  }

  void _onWatchEvent(FileSystemEvent event) {
    if (_closed) {
      return;
    }
    final targetPath = switch (event) {
      FileSystemMoveEvent(:final destination?) => destination,
      _ => event.path,
    };
    final name = p.basename(targetPath);
    if (event is FileSystemMoveEvent && event.destination == null) {
      unawaited(scan());
      return;
    }
    if (_requestFileName.hasMatch(name)) {
      unawaited(scan());
    }
  }

  Future<void> scan() {
    if (_closed) {
      return Future.value();
    }
    final active = _activeScan;
    if (active != null) {
      _scanAgain = true;
      return active.then((_) => _activeScan ?? Future.value());
    }
    final future = _runScanLoop();
    _activeScan = future;
    future.whenComplete(() {
      if (identical(_activeScan, future)) {
        _activeScan = null;
      }
    });
    return future;
  }

  Future<void> _runScanLoop() async {
    do {
      _scanAgain = false;
      if (_closed) {
        return;
      }
      await _scanOnce();
    } while (_scanAgain && !_closed);
  }

  Future<void> _scanOnce() async {
    if (!await directory.exists()) {
      return;
    }
    final entries = <({String id, String path})>[];
    final leftovers = <FileSystemEntity>[];
    try {
      await for (final entity in directory.list(followLinks: false)) {
        final name = p.basename(entity.path);
        final match = _requestFileName.firstMatch(name);
        if (match != null) {
          entries.add((id: match[1]!, path: entity.path));
        } else if (_leftoverFileName.hasMatch(name)) {
          leftovers.add(entity);
        }
      }
    } on FileSystemException catch (error) {
      commonPrint.log(
        'pairing inbox list failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return;
    }
    for (final leftover in leftovers) {
      await _deleteIfAbandoned(leftover);
    }
    entries.sort((a, b) => a.id.compareTo(b.id));
    for (final entry in entries) {
      if (_closed) {
        return;
      }
      await _processEntry(entry.id, entry.path);
    }
  }

  Future<void> _processEntry(String id, String path) async {
    final type = await FileSystemEntity.type(path, followLinks: false);
    if (type == FileSystemEntityType.notFound) {
      return;
    }
    if (type != FileSystemEntityType.file) {
      await _deleteNonRegular(path, type);
      await _writeError(
        id,
        PairingErrorCode.invalid,
        'Pairing request must be a regular file',
      );
      return;
    }
    final List<int>? bytes;
    try {
      bytes = await _readBoundedAndDelete(path);
    } on PathNotFoundException {
      return;
    } on FileSystemException {
      await _safeDeleteFile(path);
      await _writeError(
        id,
        PairingErrorCode.invalid,
        'Could not read pairing request',
      );
      return;
    }
    if (bytes == null) {
      return;
    }
    final PairingRequest request;
    try {
      request = parsePairingRequest(bytes, expectedId: id, now: _now());
    } on PairingInboxException catch (error) {
      await _writeError(id, error.code, error.message);
      return;
    }
    try {
      final result = await onRequest(request);
      await _writeSuccess(id, result);
    } on PairingInboxException catch (error) {
      await _writeError(id, error.code, error.message);
    } catch (error) {
      final mapped = classifyPairingFailure(error);
      await _writeError(id, mapped.code, mapped.message);
    }
  }

  Future<List<int>?> _readBoundedAndDelete(String path) async {
    final file = File(path);
    final RandomAccessFile handle;
    try {
      handle = await file.open();
    } on PathNotFoundException {
      return null;
    }
    final List<int> bytes;
    try {
      bytes = await handle.read(pairingMaxFileBytes + 1);
    } finally {
      await handle.close();
    }
    await _safeDeleteFile(path);
    return bytes;
  }

  Future<void> _deleteNonRegular(String path, FileSystemEntityType type) async {
    try {
      switch (type) {
        case FileSystemEntityType.link:
          await Link(path).delete();
        case FileSystemEntityType.directory:
          await Directory(path).delete(recursive: true);
        default:
          await File(path).delete();
      }
    } on FileSystemException catch (error) {
      commonPrint.log(
        'pairing inbox cleanup failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  /// A half-written request left by a crashed deployer still holds the key and
  /// token, and a result nobody collected only clutters the inbox.
  Future<void> _deleteIfAbandoned(FileSystemEntity entity) async {
    try {
      if (entity is File) {
        final age = DateTime.now().difference(await entity.lastModified());
        if (age < _leftoverAge) {
          return;
        }
      }
      await entity.delete();
    } on FileSystemException {
      return;
    }
  }

  Future<void> _safeDeleteFile(String path) async {
    try {
      await File(path).delete();
    } on PathNotFoundException {
      return;
    } on FileSystemException catch (error) {
      commonPrint.log(
        'pairing request delete failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _writeSuccess(String id, PairingSuccess result) =>
      _writeResult(id, {
        'version': pairingContractVersion,
        'id': id,
        'ok': true,
        'serverId': result.serverId,
        'importedLinks': result.importedLinks,
      });

  Future<void> _writeError(String id, PairingErrorCode code, String message) =>
      _writeResult(id, {
        'version': pairingContractVersion,
        'id': id,
        'ok': false,
        'error': {'code': code.name, 'message': redactPanelTokens(message)},
      });

  Future<void> _writeResult(String id, Map<String, Object?> body) async {
    final target = p.join(directory.path, '$id.result.json');
    final temp = File('$target.tmp');
    final payload = json.encode(body);
    try {
      await temp.writeAsString(payload, flush: true);
      if (_restrictPosixMode) {
        await _chmod('0600', temp.path);
      }
      await _renameRetrying(temp, target);
    } catch (error) {
      await _safeDeleteFile(temp.path);
      commonPrint.log(
        'pairing result write failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _renameRetrying(File temp, String target) async {
    for (var attempt = 1; ; attempt++) {
      try {
        await temp.rename(target);
        return;
      } on FileSystemException {
        if (attempt == 5) {
          rethrow;
        }
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    }
  }

  Future<void> _chmod(String mode, String path) async {
    try {
      await Process.run('chmod', [mode, path]);
    } catch (error) {
      commonPrint.log(
        'pairing inbox chmod failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _watchSubscription?.cancel();
    _watchSubscription = null;
  }
}

({PairingErrorCode code, String message}) classifyPairingFailure(Object error) {
  return switch (error) {
    PairingInboxException(:final code, :final message) => (
      code: code,
      message: message,
    ),
    PanelSshException(:final issue) => (
      code: PairingErrorCode.ssh,
      message: switch (issue) {
        PanelSshIssue.hostKeyMismatch =>
          'SSH host key did not match pinned key',
        PanelSshIssue.authFailed => 'SSH public-key authentication failed',
        PanelSshIssue.channelFailed => 'SSH tunnel to panel was refused',
        PanelSshIssue.invalidKey => 'Invalid SSH key material',
        PanelSshIssue.connection => 'Could not establish SSH connection',
      },
    ),
    PanelException(:final status, :final isNotPanel) => (
      code: PairingErrorCode.panel,
      message: isNotPanel
          ? 'Endpoint did not answer as a Mintyx panel'
          : 'Panel rejected request (HTTP $status)',
    ),
    DioException() => (
      code: PairingErrorCode.panel,
      message: 'Panel HTTP request failed',
    ),
    SecretStoreException() || PanelListSaveException() => (
      code: PairingErrorCode.store,
      message: 'Could not persist server credentials or configuration',
    ),
    _ => (code: PairingErrorCode.invalid, message: 'Pairing failed'),
  };
}
