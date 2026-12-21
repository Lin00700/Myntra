part of '../action.dart';

@Riverpod(keepAlive: true)
class SystemAction extends _$SystemAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  Future<void>? _exit;
  bool _saveOnExit = true;
  bool _holdKillSwitch = false;
  bool _exitingForUpdate = false;
  Future<bool>? _exitConfirmation;
  Future<bool>? _allowingDirect;
  Future<void>? _wslOffer;
  bool _wslSettled = false;

  @override
  void build() {}

  Future<List<Package>> getPackages() async {
    final packages = await app?.getPackages() ?? [];
    if (!listEquals(packages, ref.read(packagesProvider))) {
      ref.read(packagesProvider.notifier).value = packages;
    }
    return ref.read(packagesProvider);
  }

  Future<List<String>> getChinaPackageNames() async {
    return await app?.getChinaPackageNames() ?? [];
  }

  Future<bool> isInstalledAppsPermissionGranted() async {
    return await app?.isInstalledAppsPermissionGranted() ?? true;
  }

  Future<bool> requestInstalledAppsPermission() async {
    return await app?.requestInstalledAppsPermission() ?? false;
  }

  /// A caller that must not save, such as clearing data, still keeps the
  /// quit it joins from saving.
  Future<void> handleExit([bool needSave = true]) {
    if (!needSave) _saveOnExit = false;
    return _exit ??= _runExit();
  }

  Future<void> _runExit() async {
    if (!_exitingForUpdate) {
      await ref.read(commonActionProvider.notifier).startDeferredUpdate();
    }
    final coordinator = SystemExitCoordinator(
      watchdogDuration: exitWatchdogDuration,
      closeWindow: closeWindow,
      closeCore: closeCore,
      exitApplication: exitApplication,
    );
    return coordinator.exit(cleanup: () => cleanupExitResources(_saveOnExit));
  }

  /// Quitting opens the block until the next restart, so a user quit confirms.
  Future<void> requestExit() async {
    if (_exit != null) return handleExit();
    final confirmation = _exitConfirmation ??= _confirmExit().whenComplete(
      () => _exitConfirmation = null,
    );
    if (await confirmation) await handleExit();
  }

  @visibleForTesting
  static bool platformQuitOpensTheBlock({
    required bool isWindows,
    required bool isMacOS,
    required bool isConcord,
  }) => isWindows || isMacOS || isConcord;

  /// Only a kill switch holds traffic back; standard Linux has none.
  @protected
  bool get quitOpensTheBlock => platformQuitOpensTheBlock(
    isWindows: system.isWindows,
    isMacOS: system.isMacOS,
    isConcord: _core.isConcord,
  );

  Future<bool> _confirmExit() async {
    if (!_core.guardsTraffic || !quitOpensTheBlock || system.isUnattended) {
      return true;
    }
    if (ref.read(strictHoldsProvider)) {
      if (ref.read(strictOpenedProvider)) return true;
      return switch (await showStrictQuitChoice()) {
        StrictChoice.keepBlocked => true,
        StrictChoice.allowDirect => allowDirect(
          stopFirst: ref.read(isStartProvider),
        ),
        null => false,
      };
    }
    if (!ref.read(isStartProvider) ||
        ref.read(appSettingProvider).protectionPaused) {
      return true;
    }
    return await showExitConfirmation() == true;
  }

  @protected
  Future<StrictChoice?> showStrictQuitChoice() async {
    await windowPort?.show();
    return dialogs.showChoices(
      title: currentAppLocalizations.strictQuitTitle,
      message: TextSpan(text: currentAppLocalizations.strictQuitMessage),
      choices: [
        (StrictChoice.allowDirect, currentAppLocalizations.strictQuitAllow),
        (
          StrictChoice.keepBlocked,
          currentAppLocalizations.strictQuitKeepBlocked,
        ),
      ],
    );
  }

  /// The Core opens a strict block once, on an allowance an administrator
  /// wrote moments before, and only with no run that would take it back.
  Future<bool> allowDirect({required bool stopFirst}) {
    return _allowingDirect ??= _allowDirect(
      stopFirst,
    ).whenComplete(() => _allowingDirect = null);
  }

  Future<bool> _allowDirect(bool stopFirst) async {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      dialogs.showBanner(
        currentAppLocalizations.allowDirectFailed,
        level: BannerLevel.error,
      );
      return false;
    }
    if (!await allowDirectAsAdministrator()) {
      dialogs.showBanner(
        currentAppLocalizations.strictNeedsAdmin,
        level: BannerLevel.warning,
      );
      return false;
    }
    if (stopFirst && ref.read(isStartProvider)) {
      await ref.read(setupActionProvider.notifier).setRunning(false);
    }
    try {
      if (ref.read(isStartProvider)) throw StateError('the run did not stop');
      await _core.allowDirect();
      return true;
    } catch (error) {
      commonPrint.log(
        'Allowing direct access failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      dialogs.showBanner(
        currentAppLocalizations.allowDirectFailed,
        level: BannerLevel.error,
      );
      return false;
    }
  }

  @protected
  Future<bool> allowDirectAsAdministrator() async {
    await windowPort?.show();
    return system.runCoreAsAdministrator(
      allowDirectFlag,
      currentAppLocalizations.allowDirectAdminPrompt,
    );
  }

  @protected
  Future<bool?> showExitConfirmation() async {
    await windowPort?.show();
    return dialogs.showMessage(
      title: currentAppLocalizations.exitConfirmTitle,
      message: TextSpan(text: currentAppLocalizations.exitConfirmMessage),
      confirmText: currentAppLocalizations.exit,
    );
  }

  /// A guest started before WSL's mode was pinned keeps NAT until it restarts.
  /// Settled once the run has an answer; a probe WSL did not answer is tried
  /// again at the next engage.
  Future<void> offerWslRestart() {
    if (!system.isWindows || system.isUnattended || _wslSettled) {
      return Future.value();
    }
    return _wslOffer ??= _offerWslRestart().whenComplete(
      () => _wslOffer = null,
    );
  }

  Future<void> _offerWslRestart() async {
    final GuardStatus status;
    try {
      status = await wslGuardStatus();
    } catch (error) {
      commonPrint.log(
        'Reading the WSL guard failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return;
    }
    ref.read(wslCoverageProvider.notifier).value = status.wsl;
    if (status.wsl == wslOutdated) {
      _wslSettled = true;
      await showWslOutdated();
      return;
    }
    // A mode pinned before this boot is the one every VM came up with.
    if (status.wsl != wslCovered || status.wslPinnedAt == 0) {
      _wslSettled = status.wsl == wslCovered;
      return;
    }
    final String? mode;
    try {
      mode = await wsl.runningNetworkingMode();
    } on WslUnanswered {
      return;
    }
    _wslSettled = true;
    if (mode == null || wslGuardedModes.contains(mode)) return;
    if (await showWslRestart() != true) return;
    if (!await wsl.shutdown()) {
      _wslSettled = false;
      dialogs.showBanner(
        currentAppLocalizations.wslRestartPending,
        level: BannerLevel.warning,
      );
    }
  }

  @protected
  Future<GuardStatus> wslGuardStatus() => _core.getGuardStatus();

  @protected
  Wsl get wsl => const Wsl();

  @protected
  Future<void> showWslOutdated() async {
    await windowPort?.show();
    await dialogs.showMessage(
      title: currentAppLocalizations.wslOutdatedTitle,
      message: TextSpan(text: currentAppLocalizations.wslOutdatedMessage),
    );
  }

  @protected
  Future<bool?> showWslRestart() async {
    await windowPort?.show();
    return dialogs.showMessage(
      title: currentAppLocalizations.wslRestart,
      message: TextSpan(text: currentAppLocalizations.wslRestartMessage),
      confirmText: currentAppLocalizations.wslRestart,
    );
  }

  @protected
  Duration get exitWatchdogDuration => Duration(seconds: _slowRelease ? 10 : 3);

  /// Concord takes its TUN down before the Helper opens the block, and a quit
  /// that gives up between the two leaves the machine blocked.
  bool get _slowRelease => _core.isConcord && _core.guardsTraffic;

  @protected
  Future<void> cleanupExitResources(bool needSave) async {
    final saveOperation = needSave ? _savePreferencesSafely() : null;
    final tray = trayPort;
    if (tray != null) {
      await tray.shutdown().onError<Object>((error, stackTrace) {
        commonPrint.log(
          'Tray shutdown failed: ${compactError(error)}',
          logLevel: LogLevel.error,
        );
      });
    }
    await Future.wait([
      ?saveOperation,
      bootGuard.markClosed(),
      closeAllPanelBrowserForwards(),
      ?systemProxyQueue?.close(),
    ]);
  }

  /// Saves now rather than after the debounce: the process is ended once the
  /// session is, without running [handleExit].
  Future<void> handleEndSession() => _savePreferencesSafely();

  Future<void> _savePreferencesSafely() async {
    try {
      await savePreferences();
    } catch (error) {
      commonPrint.log(
        'Preferences save failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
    }
  }

  @protected
  Future<void> savePreferences() async {
    final port = windowPort;
    if (port != null) {
      try {
        final current = ref.read(windowSettingProvider);
        final geometry = await port.captureNormalGeometry(current);
        if (geometry != null) {
          ref.read(windowSettingProvider.notifier).value = geometry;
        }
      } catch (error) {
        commonPrint.log(
          'Window geometry capture failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    await preferences.saveConfig(ref.read(configProvider));
    if (ref.exists(serverQuotasProvider)) {
      await ref.read(serverQuotasProvider.notifier).flush();
    }
  }

  @protected
  Future<void> closeWindow() async {
    await windowPort?.close();
  }

  /// A run keeps its kill switch engaged until the relaunched app resumes it.
  /// [hidden] reopens the app the way it was, in the tray.
  Future<void> exitForUpdate({bool hidden = false}) async {
    _exitingForUpdate = true;
    if (hidden) {
      await preferences.saveRelaunchHidden();
    }
    if (system.isDesktop && ref.read(isStartProvider)) {
      try {
        await preferences.saveResumeAfterUpdate();
        _holdKillSwitch = true;
      } catch (error) {
        commonPrint.log(
          'Saving the run for after the update failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    await handleExit();
  }

  /// A strict stop would take back an opening an administrator allowed.
  @protected
  Future<void> closeCore() async {
    final strictAndStopped =
        ref.read(strictHoldsProvider) && !ref.read(isStartProvider);
    if (_core.guardsTraffic && !_holdKillSwitch && !strictAndStopped) {
      await releaseKillSwitch();
    }
    await _core.close();
    commonPrint.log('exit');
  }

  /// A Core that is killed keeps the machine blocked, so quitting stops the
  /// listener first.
  @protected
  Future<void> releaseKillSwitch() async {
    if (!system.isDesktop) return;
    try {
      await _core.stopListener().timeout(
        Duration(seconds: _slowRelease ? 5 : 1),
      );
    } catch (error) {
      commonPrint.log(
        'Kill switch release failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  @protected
  Future<void> exitApplication() async {
    await system.exit();
    windowPort?.forceExit();
  }

  @protected
  Future<bool> hasTrayHost() async => await trayPort?.hasHost() ?? true;

  Future<void> handleClose([bool exit = true]) async {
    if (ref.read(appSettingProvider).minimizeOnExit || !exit) {
      if (system.isDesktop) {
        await _savePreferencesSafely();
      }
      await system.back();
      if (system.isDesktop && !await hasTrayHost()) {
        await windowPort?.minimize();
      } else {
        await windowPort?.hide();
      }
    } else {
      await requestExit();
    }
  }

  Future<void> updateVisible() async {
    await windowPort?.toggle();
  }

  void updateTun() {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.tun(enable: !state.tun.enable));
  }

  void updateSystemProxy() {
    ref
        .read(networkSettingProvider.notifier)
        .update((state) => state.copyWith(systemProxy: !state.systemProxy));
  }

  Future<void> copyProxyEnv() async {
    final port = ref.read(
      patchClashConfigProvider.select((state) => state.mixedPort),
    );
    await Clipboard.setData(
      ClipboardData(text: proxyEnvCommand(port, isWindows: system.isWindows)),
    );
  }

  void updateAutoLaunch() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(autoLaunch: !state.autoLaunch));
  }

  /// Logs a tray the platform refuses rather than throwing, as the first
  /// show at startup has no caller to report to.
  Future<void> updateTray() async {
    try {
      await trayPort?.update(
        trayState: ref.read(trayStateProvider),
        traffic: ref.read(
          trafficsProvider.select(
            (state) => state.list.safeLast(const Traffic()),
          ),
        ),
        read: globalState.container.read,
      );
    } catch (error) {
      commonPrint.log(
        'Tray operation failed: ${compactError(error)}',
        logLevel: LogLevel.error,
      );
    }
  }

  Future<void> updateLocalIp() async {
    ref.read(localIpProvider.notifier).value = null;
    await Future.delayed(commonDuration);
    ref.read(localIpProvider.notifier).value = await getLocalIpAddress();
  }
}
