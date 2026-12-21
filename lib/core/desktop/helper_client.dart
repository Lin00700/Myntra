import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/foundation.dart' show listEquals, visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:rust_api/rust_api.dart' as rust_api;

import 'core_manifest.dart';

enum HelperReadiness { ready, notReady, manifestMissing }

final class HelperStartResponse {
  final String sessionId;
  final int pid;

  const HelperStartResponse({required this.sessionId, required this.pid});
}

final class HelperStopResponse {
  final String sessionId;
  final bool stopped;
  final String? reason;

  const HelperStopResponse({
    required this.sessionId,
    required this.stopped,
    this.reason,
  });
}

final class HelperUpdateStatus {
  final String? installed;
  final String? previous;
  final bool installedRetained;

  const HelperUpdateStatus({
    this.installed,
    this.previous,
    this.installedRetained = false,
  });
}

final class HelperException implements Exception {
  final String code;
  final String message;
  final Object? details;

  const HelperException({
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() => 'HelperException($code, $message, $details)';
}

final class HelperClient {
  final Dio _dio;
  final String Function() _expectedHelperPath;
  final Future<String> Function() _readCoreSha256;
  final String Function() _baseUrl;
  String? _coreSha256Cache;

  HelperClient({
    Dio? dio,
    String Function()? expectedHelperPath,
    Future<String> Function()? readCoreSha256,
    String? baseUrl,
  }) : _dio = dio ?? _createDio(),
       _baseUrl = baseUrl == null ? _defaultBaseUrl : (() => baseUrl),
       _expectedHelperPath = expectedHelperPath ?? _defaultHelperPath,
       _readCoreSha256 = readCoreSha256 ?? _readBundledCoreSha256;

  // The bundled manifest.json is a fixed build artifact; a usable value is read
  // once. An empty result means it is unusable now, so the Helper is skipped.
  Future<String> _readCoreSha256Once() async {
    final cached = _coreSha256Cache;
    if (cached != null) {
      return cached;
    }
    String coreSha256;
    try {
      coreSha256 = await _readCoreSha256();
    } catch (_) {
      coreSha256 = '';
    }
    if (coreSha256.isNotEmpty) {
      _coreSha256Cache = coreSha256;
    }
    return coreSha256;
  }

  static bool get _isMacOSConcord => Platform.isMacOS && appPath.isConcord;

  @visibleForTesting
  static String? socketPathFor({
    required bool isMacOS,
    required bool isLinux,
    required bool isConcord,
  }) {
    if (isMacOS && isConcord) return macOSConcordHelperSocket;
    if (isLinux) {
      return isConcord ? linuxConcordHelperSocket : helperSocketPath;
    }
    return null;
  }

  /// Linux and macOS carry the protocol over a socket only root can place.
  static String? get _socketPath => socketPathFor(
    isMacOS: Platform.isMacOS,
    isLinux: Platform.isLinux,
    isConcord: appPath.isConcord,
  );

  // The Helper protocol never leaves the machine; never route it through a
  // proxy. Over a Unix socket the authority in the URL is a placeholder the
  // connection factory ignores.
  static Dio _createDio() {
    final socketPath = _socketPath;
    return Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.findProxy = (uri) => 'DIRECT';
          if (socketPath != null) {
            client.connectionFactory = (uri, proxyHost, proxyPort) {
              return Socket.startConnect(
                InternetAddress(socketPath, type: InternetAddressType.unix),
                0,
              );
            };
          }
          return client;
        },
      );
  }

  String get baseUrl => _baseUrl();

  static String _defaultBaseUrl() {
    return _socketPath == null
        ? 'http://$localhost:${_readHelperPort()}'
        : 'http://$_serviceName';
  }

  static String get _serviceName =>
      appPath.isConcord ? concordHelperService : appHelperService;

  /// Helpers installed before the port was published listen on [helperPort].
  static int _readHelperPort() {
    if (!Platform.isWindows) {
      return helperPort;
    }
    return rust_api.readLocalMachineDword(
          key: appPath.isConcord ? concordHelperPortKey : helperPortKey,
          value: helperPortValue,
        ) ??
        helperPort;
  }

  static Future<String> _readBundledCoreSha256() async {
    if (!appPath.isConcord) return await CoreManifest.readCoreSha256() ?? '';
    final core = File(appPath.corePath);
    return (await sha256.bind(core.openRead()).first).toString();
  }

  static p.Context get _pathContext {
    return p.Context(
      style: Platform.isWindows ? p.Style.windows : p.Style.posix,
    );
  }

  static String _defaultHelperPath() {
    if (_isMacOSConcord) return macOSConcordHelper;
    final context = _pathContext;
    return context.join(
      context.dirname(Platform.resolvedExecutable),
      Platform.isWindows ? '$_serviceName.exe' : _serviceName,
    );
  }

  /// An update can change the Helper alone, and macOS runs a copy of it.
  static Future<bool> _isInstalledCopyCurrent() async {
    if (!_isMacOSConcord) return true;
    final [bundled, installed] = await Future.wait([
      File(appPath.helperPath).readAsBytes(),
      File(macOSConcordHelper).readAsBytes(),
    ]);
    return listEquals(bundled, installed);
  }

  Future<HelperReadiness> readiness({
    Duration? timeout,
    bool logFailure = true,
  }) async {
    if (timeout != null && timeout <= Duration.zero) {
      return HelperReadiness.notReady;
    }
    final cancelToken = CancelToken();
    final timeoutTimer = timeout == null
        ? null
        : Timer(
            timeout,
            () => cancelToken.cancel('helper ping deadline exceeded'),
          );
    try {
      final coreSha256 = await _readCoreSha256Once();
      if (coreSha256.isEmpty) {
        _logPingFailure('Core manifest is missing or invalid', logFailure);
        return HelperReadiness.manifestMissing;
      }
      final response = await _dio.get<Object?>(
        '$baseUrl/ping',
        queryParameters: {'coreSha256': coreSha256},
        cancelToken: cancelToken,
        options: _options(ResponseType.plain, acceptAnyStatus: true),
      );
      if (response.statusCode != HttpStatus.ok) {
        return _notReadyFromPing(response, logFailure);
      }
      final readiness = _readyFromOk(response, logFailure);
      if (readiness == HelperReadiness.ready &&
          !await _isInstalledCopyCurrent()) {
        _logPingFailure('the installed helper is an older copy', logFailure);
        return HelperReadiness.notReady;
      }
      return readiness;
    } catch (error) {
      _logPingFailure('helper ping failed: $error', logFailure);
      return HelperReadiness.notReady;
    } finally {
      timeoutTimer?.cancel();
    }
  }

  HelperReadiness _readyFromOk(Response<Object?> response, bool logFailure) {
    final protocolVersion = response.headers.value(helperProtocolVersionHeader);
    final helperPath = response.data;
    if (helperPath is! String) {
      _logPingFailure('helper ping returned invalid response', logFailure);
      return HelperReadiness.notReady;
    }
    if (protocolVersion != helperProtocolVersion) {
      _logPingFailure('helper protocol mismatch: $protocolVersion', logFailure);
      return HelperReadiness.notReady;
    }
    final matches = _pathContext.equals(
      helperPath.trim(),
      _expectedHelperPath(),
    );
    if (!matches) {
      _logPingFailure('helper executable path mismatch', logFailure);
      return HelperReadiness.notReady;
    }
    return HelperReadiness.ready;
  }

  HelperReadiness _notReadyFromPing(
    Response<Object?> response,
    bool logFailure,
  ) {
    final statusCode = response.statusCode;
    final protocolVersion = response.headers.value(helperProtocolVersionHeader);
    if (statusCode == HttpStatus.conflict) {
      final code = _mapFrom(response.data)?['code'];
      if (code == 'coreSha256Mismatch') {
        _logPingFailure('Helper Core SHA256 mismatch', logFailure);
        return HelperReadiness.notReady;
      }
      if (protocolVersion == helperProtocolVersion) {
        _logPingFailure(
          'helper could not access the Core executable',
          logFailure,
        );
        return HelperReadiness.notReady;
      }
      _logPingFailure(
        'helper returned an unrecognized conflict '
        '(protocol $protocolVersion)',
        logFailure,
      );
      return HelperReadiness.notReady;
    }
    _logPingFailure(
      'helper ping returned HTTP $statusCode '
      '(protocol $protocolVersion)',
      logFailure,
    );
    return HelperReadiness.notReady;
  }

  void _logPingFailure(String message, bool enabled) {
    if (enabled) {
      commonPrint.log(message, logLevel: LogLevel.warning);
    }
  }

  /// /start hashes the whole Core binary before spawning it, and Smart App
  /// Control adds a cloud reputation lookup inside CreateProcess; the ping
  /// budget cut those off as a transport error and hid the Helper's answer.
  static const startTimeout = Duration(seconds: 15);

  /// Covers the Helper's graceful-exit wait plus its forced kill, so a Core
  /// slow to tear down its TUN reports as stopped rather than as a transport error.
  static const stopTimeout = Duration(seconds: 6);

  Future<HelperStartResponse> start({
    required String address,
    required String sessionId,
  }) async {
    _validateSessionId(sessionId);
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/start',
        data: {'address': address, 'sessionId': sessionId},
        options: _options(ResponseType.json, receiveTimeout: startTimeout),
      );
      final data = _responseMap(response, operation: 'start');
      final returnedSession = data['sessionId'];
      final pid = data['pid'];
      if (returnedSession != sessionId || pid is! int || pid <= 0) {
        throw const HelperException(
          code: 'invalidResponse',
          message: 'Helper returned an invalid start response',
        );
      }
      return HelperStartResponse(
        sessionId: returnedSession as String,
        pid: pid,
      );
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioException(error, operation: 'start');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Unable to start Core through Helper',
        details: error.toString(),
      );
    }
  }

  Future<HelperStopResponse> stop(String sessionId) async {
    _validateSessionId(sessionId);
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/stop',
        data: {'sessionId': sessionId},
        options: _options(ResponseType.json, receiveTimeout: stopTimeout),
      );
      return _parseStopResponse(response, sessionId);
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      final response = error.response;
      if (response?.statusCode == HttpStatus.conflict) {
        final data = _mapFrom(response?.data);
        final reason = data?['reason'];
        if (reason is String) {
          throw HelperException(
            code: reason,
            message: 'Helper refused to stop the requested Core session',
            details: data,
          );
        }
      }
      throw _mapDioException(error, operation: 'stop');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Unable to stop Core through Helper',
        details: error.toString(),
      );
    }
  }

  /// Covers copying and hashing two installers before the Helper answers.
  static const updateTimeout = Duration(seconds: 90);

  Future<Map<String, Object?>> guardRequest(
    String action, {
    Map<String, Object?>? body,
  }) async {
    final operation = 'guard/$action';
    final url = '$baseUrl/$operation';
    final options = _options(
      ResponseType.json,
      receiveTimeout: const Duration(seconds: 30),
    )..followRedirects = false;
    try {
      final response = body == null
          ? await _dio.get<Object?>(url, options: options)
          : await _dio.post<Object?>(url, data: body, options: options);
      return _responseMap(response, operation: operation);
    } on DioException catch (error) {
      throw _mapDioException(error, operation: operation);
    }
  }

  /// Null where no Helper of this install can update it.
  Future<HelperUpdateStatus?> updateStatus() async {
    if (await readiness(logFailure: false) != HelperReadiness.ready) {
      return null;
    }
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/update',
        options: _options(ResponseType.json, acceptAnyStatus: true),
      );
      if (response.statusCode != HttpStatus.ok) return null;
      final data = _mapFrom(response.data);
      if (data == null) return null;
      return HelperUpdateStatus(
        installed: data['installed'] as String?,
        previous: data['previous'] as String?,
        installedRetained: data['installedRetained'] == true,
      );
    } catch (error) {
      commonPrint.log(
        'helper update status failed: $error',
        logLevel: LogLevel.warning,
      );
      return null;
    }
  }

  Future<void> update({
    required String version,
    required int pid,
    String? source,
    bool relaunch = true,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/update',
        data: {
          'version': version,
          'pid': pid,
          'source': ?source,
          'relaunch': relaunch,
        },
        options: _options(ResponseType.json, receiveTimeout: updateTimeout),
      );
      _responseMap(response, operation: 'update');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioException(error, operation: 'update');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Unable to update through Helper',
        details: error.toString(),
      );
    }
  }

  HelperStopResponse _parseStopResponse(
    Response<Object?> response,
    String sessionId,
  ) {
    final data = _responseMap(response, operation: 'stop');
    final returnedSession = data['sessionId'];
    final stopped = data['stopped'];
    final reason = data['reason'];
    if (returnedSession != sessionId ||
        stopped is! bool ||
        (stopped && reason != null) ||
        (!stopped && reason != 'notRunning')) {
      throw const HelperException(
        code: 'invalidResponse',
        message: 'Helper returned an invalid stop response',
      );
    }
    return HelperStopResponse(
      sessionId: returnedSession as String,
      stopped: stopped,
      reason: reason as String?,
    );
  }

  Map<String, Object?> _responseMap(
    Response<Object?> response, {
    required String operation,
  }) {
    if (response.statusCode != HttpStatus.ok) {
      throw HelperException(
        code: 'unexpectedStatus',
        message: 'Helper $operation returned HTTP ${response.statusCode}',
        details: response.data,
      );
    }
    final data = _mapFrom(response.data);
    if (data == null) {
      throw HelperException(
        code: 'invalidResponse',
        message: 'Helper returned an invalid $operation response',
        details: response.data,
      );
    }
    return data;
  }

  HelperException _mapDioException(
    DioException error, {
    required String operation,
  }) {
    final data = _mapFrom(error.response?.data);
    final code = data?['code'];
    final message = data?['message'];
    if (code is String && message is String) {
      return HelperException(
        code: code,
        message: message,
        details: data?['details'],
      );
    }
    return HelperException(
      code: 'transportError',
      message: 'Helper $operation request failed',
      details: error.toString(),
    );
  }

  Map<String, Object?>? _mapFrom(Object? data) {
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        return null;
      }
    }
    if (data is! Map) {
      return null;
    }
    return Map<String, Object?>.from(data);
  }

  void _validateSessionId(String sessionId) {
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(sessionId)) {
      throw const HelperException(
        code: 'invalidSessionId',
        message: 'Core session ID must be 128-bit lowercase hexadecimal',
      );
    }
  }

  Options _options(
    ResponseType responseType, {
    bool acceptAnyStatus = false,
    Duration receiveTimeout = const Duration(seconds: 2),
  }) {
    return Options(
      responseType: responseType,
      connectTimeout: const Duration(milliseconds: 300),
      receiveTimeout: receiveTimeout,
      // The Helper reports readiness via non-2xx (400, 409, ...), so only
      // transport errors should surface as DioExceptions.
      validateStatus: acceptAnyStatus ? (_) => true : null,
    );
  }
}

final helperClient = HelperClient();
