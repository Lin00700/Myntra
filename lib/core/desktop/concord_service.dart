import 'dart:async';

import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/yaml.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../event.dart';
import '../interface.dart';
import '../method.dart';
import '../spill.dart';
import 'concord_session_rpc.dart';
import 'concord_transport.dart';
import 'lifecycle.dart';
import 'model.dart';
import 'transport.dart';

final class ConcordService extends CoreHandlerInterface {
  final DesktopCoreLifecycleController _lifecycle;
  final DesktopCoreTransport _transport;
  final ConcordRpc _rpc;
  late final StreamSubscription<DesktopCoreFailure> _crashes;
  Future<CoreLifecycleResult>? _closing;
  int? _initialized;
  bool _configured = false;
  ConcordCapabilities? _capabilities;

  factory ConcordService(String executable) {
    final transport = ConcordTransport();
    final lifecycle = DesktopCoreLifecycle(
      transport: transport,
      launcherResolver: ConcordLauncher(executable, transport),
    );
    return ConcordService._(lifecycle, transport, ConcordRpc(transport));
  }

  @visibleForTesting
  factory ConcordService.test(
    DesktopCoreLifecycleController lifecycle,
    DesktopCoreTransport transport,
  ) => ConcordService._(lifecycle, transport, ConcordRpc(transport));

  ConcordService._(this._lifecycle, this._transport, this._rpc) {
    _crashes = _lifecycle.crashEvents.listen((failure) {
      coreEventManager.sendEvent(
        CoreEvent(
          type: CoreEventType.crash,
          data: coreSessionLostMessage(failure.cause, currentAppLocalizations),
        ),
      );
    });
  }

  int? get _generation => _transport.connection?.generation;

  ConcordCapabilities? get capabilities =>
      _generation != null && _generation == _initialized ? _capabilities : null;

  @override
  Future<CoreLifecycleResult> start() => _lifecycle.start();

  @override
  Future<CoreLifecycleResult> restart() => _lifecycle.restart();

  @override
  Future<CoreLifecycleResult> stop() => _lifecycle.stop();

  @override
  Future<CoreLifecycleResult> close() => _closing ??= _close();

  Future<CoreLifecycleResult> _close() async {
    try {
      return await _lifecycle.close();
    } finally {
      await _rpc.close();
      await _crashes.cancel();
    }
  }

  Future<ConcordJson> call(String method, [ConcordJson params = const {}]) =>
      _rpc.call(method, params);

  Stream<ConcordEngineStatus> engineStates() => _rpc
      .watch('engine.state')
      .map((data) => ConcordEngineStatus.fromJson(data as ConcordJson));

  Stream<ConcordJson> events() =>
      _rpc.watch('events.watch', {'state': true}).cast<ConcordJson>();

  Future<void> initialize(String home) async {
    final generation = _generation;
    final capabilities = await _rpc.negotiate();
    _requireGeneration(generation);
    await call('core.init', {'home': home});
    _requireGeneration(generation);
    _configured = false;
    _initialized = generation;
    _capabilities = capabilities;
  }

  Future<void> apply([ConcordJson params = const {}]) async {
    final generation = _generation;
    _configured = false;
    try {
      await call('config.apply', params);
      _requireGeneration(generation);
      final general = await call('config.general');
      _requireGeneration(generation);
      if (general['fellBack'] == true) {
        throw const CoreMethodException(
          code: 'config_rejected',
          message: 'Concord installed its refuse-all configuration',
        );
      }
      _configured = true;
    } catch (_) {
      await _stopAfterFailure(generation);
      rethrow;
    }
  }

  Future<void> startEngine() async {
    final generation = _generation;
    if (!_configured || generation == null || generation != _initialized) {
      throw const CoreMethodException(
        code: 'config_not_applied',
        message: 'Apply a valid Concord configuration before starting',
      );
    }
    try {
      await call('engine.start');
      _requireGeneration(generation);
      final status = await engineStates()
          .timeout(concordTimeout)
          .firstWhere(
            (status) =>
                status.phase == ConcordEnginePhase.running ||
                status.phase == ConcordEnginePhase.failed ||
                status.faults.isNotEmpty,
          );
      _requireGeneration(generation);
      _requireReady(status);
    } catch (_) {
      await _stopAfterFailure(generation);
      rethrow;
    }
  }

  Future<void> _stopAfterFailure(int? generation) async {
    if (generation == null || generation != _generation) return;
    try {
      await call('engine.stop');
    } catch (_) {
      if (generation == _generation) await stop();
    }
  }

  void _requireGeneration(int? generation) {
    if (generation == null || generation != _generation) {
      throw const CoreMethodException(
        code: 'transport_disconnected',
        message: 'Concord session changed',
      );
    }
  }

  void _requireReady(ConcordEngineStatus status) {
    if (!status.isReady) {
      throw CoreMethodException(
        code: 'concord_service_fault',
        message: 'Concord did not start all requested services',
        details: status,
      );
    }
  }

  Future<String?> validate(String path) async {
    final result = await call('config.validate', {
      'profile': {'path': path},
    });
    final issues = (result['issues'] as List).cast<ConcordJson>();
    return issues.isEmpty
        ? null
        : issues.map((issue) => issue['message'] as String).join('\n');
  }

  @override
  Future<void> setupConfig(SetupParams params) async {
    final base = params.base;
    final overlay = base == null ? null : loadPlainYaml(base.overlay);
    await apply({
      if (base != null) 'profile': {'path': base.path},
      'overlay': ?overlay,
      'selection': params.selectedMap,
      'options': _options(params.options),
    });
  }

  @override
  Future<void> updateConfig(UpdateParams params) async {
    final generation = _generation;
    try {
      await call('config.patch', {
        'tun': {
          'enable': params.tun.enable,
          'device': params.tun.device,
          'autoRoute': true,
        },
        'mixedPort': params.mixedPort,
        'allowLan': params.allowLan,
        'findProcessMode': params.findProcessMode.name,
        'mode': params.mode.name,
        'logLevel': params.logLevel.name,
        if (params.ipv6 != null) 'ipv6': params.ipv6,
        if (params.tcpConcurrent != null) 'tcpConcurrent': params.tcpConcurrent,
        if (params.unifiedDelay != null) 'unifiedDelay': params.unifiedDelay,
        'externalController': params.externalController.value,
        'secret': params.secret,
        'authentication': params.authentication,
        'geoAutoUpdate': params.geoAutoUpdate,
        'options': _options(params.options),
      });
      _requireGeneration(generation);
      final status = await engineStates().first;
      _requireGeneration(generation);
      if (status.faults.isNotEmpty ||
          status.phase == ConcordEnginePhase.failed) {
        _requireReady(status);
      }
    } catch (_) {
      if (generation == _generation) _configured = false;
      await _stopAfterFailure(generation);
      rethrow;
    }
  }

  ConcordJson _options(CoreOptions options) => {
    'testUrl': options.testUrl,
    'skipCertVerify': options.skipCertVerify,
    'delayTestTimeout': options.delayTestTimeout,
    'mitmCapture': options.mitmCapture,
  };

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    switch (method) {
      case CoreMethod.coreInit:
        await initialize(
          InitParams.fromJson(arguments! as ConcordJson).homeDir,
        );
        return null;
      case CoreMethod.coreInitialized:
        return _generation != null && _generation == _initialized;
      case CoreMethod.configSetup:
        await setupConfig(SetupParams.fromJson(arguments! as ConcordJson));
        return null;
      case CoreMethod.configUpdate:
        await updateConfig(UpdateParams.fromJson(arguments! as ConcordJson));
        return null;
      case CoreMethod.configValidate:
        return validate((arguments! as ConcordJson)['path'] as String);
      case CoreMethod.listenerStart:
        await startEngine();
        return null;
      case CoreMethod.listenerStop:
        await call('engine.stop');
        return null;
      default:
        throw CoreMethodException(
          code: 'unsupported',
          message: '${method.wireName} is not available on the Concord backend',
        );
    }
  }
}
