part of '../action.dart';

@Riverpod(keepAlive: true)
class CoreAction extends _$CoreAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  int _requestedRestartRevision = 0;
  Future<bool>? _restartOperation;
  var _relaunchRequested = false;

  @override
  void build() {}

  Future<void> initCore() async {
    final isInit = await _core.isInit;

    final version = ref.read(versionProvider);
    if (!isInit) {
      await _core.init(version);
    } else {
      await ref.read(proxiesActionProvider.notifier).updateGroups();
      await ref.read(providersProvider.notifier).syncProviders();
    }
    if (_core.concordCapabilities case final capabilities?) {
      ref.read(coreCapabilitiesStateProvider.notifier).value = capabilities;
    }
    await syncLanAllowList();
    await syncSshPorts();
    await syncProtectionPaused();
  }

  Future<void> syncSshPorts() async {
    if (!system.isDesktop || !_core.guardsTraffic) return;
    final ports = sshPortsOf(
      panelPorts: [
        for (final server in await preferences.getPanelServers())
          server.sshPort,
      ],
      sshConfig: await readSshConfig(),
    );
    try {
      await _core.setSshPorts(ports);
    } catch (error) {
      commonPrint.log(
        'setSshPorts failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<void> syncLanAllowList() async {
    if (!system.isDesktop || !_core.guardsTraffic) return;
    final cidrs = ref
        .read(networkSettingProvider)
        .lanAllowList
        .map(lanAllowCidr)
        .nonNulls
        .toList();
    try {
      await _core.setLanAllowList(cidrs);
    } catch (error) {
      if (error is CoreMethodException && error.code == 'strict_lan_refused') {
        _dropRefusedLan(error.details);
        return;
      }
      commonPrint.log(
        'setLanAllowList failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  /// The list keeps to the LAN strict mode was turned on with.
  void _dropRefusedLan(Object? details) {
    final refused = {
      if (details is List)
        for (final entry in details) entry.toString(),
    };
    if (refused.isEmpty) return;
    ref
        .read(networkSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            lanAllowList: [
              for (final entry in state.lanAllowList)
                if (!refused.contains(lanAllowCidr(entry))) entry,
            ],
          ),
        );
    dialogs.showBanner(
      currentAppLocalizations.strictLanRefused(refused.join(', ')),
      level: BannerLevel.warning,
    );
  }

  /// A stop releases the block outright only while protection is paused.
  Future<void> syncProtectionPaused() async {
    if (!_core.guardsTraffic) return;
    final paused = ref.read(appSettingProvider).protectionPaused;
    try {
      await _core.pauseGuard(paused);
    } catch (error) {
      commonPrint.log(
        'pauseGuard failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
      if (paused) await _dropRefusedPause();
    }
  }

  /// The Core refuses a pause while its block holds; the setting must agree.
  Future<void> _dropRefusedPause() async {
    try {
      if ((await _core.getGuardStatus()).paused) return;
    } catch (_) {
      return;
    }
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(protectionPaused: false));
  }

  Future<void> startCore() async {
    ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
    try {
      final result = await startLifecycle();
      await _applyLifecycleResult(result);
    } catch (error) {
      _markStopped(error);
      dialogs.showBanner(
        ref.read(coreStopReasonProvider) ?? '',
        level: BannerLevel.error,
      );
    }
  }

  void _markStopped(Object error) {
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    final reason = userFacingErrorMessage(error, currentAppLocalizations);
    ref.read(coreStopReasonProvider.notifier).value = reason.isEmpty
        ? null
        : reason;
  }

  @protected
  Future<CoreLifecycleResult> startLifecycle() {
    return _core.start();
  }

  @protected
  Future<CoreLifecycleResult> restartLifecycle() {
    return _core.restart();
  }

  // Nothing in lib/ calls CoreController.stop(); only close() (app exit)
  // supersedes a start/restart. statusFirst lets onCrash catch a crash
  // during initCore itself (it early-returns unless status is connected).
  Future<bool> _applyLifecycleResult(
    CoreLifecycleResult result, {
    bool statusFirst = false,
  }) async {
    if (result.outcome == CoreLifecycleOutcome.superseded) {
      return false;
    }
    if (statusFirst) {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      await initCore();
    } else {
      await initCore();
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    }
    if (rsFeature &&
        !_core.isConcord &&
        ref.read(patchClashConfigProvider).mitm.enable) {
      unawaited(ref.read(mitmTrustStateProvider.notifier).refresh());
    }
    return true;
  }

  Future<void> closeConnection(String id) async {
    await _core.closeConnection(id);
  }

  Future<void> closeConnections() async {
    await _core.closeConnections();
  }

  Future<void> reportNetworkChange() async {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) return;
    try {
      await _core.reportNetworkChange();
    } catch (error) {
      commonPrint.log(
        'reportNetworkChange error: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<void> forceGc() async {
    await _core.forceGc();
  }

  Future<void> crash() async {
    await _core.crash();
  }

  /// [relaunch] starts the Core process again even when this joins a restart
  /// past that step, since an authorization can move the Core it launches.
  Future<bool> restartCore({bool relaunch = false}) {
    _requestedRestartRevision++;
    final activeOperation = _restartOperation;
    if (activeOperation != null) {
      _relaunchRequested |= relaunch;
      return activeOperation;
    }

    final operation = _runRestartWorker();
    _restartOperation = operation;
    return operation;
  }

  Future<bool> _runRestartWorker() async {
    final setup = ref.read(setupActionProvider.notifier);
    var authorizedNow = false;
    try {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connecting;
      authorizedNow = await setup._authorizeTunBeforeRestart();
      _relaunchRequested = true;
      var appliedRevision = 0;
      var applied = true;
      while (_relaunchRequested ||
          appliedRevision < _requestedRestartRevision) {
        if (_relaunchRequested) {
          _relaunchRequested = false;
          final result = await restartLifecycle();
          if (!await _applyLifecycleResult(result, statusFirst: true)) {
            return false;
          }
        }
        final revision = _requestedRestartRevision;
        if (ref.read(setupActionProvider.notifier).wantsRunning) {
          applied = await ref
              .read(setupActionProvider.notifier)
              .setRunning(true, initialize: true);
        } else {
          applied = await ref
              .read(setupActionProvider.notifier)
              .applyProfile(force: true);
        }
        appliedRevision = revision;
      }
      return applied;
    } catch (error) {
      if (authorizedNow) {
        setup._forgetTunAuthorization();
      }
      _markStopped(error);
      rethrow;
    } finally {
      _restartOperation = null;
    }
  }
}
