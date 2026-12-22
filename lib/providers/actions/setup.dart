part of '../action.dart';

enum _SetupTaskResult { completed, handoffToCoreRestart, failed }

typedef _SetupInputs = (
  SetupState,
  PatchClashConfig,
  NetworkProps,
  SetupParams,
);

typedef BuiltProfile = ({
  String yaml,
  String md5,
  ConfigCounts counts,
  SetupBase? base,
});

class _RunRequest {
  final bool running;
  final bool initialize;

  /// Adopts a run the Android service has, config and groups alike.
  final bool resume;
  final DateTime? previousStartTime;

  const _RunRequest({
    required this.running,
    required this.initialize,
    required this.resume,
    required this.previousStartTime,
  });
}

const _closestBeats = Duration(milliseconds: 500);

int _nextRunTime(int? shown, Duration elapsed) {
  final rounded = (elapsed.inMilliseconds / 1000).round() * 1000;
  if (shown == null) {
    return rounded;
  }
  final next = shown + 1000;
  return (next - elapsed.inMilliseconds).abs() > 1000 ? rounded : next;
}

@Riverpod(keepAlive: true)
class SetupAction extends _$SetupAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  Timer? _runtimeTimer;
  final _setupScheduler = SerialTaskScheduler();
  final _listenerScheduler = SerialTaskScheduler();
  _RunRequest? _latestRunRequest;
  Future<void>? _initialRun;
  DateTime? _startTime;
  DateTime? _runTimeMovedAt;
  var _resumeOnRestart = false;
  ({String digest, Set<String> names})? _outboundNames;
  _SetupInputs? _appliedInputs;
  var _lastPushDuration = Duration.zero;
  var _pendingForceApply = false;
  var _authorizing = false;

  @override
  void build() {
    ref.onDispose(_stopRuntimeTicker);
    ref.listen(appVisibleProvider, (_, _) => _syncRuntimeTicker());
    ref.listen(
      appSettingProvider.select((state) => state.showTrayTitle),
      (_, _) => _syncRuntimeTicker(),
    );
  }

  bool get _isTrafficShown =>
      ref.read(appVisibleProvider) ||
      (system.isMacOS &&
          !ref.read(safeModeProvider) &&
          ref.read(appSettingProvider).showTrayTitle);

  SetupParams get _setupParams => SetupParams(
    selectedMap: ref.read(selectedMapProvider),
    options: ref.read(coreOptionsProvider),
  );

  // The selection reaches the Core through changeProxy, not through an apply.
  SetupParams get _appliedParams =>
      _setupParams.copyWith(selectedMap: const {});

  Future<bool> fullSetup() async {
    if (!ref.read(initProvider)) return true;
    ref.read(proxiesActionProvider.notifier).cancelDelayTests();
    ref.read(delayDataSourceProvider.notifier).value = {};
    final setupResult = applyProfile(force: true);
    ref.read(logsProvider.notifier).value = FixedList(maxLogsLength);
    ref.read(requestsProvider.notifier).value = ConnectionLog(
      maxRequestsLength,
    );
    ref.read(dnsQueriesProvider.notifier).value = FixedList(
      maxDnsQueriesLength,
    );
    ref.read(dnsQueryCountProvider.notifier).value = 0;
    ref.read(requestCountProvider.notifier).value = 0;
    try {
      return await setupResult;
    } catch (e, s) {
      commonPrint.log('fullSetup ===> ${compactError(e)}, $s');
      return false;
    }
  }

  void _setLocalRunning(bool running) {
    _stopRuntimeTicker();
    if (!running) {
      _startTime = null;
      debouncer.cancel(FunctionTag.applyProfile);
      _pendingForceApply = false;
      _updateRunTime();
      return;
    }

    _startTime ??= DateTime.now();
    _updateRunTime();
    _syncRuntimeTicker();
  }

  void _syncRuntimeTicker() {
    if (_startTime == null || !_isTrafficShown) {
      _stopRuntimeTicker();
      return;
    }
    if (_runtimeTimer != null) {
      return;
    }
    _refreshRunningState();
    _runtimeTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _refreshRunningState(),
    );
  }

  void _stopRuntimeTicker() {
    _runtimeTimer?.cancel();
    _runtimeTimer = null;
  }

  // The runtime waits for its tick's traffic, so both redraw in one frame.
  void _refreshRunningState() {
    unawaited(
      ref
          .read(commonActionProvider.notifier)
          .updateTraffic()
          .whenComplete(_updateRunTime),
    );
  }

  void _updateRunTime() {
    final startTime = _startTime;
    final runTime = ref.read(runTimeProvider.notifier);
    if (startTime == null) {
      _runTimeMovedAt = null;
      runTime.value = null;
      return;
    }
    final now = DateTime.now();
    final movedAt = _runTimeMovedAt;
    // Starting sets it just before the first tick's read returns.
    if (movedAt != null && now.difference(movedAt) < _closestBeats) {
      return;
    }
    _runTimeMovedAt = now;
    runTime.value = _nextRunTime(runTime.value, now.difference(startTime));
  }

  @protected
  Future<DateTime?> serviceStartTime() async => service?.getRunTime();

  /// The tunnel's Core starts on the profile last saved for it, which pushing
  /// again only rebuilds; the app's Core missed whatever went to the tunnel. A
  /// tunnel connected from Settings joins the run.
  Future<void> adoptCore({required bool tunnel}) async {
    if (!tunnel) {
      await globalState.safeRun(() => applyProfile(force: true, silence: true));
      return;
    }
    if (!ref.read(isStartProvider)) {
      await setRunning(true);
    }
    globalState.lastConfigMd5 = await preferences.getAppliedConfigMd5();
    await globalState.safeRun(() => applyProfile(silence: true));
    await ref.read(proxiesActionProvider.notifier).updateGroups();
  }

  Future<void> initStatus() async {
    if (_initialRun == null) {
      await _restoreStatus();
    }
    Future<void>? joined;
    while (!identical(joined, _initialRun)) {
      joined = _initialRun;
      await joined;
    }
  }

  Future<void> _restoreStatus() async {
    final startTime = await serviceStartTime();
    final running = startTime?.isBeforeNow ?? false;
    final digest = running ? await preferences.getAppliedConfigMd5() : null;
    final resumeAfterUpdate = await preferences.hasResumeAfterUpdate();
    if (_initialRun != null) {
      return;
    }
    _startTime = startTime;
    if (running) {
      globalState.lastConfigMd5 = digest;
      await _run(true, initialize: true, resume: true);
    } else if (resumeAfterUpdate && _core.guardsTraffic) {
      await _resumeAfterUpdate();
    } else if (ref.read(appSettingProvider).autoRun &&
        !ref.read(appSettingProvider).protectionPaused) {
      await setRunning(true, initialize: true);
    } else {
      await globalState.safeRun(() => applyProfile(force: true));
      if (system.isDesktop && _core.guardsTraffic) {
        await globalState.safeRun(releaseKillSwitch);
      }
    }
  }

  /// A Core that died while connected left the machine blocked.
  @protected
  Future<void> releaseKillSwitch() => _core.stopListener();

  /// Owed until a run guards, since only a privileged Core lifts the block.
  Future<void> _resumeAfterUpdate() async {
    await setRunning(true, initialize: true);
    await globalState.safeRun(() async {
      if (await guardState() == GuardState.protected) {
        await preferences.clearResumeAfterUpdate();
      }
    });
  }

  @protected
  Future<GuardState> guardState() async => (await _core.getGuardStatus()).state;

  bool get wantsRunning => ref.read(isStartProvider) || _resumeOnRestart;

  /// The lost session gets no stop; work begun for the old run stops counting.
  void onCoreLost() {
    if (_startTime == null) {
      return;
    }
    _resumeOnRestart = true;
    _latestRunRequest = null;
    _setLocalRunning(false);
    ref.read(runningVpnOptionsProvider.notifier).value = null;
  }

  void resumeOnRestart() {
    _resumeOnRestart = true;
  }

  /// Connecting is what ends a pause.
  Future<void> resumeProtection() async {
    if (!ref.read(appSettingProvider).protectionPaused) return;
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(protectionPaused: false));
    await syncProtectionPaused();
  }

  @protected
  Future<void> syncProtectionPaused() =>
      ref.read(coreActionProvider.notifier).syncProtectionPaused();

  Future<bool> setRunning(bool running, {bool initialize = false}) {
    if (running && !initialize && !ref.read(initProvider)) {
      return Future.value(true);
    }
    return _run(running, initialize: running && initialize);
  }

  Future<bool> _run(
    bool running, {
    required bool initialize,
    bool resume = false,
  }) {
    final request = _RunRequest(
      running: running,
      initialize: initialize,
      resume: resume,
      previousStartTime: _startTime,
    );
    _latestRunRequest = request;
    _resumeOnRestart = false;
    if (!running || !_core.isConcord) _setLocalRunning(running);
    final starting = ref.read(runStartingProvider.notifier)..value = running;
    final task = (running ? _start(request) : _stop(request)).whenComplete(() {
      if (ref.mounted && _isCurrent(request)) starting.value = false;
    });
    if (initialize || _initialRun != null && !ref.read(initProvider)) {
      // The caller reports the outcome. Bootstrap waits for the transition to settle.
      _initialRun = task.then<void>((_) {}, onError: (Object _) {});
    }
    return task;
  }

  Future<bool> _start(_RunRequest request) async {
    if (_core.guardsTraffic && ref.read(appSettingProvider).protectionPaused) {
      await resumeProtection();
    }
    if (request.initialize || _core.isConcord) {
      var applied = false;
      try {
        applied = await applyProfile(
          force: !request.resume,
          preloadInvoke: () => _startCoreRunning(request),
        );
      } catch (error) {
        if (_isCurrent(request)) {
          dialogs.showBanner(
            userFacingErrorMessage(error, currentAppLocalizations),
            level: BannerLevel.error,
          );
        }
      }
      if (!applied && _isCurrent(request)) {
        await globalState.safeRun(
          _core.isConcord ? _failConcordStart : () => setRunning(false),
        );
      }
      if (applied &&
          _core.isConcord &&
          _isCurrent(request) &&
          _core.concordMixedPort != null) {
        _setLocalRunning(true);
      }
      return applied;
    }

    try {
      await _startCoreRunning(request);
    } catch (_) {
      _rollbackRunning(request);
      rethrow;
    }
    final applied = await inputsApplied();
    if (_isCurrent(request) && !applied) {
      applyProfileDebounce(force: true, silence: true);
    }
    return true;
  }

  /// Only the user's own stop opens a block, so a start that fails behind one
  /// stays on for its button to stop.
  Future<void> _failConcordStart() async {
    try {
      await _core.failConcordRun();
    } finally {
      _setLocalRunning(!_core.concordStopped);
      _clearTraffic();
    }
  }

  void _clearTraffic() {
    resetCoreTraffic();
    ref.read(trafficsProvider.notifier).clear();
    ref.read(totalTrafficProvider.notifier).value = const Traffic();
    ref.read(nodeSpeedsProvider.notifier).value = const {};
  }

  Future<void> _startCoreRunning(_RunRequest request) async {
    try {
      await _setCoreRunning(request);
    } catch (error) {
      if (_isCurrent(request) || !_isUnanswered(error)) {
        rethrow;
      }
    }
  }

  Future<bool> _stop(_RunRequest request) async {
    (Object, StackTrace)? unanswered;
    try {
      await _setCoreRunning(request);
    } catch (error, stackTrace) {
      if (!_isUnanswered(error)) {
        _rollbackRunning(request);
        rethrow;
      }
      unanswered = (error, stackTrace);
    }
    if (!_isCurrent(request)) {
      return true;
    }
    _clearTraffic();
    // A silent Core is gone or hung; running again would proxy traffic to it.
    if (unanswered case (final error, final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    return true;
  }

  Future<void> _setCoreRunning(_RunRequest request) {
    return _listenerScheduler.run(() async {
      if (!_isCurrent(request) ||
          request.running && ref.read(suspendProvider) ||
          (ref.read(safeModeProvider) && !_core.isConcord)) {
        return;
      }
      await _setListening(request.running);
    });
  }

  Future<void> _setListening(bool running) async {
    if (_core.isConcord) {
      await setCoreRunning(running);
      if (running && _core.concordMixedPort == null) {
        await setCoreRunning(false);
        throw const CoreMethodException(
          code: 'concord_service_fault',
          message: 'Concord has no running mixed listener',
        );
      }
      return;
    }
    final vpnOptions = await ref.read(vpnOptionsProvider.future);
    try {
      await setCoreRunning(running);
    } catch (error) {
      if (_isUnanswered(error)) {
        ref.read(runningVpnOptionsProvider.notifier).value = null;
      }
      rethrow;
    }
    ref.read(runningVpnOptionsProvider.notifier).value = running
        ? vpnOptions
        : null;
  }

  bool _isUnanswered(Object error) =>
      isUnansweredCoreError(error) ||
      error is CoreMethodException && error.code == 'service_refused';

  /// An excluded SSID parks the listener without ending the run.
  void syncSuspend() {
    debouncer.call(FunctionTag.suspend, () {
      return _listenerScheduler.run(() async {
        if (!ref.read(isStartProvider) ||
            (ref.read(safeModeProvider) && !_core.isConcord)) {
          return;
        }
        try {
          await _setListening(!ref.read(suspendProvider));
        } catch (error) {
          if (!_isUnanswered(error)) {
            rethrow;
          }
        }
      });
    });
  }

  Future<void> restartVpn() async {
    if (!ref.read(isStartProvider)) {
      return;
    }
    await setRunning(false);
    await setRunning(true);
  }

  void _rollbackRunning(_RunRequest request) {
    if (!_isCurrent(request)) {
      return;
    }
    if (_core.concordStopped) {
      _setLocalRunning(false);
      return;
    }
    _startTime = request.previousStartTime;
    _setLocalRunning(!request.running);
  }

  bool _isCurrent(_RunRequest request) => identical(_latestRunRequest, request);

  Future<void> updateConfigDebounce() async {
    debouncer.call(FunctionTag.updateConfig, updateConfig);
  }

  @protected
  Future<void> setCoreRunning(bool running) {
    return running ? _core.startListener() : _core.stopListener();
  }

  @protected
  void resetCoreTraffic() {
    _core.resetTraffic();
  }

  @visibleForTesting
  Future<void> updateConfig() async {
    await globalState.safeRun(() async {
      final patchConfig = ref.read(patchClashConfigProvider);
      final shouldContinueSetup = await requestAdmin(needsTun(patchConfig));
      if (!shouldContinueSetup) {
        await _restartCoreAfterAuthorization();
        return;
      }
      final params = _hostUpdateParams(patchConfig);
      if (system.isIOS) {
        await service?.syncUpdateParams(params);
      }
      try {
        await _core.updateConfig(params);
      } finally {
        if (_core.concordStopped) _setLocalRunning(false);
      }
    });
  }

  UpdateParams _hostUpdateParams(PatchClashConfig patchConfig) =>
      _effectivePatchConfig(patchConfig).toUpdateParams(
        authentication: ref
            .read(networkSettingProvider)
            .authentication
            .credentials,
        options: ref.read(coreOptionsProvider),
      );

  @protected
  Duration get minApplyDebounce => const Duration(seconds: 2);

  /// A push held up by a rule-set download or a Core timeout says little
  /// about the load, yet would hold back every apply after it.
  @protected
  Duration get maxApplyDebounce => const Duration(seconds: 10);

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    _pendingForceApply |= force;
    debouncer.call(
      FunctionTag.applyProfile,
      (silence) {
        final force = _pendingForceApply;
        _pendingForceApply = false;
        applyProfile(silence: silence, force: force);
      },
      args: [silence],
      duration: Duration(
        microseconds: _lastPushDuration.inMicroseconds.clamp(
          minApplyDebounce.inMicroseconds,
          maxApplyDebounce.inMicroseconds,
        ),
      ),
    );
  }

  void changeMode(Mode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
    if (mode == Mode.global) {
      ref
          .read(proxiesActionProvider.notifier)
          .updateCurrentGroupName(GroupName.GLOBAL.name);
    }
  }

  /// For leaving an editor: a profile whose inputs match the config the Core
  /// already runs is not rebuilt, which on a large profile takes a while.
  void autoApplyProfile() {
    runAfterFrame(() async {
      if (!await inputsApplied()) {
        await applyProfile();
      }
    });
  }

  void applyIfGlobalRulesUsed() {
    final profile = ref.read(currentProfileProvider);
    if (profile == null || profile.type == ProfileType.custom) {
      return;
    }
    applyProfileDebounce(silence: true);
  }

  /// Whether the Core runs what the current profile and settings make now.
  Future<bool> inputsApplied() async {
    final applied = _appliedInputs;
    if (applied == null) {
      return false;
    }
    final profileId = ref.read(currentProfileIdProvider);
    final SetupState setupState;
    try {
      setupState = await ref.read(setupStateProvider(profileId).future);
    } catch (_) {
      return false;
    }
    return applied ==
        (
          setupState,
          _effectivePatchConfig(ref.read(patchClashConfigProvider)),
          ref.read(networkSettingProvider),
          _appliedParams,
        );
  }

  // False means building the profile, the config write, or the Core setup
  // step failed; a profile that fails to build is still pushed to the Core
  // as the empty config so it never keeps serving the previous one.
  // authorizeCore failures still throw.
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _runSetup(
      force: force,
      silence: silence,
      preloadInvoke: preloadInvoke,
    );
    return result != _SetupTaskResult.failed;
  }

  Future<_SetupTaskResult> _runSetup({
    bool silence = false,
    bool force = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _setupScheduler.run(() {
      return _setupConfig(
        force: force,
        silence: silence,
        preloadInvoke: preloadInvoke,
        onUpdated: () async {
          await ref.read(proxiesActionProvider.notifier).updateGroups();
          await ref.read(providersProvider.notifier).syncProviders();
        },
      );
    });
    if (result != _SetupTaskResult.handoffToCoreRestart) {
      return result;
    }
    // Concord shows a run only once it is up, so the restart is told of one.
    if (preloadInvoke != null) resumeOnRestart();
    // Release the current serial task before restartCore reapplies the profile.
    final restarted = await _restartCoreAfterAuthorization();
    return restarted ? _SetupTaskResult.completed : _SetupTaskResult.failed;
  }

  Future<bool> _restartCoreAfterAuthorization() async {
    try {
      return await ref
          .read(coreActionProvider.notifier)
          .restartCore(relaunch: true);
    } catch (_) {
      _forgetTunAuthorization();
      rethrow;
    }
  }

  /// A restart asks first, as [_setupConfig] would before handing off to it:
  /// the apply inside the restart must not hand off to the restart it runs in.
  /// Returns whether it was granted now.
  Future<bool> _authorizeTunBeforeRestart() async {
    bool authorized() =>
        ref.read(authorizedTunEnableProvider) ==
        TunAuthorizationState.authorized;
    if (authorized() && !await coreStillAuthorized() && authorized()) {
      _forgetTunAuthorization();
    }
    return !await requestAdmin(needsTun(ref.read(patchClashConfigProvider)));
  }

  /// Another build can replace the macOS copy or a Concord Helper, which the
  /// launch then skips.
  @protected
  Future<bool> coreStillAuthorized() async =>
      !(system.isMacOS || system.hasConcordHelper) ||
      await system.checkIsAdmin();

  void _forgetTunAuthorization() {
    ref.read(authorizedTunEnableProvider.notifier).value =
        TunAuthorizationState.none;
  }

  /// With a base, [BuiltProfile.yaml] is only the overlay the Core applies.
  Future<BuiltProfile> getProfile({
    required SetupState setupState,
    required PatchClashConfig patchConfig,
  }) async {
    final profileId = setupState.profileId;
    if (profileId == null) {
      final yaml = await encodeYamlTask({
        ...inboundConfigOf(
          _core.isConcord ? _effectivePatchConfig(patchConfig) : patchConfig,
          authentication: ref
              .read(networkSettingProvider)
              .authentication
              .credentials,
        ),
        if (_core.isConcord) ...{
          ..._hostUpdateParams(
            patchConfig,
          ).concordSettings(savedProfile: false),
          'rules': const ['MATCH,REJECT'],
        },
      });
      return (
        yaml: yaml,
        md5: yaml.toMd5(),
        counts: configCountsOf(const {}),
        base: null,
      );
    }
    if (_core.isConcord) {
      return _buildConcordProfile(
        profileId,
        setupState,
        _effectivePatchConfig(patchConfig),
      );
    }
    final defaultUA = globalState.packageInfo.ua;
    final networkSetting = ref.read(
      networkSettingProvider.select(
        (state) => (
          appendSystemDns: state.appendSystemDns,
          bypassPrivateRoute: state.bypassPrivateRoute,
          authentication: state.authentication,
        ),
      ),
    );
    final appendSystemDns = networkSetting.appendSystemDns;
    final isCustom = setupState.profileType == ProfileType.custom;
    final scriptContent = isCustom ? null : await setupState.script?.content;
    final hasScript = scriptContent?.isNotEmpty == true;
    final profileBase = !isCustom && !hasScript
        ? await _core.getProfileBase(profileId)
        : null;
    Map<String, dynamic> rawConfig = isCustom
        ? {
            'proxies': appProxiesPayload(
              setupState.appProxies,
              dialers: setupState.proxyDialers,
              groups: setupState.proxyGroups,
            ),
          }
        : profileBase?.base.config ?? await _core.readConfig(profileId);
    final proxyGroups = isCustom ? setupState.proxyGroups : <ProxyGroup>[];
    final rules = isCustom ? setupState.rules : <Rule>[];
    if (hasScript) {
      rawConfig = await handleEvaluate(scriptContent!, rawConfig);
    }
    final directory = await appPath.profilesPath;
    final hasCustomExit =
        setupState.addedRules.any((rule) => rule.customExit) ||
        setupState.mitmModules.isNotEmpty;
    final injected = await _resolveInjectedProviders(
      setupState,
      proxyGroups: proxyGroups,
      rules: rules,
    );
    final res = await makeRealProfileTask(
      MakeRealProfileState(
        rules: rules,
        proxyGroups: proxyGroups,
        injectedProxyProviders: injected.proxies,
        injectedRuleProviders: injected.rules,
        profilesPath: directory,
        profileId: profileId,
        rawConfig: rawConfig,
        realPatchConfig: patchConfig,
        overrides: setupState.overrides,
        bypassPrivateRoute: networkSetting.bypassPrivateRoute,
        appendSystemDns: appendSystemDns,
        // sing-tun points the system resolver at the TUN by default with
        // auto-route everywhere but macOS, where native does it through a
        // dynamic store entry that configd drops when the Core exits.
        defaultTunDnsMode: system.isMacOS ? 'native' : null,
        addedRules: setupState.addedRules,
        defaultUA: defaultUA,
        authentication: networkSetting.authentication.credentials,
        exitTargets: setupState.exitTargets,
        outboundNames: profileBase != null && hasCustomExit
            ? await _outboundNamesOf(profileId, profileBase.base.digest)
            : null,
        defaultExitTarget: profileBase == null
            ? null
            : lastMatchTarget(profileBase.base.matchRules),
        safeMode: ref.read(safeModeProvider),
        mitmModules: setupState.mitmModules,
      ),
    );
    if (profileBase == null) {
      return (yaml: res.yaml, md5: res.md5, counts: res.counts, base: null);
    }
    final (:base, :path) = profileBase;
    return (
      yaml: res.yaml,
      md5: '${res.md5}${base.digest}'.toMd5(),
      counts: (
        groups: res.counts.groups + base.proxyGroups,
        proxies: res.counts.proxies + base.proxies,
        rules: res.counts.rules + base.rules,
      ),
      base: SetupBase(path: path, overlay: res.yaml),
    );
  }

  Future<BuiltProfile> _buildConcordProfile(
    int profileId,
    SetupState state,
    PatchClashConfig patchConfig,
  ) async {
    if (state.mitmModules.isNotEmpty) {
      throw const CoreMethodException(
        code: 'unsupported_profile',
        message: 'Concord does not support app-managed MITM modules yet',
      );
    }
    final custom = state.profileType == ProfileType.custom;
    final script = custom ? null : await state.script?.content;
    final generated = custom || script?.isNotEmpty == true;
    final saved = generated ? null : await _core.getProfileBase(profileId);
    final overlay = custom
        ? <String, dynamic>{
            'proxies': appProxiesPayload(
              state.appProxies,
              dialers: state.proxyDialers,
              groups: state.proxyGroups,
            ),
            'proxy-groups': state.proxyGroups
                .map((group) => group.definition)
                .toList(),
            'rules': state.rules.map((rule) => rule.rawValue).toList(),
          }
        : generated
        ? await handleEvaluate(script!, await _core.readConfig(profileId))
        : <String, dynamic>{
            for (final MapEntry(:key, :value) in saved!.base.config.entries)
              if (value != null && key != 'rules') key: value,
          };
    for (final key in const [
      'tunnels',
      'ss-config',
      'vmess-config',
      'tuic-server',
      'iptables',
    ]) {
      if (overlay[key] case final value?
          when value != '' &&
              !(value is Iterable && value.isEmpty) &&
              !(value is Map && value.isEmpty)) {
        throw CoreMethodException(
          code: 'unsupported_profile',
          message: 'Concord desktop does not activate $key from a profile',
        );
      }
    }
    final authentication = ref
        .read(networkSettingProvider)
        .authentication
        .credentials;
    overlay.addAll({
      ...inboundConfigOf(patchConfig, authentication: authentication),
      ..._hostUpdateParams(patchConfig).concordSettings(savedProfile: true),
      'bind-address': '127.0.0.1',
      'external-controller-tls': '',
      'external-controller-unix': '',
      'external-controller-pipe': '',
      'external-ui': '',
      'external-ui-url': '',
    });
    for (final (key, overrides) in [
      (
        'dns',
        state.overrides.dns.overrideJson(state.overrides.dnsOverrideKeys),
      ),
      (
        'ntp',
        state.overrides.ntp.overrideJson(state.overrides.ntpOverrideKeys),
      ),
      (
        'sniffer',
        state.overrides.sniffer.overrideJson(
          state.overrides.snifferOverrideKeys,
        ),
      ),
    ]) {
      if (overrides.isNotEmpty) {
        overlay[key] = {
          if (overlay[key] case final Map original) ...original,
          ...overrides,
        };
      }
    }
    if (overlay['listeners'] case final List listeners) {
      overlay['listeners'] = [
        for (final listener in listeners)
          if (listener is Map)
            {...listener, 'listen': '127.0.0.1'}
          else
            listener,
      ];
    }
    if (overlay['dns'] case final Map dns) {
      if (dns['listen'] case final String listen when listen.isNotEmpty) {
        final port = int.tryParse(listen.split(':').last);
        if (port == null || port < 1 || port > 65535) {
          throw const CoreMethodException(
            code: 'invalid_profile',
            message: 'Concord profile DNS listener needs a valid port',
          );
        }
        overlay['dns'] = {...dns, 'listen': '127.0.0.1:$port'};
      }
    }
    final injected = await _resolveInjectedProviders(
      state,
      proxyGroups: custom ? state.proxyGroups : const [],
      rules: [...state.rules, ...state.addedRules],
    );
    for (final (section, providers) in [
      ('proxy-providers', injected.proxies),
      ('rule-providers', injected.rules),
    ]) {
      if (providers.isNotEmpty) {
        overlay[section] = {
          if (overlay[section] case final Map existing) ...existing,
          ...providers,
        };
      }
    }
    for (final (section, folder) in [
      ('proxy-providers', proxiesProviderDirectoryName),
      ('rule-providers', rulesProviderDirectoryName),
    ]) {
      if (overlay[section] case final Map providers) {
        final confined = <String, dynamic>{};
        final home = await appPath.homeDirPath;
        final directory = await appPath.getProviderDirPath(profileId, folder);
        for (final MapEntry(:key, :value) in providers.entries) {
          if (value is! Map) {
            confined[key as String] = value;
            continue;
          }
          final provider = Map<String, dynamic>.from(value);
          if (provider['type'] == 'http') {
            provider['path'] = join(
              directory,
              '$key@${provider['url']}'.toMd5(),
            );
          } else if ((provider['type'], provider['path']) case (
            'file',
            final String path,
          )) {
            final local = normalize(join(home, path));
            if (!isWithin(home, local) ||
                !isWithin(
                  await Directory(home).resolveSymbolicLinks(),
                  await File(local).resolveSymbolicLinks(),
                )) {
              throw CoreMethodException(
                code: 'unsupported_profile',
                message:
                    '$section.$key must use a file inside the Concord data directory',
              );
            }
            provider['path'] = local;
          }
          confined[key as String] = provider;
        }
        overlay[section] = confined;
      }
    }
    final generatedRules = (overlay['rules'] as List? ?? const [])
        .cast<String>();
    if (state.addedRules.isNotEmpty) {
      final hasCustomExit = state.addedRules.any((rule) => rule.customExit);
      final resolveExit = exitTargetResolver(
        targets: state.exitTargets,
        outbounds: !hasCustomExit
            ? const {}
            : saved == null
            ? outboundNamesOf(overlay)
            : await _outboundNamesOf(profileId, saved.base.digest),
        fallback:
            lastMatchTarget(saved?.base.matchRules ?? generatedRules) ??
            RuleTarget.REJECT.value,
      );
      overlay['rules'] = [
        for (final rule in state.addedRules)
          (rule.customExit && rule.ruleTarget != null
                  ? rule.copyWith(ruleTarget: resolveExit(rule.ruleTarget!))
                  : rule)
              .rawValue,
        ...generatedRules,
      ];
    }
    final yaml = await encodeYamlTask(overlay);
    return (
      yaml: yaml,
      md5: '$profileId:${yaml.toMd5()}:${saved?.base.digest ?? ''}'.toMd5(),
      counts: saved == null
          ? configCountsOf(overlay)
          : (
              groups: saved.base.proxyGroups,
              proxies: saved.base.proxies,
              rules: saved.base.rules + state.addedRules.length,
            ),
      base: SetupBase(
        path: saved?.path ?? await appPath.getProfilePath(profileId.toString()),
        overlay: yaml,
        generated: generated ? true : null,
      ),
    );
  }

  Future<Set<String>> _outboundNamesOf(int profileId, String digest) async {
    final cached = _outboundNames;
    if (cached != null && cached.digest == digest) {
      return cached.names;
    }
    final outbounds = await _core.getProfileOutbounds(profileId);
    final names = outboundNamesOf(outbounds);
    _outboundNames = (digest: digest, names: names);
    return names;
  }

  /// Only what the custom profile actually references is injected, so an
  /// app-level provider costs nothing in the profiles that never name it.
  Future<({Map<String, dynamic> proxies, Map<String, dynamic> rules})>
  _resolveInjectedProviders(
    SetupState setupState, {
    required List<ProxyGroup> proxyGroups,
    required List<Rule> rules,
  }) async {
    final usedProxyProviders = <String>{
      for (final proxyGroup in proxyGroups) ...?proxyGroup.use,
    };
    final usedRuleProviders = <String>{
      for (final rule in rules) ...rule.ruleSets,
      if (setupState.profileType == ProfileType.custom)
        ...setupState.overrides.ruleSets,
    };
    if (usedProxyProviders.isEmpty && usedRuleProviders.isEmpty) {
      return (
        proxies: const <String, dynamic>{},
        rules: const <String, dynamic>{},
      );
    }
    final options = setupState.overrides.proxyProviders;
    final proxies = <String, dynamic>{};
    for (final entry in setupState.profileProviders.entries) {
      if (!usedProxyProviders.contains(entry.key)) {
        continue;
      }
      proxies[entry.key] = {
        'type': 'file',
        'path': await appPath.getProfilePath(entry.value.toString()),
        ...?options[entry.key]?.definition,
      };
    }
    final clashProvidersAction = ref.read(
      clashProvidersActionProvider.notifier,
    );
    final ruleProviders = <String, dynamic>{};
    for (final provider in setupState.clashProviders) {
      if (!usedRuleProviders.contains(provider.label)) {
        continue;
      }
      final prepared = await clashProvidersAction.prepare(provider);
      ruleProviders[prepared.label] = prepared.definition(
        await prepared.corePath,
      );
    }
    return (proxies: proxies, rules: ruleProviders);
  }

  Future<String> getProfileWithId(int profileId) async {
    try {
      final setupState = await ref.read(setupStateProvider(profileId).future);
      final patchClashConfig = ref.read(patchClashConfigProvider);
      final res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
      );
      return switch (res.base) {
        final base? => await _core.buildProfile(base),
        null => res.yaml,
      };
    } catch (e) {
      dialogs.showBanner(e.toString(), level: BannerLevel.error);
    }
    return '';
  }

  PatchClashConfig _effectivePatchConfig(PatchClashConfig patchConfig) {
    final authorized =
        ref.read(authorizedTunEnableProvider) ==
        TunAuthorizationState.authorized;
    if (_core.isConcord) {
      return patchConfig.copyWith(
        tun: patchConfig.tun.copyWith(enable: coreForcesTun && authorized),
        allowLan: false,
        port: 0,
        socksPort: 0,
        redirPort: 0,
        tproxyPort: 0,
        externalController: ExternalControllerStatus.close,
        secret: '',
      );
    }
    if (ref.read(safeModeProvider)) {
      return patchConfig.copyWith(
        tun: patchConfig.tun.copyWith(enable: false),
        externalController: ExternalControllerStatus.close,
      );
    }
    return patchConfig.copyWith(
      tun: patchConfig.tun.copyWith(
        enable: needsTun(patchConfig) && authorized,
      ),
      externalController: patchConfig.secret.isEmpty
          ? ExternalControllerStatus.close
          : patchConfig.externalController,
    );
  }

  @protected
  Future<AuthorizeCode> authorizeCore() {
    return system.authorizeCore(
      prompt: currentAppLocalizations.coreAuthorizePrompt,
    );
  }

  /// The desktop Core opens TUN whatever the setting says (`core/lockdown.go`).
  @protected
  bool get coreForcesTun => system.isDesktop && _core.guardsTraffic;

  @visibleForTesting
  bool needsTun(PatchClashConfig patchConfig) =>
      coreForcesTun || !_core.isConcord && patchConfig.tun.enable;

  Future<void> reauthorizeCore() async {
    if (!_core.guardsTraffic || ref.read(safeModeProvider) || _authorizing) {
      return;
    }
    await globalState.safeRun(() async {
      _forgetTunAuthorization();
      await requestAdmin(needsTun(ref.read(patchClashConfigProvider)));
      if (ref.read(authorizedTunEnableProvider) !=
          TunAuthorizationState.authorized) {
        return;
      }
      await _restartCoreAfterAuthorization();
      // A profile that fails to apply leaves the Core privileged all the same.
      if (ref.read(coreStatusProvider) != CoreStatus.connected) return;
      if (system.isDesktop && !wantsRunning) {
        await releaseKillSwitch();
      } else if (await guardState() != GuardState.protected) {
        return;
      }
      await preferences.clearResumeAfterUpdate();
    });
  }

  @visibleForTesting
  Future<bool> requestAdmin(bool enableTun) async {
    if (!enableTun || ref.read(safeModeProvider)) {
      return true;
    }
    final authorizationState = ref.read(authorizedTunEnableProvider);
    if (authorizationState != TunAuthorizationState.none) {
      return true;
    }

    final authorizationNotifier = ref.read(
      authorizedTunEnableProvider.notifier,
    );
    authorizationNotifier.value = TunAuthorizationState.unauthorized;

    final AuthorizeCode code;
    _authorizing = true;
    try {
      code = await authorizeCore();
    } catch (_) {
      authorizationNotifier.value = TunAuthorizationState.none;
      rethrow;
    } finally {
      _authorizing = false;
    }

    switch (code) {
      case AuthorizeCode.success:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return false;
      case AuthorizeCode.none:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return true;
      case AuthorizeCode.error:
        dialogs.showBanner(
          currentAppLocalizations.tunAuthorizationFailed,
          level: BannerLevel.error,
          onTap: () => unawaited(reauthorizeCore()),
        );
        return true;
      case AuthorizeCode.notAdmin ||
          AuthorizeCode.notInApplications ||
          AuthorizeCode.unavailable:
        final state = switch (code) {
          AuthorizeCode.notAdmin => TunAuthorizationState.notAdmin,
          AuthorizeCode.notInApplications =>
            TunAuthorizationState.notInApplications,
          _ => TunAuthorizationState.unavailable,
        };
        authorizationNotifier.value = state;
        if (state.blocker(currentAppLocalizations) case final reason?) {
          dialogs.showBanner(reason, level: BannerLevel.error);
        }
        return true;
    }
  }

  /// An empty profile list is left alone: it is the first-run state, and it is
  /// what the profile stream holds before its first emission.
  @visibleForTesting
  Profile? recoverMissingProfile() {
    final profileId = ref.read(currentProfileIdProvider);
    if (profileId == null) return null;
    final profiles = ref.read(profilesProvider);
    if (profiles.isEmpty) return null;
    final fallback = profiles.first;
    commonPrint.log(
      'profile $profileId is missing, falling back to ${fallback.id}',
      logLevel: LogLevel.warning,
    );
    ref.read(currentProfileIdProvider.notifier).value = fallback.id;
    return fallback;
  }

  Future<_SetupTaskResult> _setupConfig({
    bool force = false,
    bool silence = false,
    Future<void> Function()? preloadInvoke,
    FutureOr Function()? onUpdated,
  }) async {
    var profile = ref.read(currentProfileProvider) ?? recoverMissingProfile();
    // A refresh failure is surfaced by safeRun; setup keeps the old profile.
    final nextProfile = _core.isConcord
        ? null
        : await globalState.safeRun(
            () => profile?.checkAndUpdateAndCopy(
              validate: (path, key) => _core.validateProfile(path, key),
            ),
          );
    if (nextProfile != null) {
      profile = nextProfile;
      ref.read(profilesProvider.notifier).put(nextProfile);
    }
    commonPrint.log('setup ===> ${profile?.realLabel}');
    final patchConfig = ref.read(patchClashConfigProvider);
    final shouldContinueSetup = await requestAdmin(needsTun(patchConfig));
    if (!shouldContinueSetup) {
      return _SetupTaskResult.handoffToCoreRestart;
    }
    final pushWatch = Stopwatch()..start();
    final realPatchConfig = _effectivePatchConfig(patchConfig);
    final networkSetting = ref.read(networkSettingProvider);
    SetupState? setupState;
    final realProfile = await globalState.safeRun(() async {
      final state = await ref.read(setupStateProvider(profile?.id).future);
      setupState = state;
      return getProfile(setupState: state, patchConfig: realPatchConfig);
    }, title: 'build profile');
    final profileFailed = realProfile == null;
    if (_core.isConcord && profile?.id != ref.read(currentProfileIdProvider)) {
      return _SetupTaskResult.failed;
    }
    final setupParams = _setupParams.copyWith(base: realProfile?.base);
    final inputs = switch (setupState) {
      final state? when !profileFailed => (
        state,
        realPatchConfig,
        networkSetting,
        _appliedParams,
      ),
      _ => null,
    };
    final yamlString = realProfile?.yaml ?? '';
    final yamlMd5 = realProfile?.md5 ?? '';
    final startAfterApply = preloadInvoke == null || !_core.isConcord
        ? preloadInvoke
        : () {
            if (profile?.id != ref.read(currentProfileIdProvider)) {
              throw const CoreMethodException(
                code: 'core_unavailable',
                message: 'The selected Concord profile changed during setup',
              );
            }
            return preloadInvoke();
          };
    if (!profileFailed && yamlMd5 == globalState.lastConfigMd5 && !force) {
      _appliedInputs = inputs;
      globalState.lastConfigCounts = realProfile.counts;
      await startAfterApply?.call();
      return _SetupTaskResult.completed;
    }
    // Go answers a config it rejects by running its built-in default, which
    // has no proxies, so until this push succeeds no applied config is known.
    _appliedInputs = null;
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    if (system.isMobile) {
      await ref.read(vpnOptionsProvider.future);
      final sharedState = ref.read(sharedStateProvider);
      await preferences.saveShareState(sharedState);
      await preferences.saveAppliedConfigMd5(null);
      if (system.isIOS) {
        await service?.syncState(sharedState);
      }
    }
    // Recaptured so _start's catch can roll back after safeRun swallows it.
    (Object, StackTrace)? handoffFailure;
    var setupFailed = false;
    await globalState.loadingRun(
      () async {
        try {
          if (profileFailed && _core.isConcord) {
            try {
              await _core.failConcordRun();
            } finally {
              if (_core.concordStopped) _setLocalRunning(false);
              ref.read(groupsProvider.notifier).value = [];
            }
            setupFailed = true;
            return;
          }
          if (setupParams.base == null) {
            final configFilePath = await appPath.configFilePath;
            await File(configFilePath).writeAsStringAtomically(yamlString);
          }
          final profileId = profile?.id;
          if (profileId != null) {
            // A Core that ran elevated may have left these root-owned; it
            // reclaims them once it runs elevated again, so the config goes on.
            try {
              await appPath.ensureProviderDirs(profileId);
            } on FileSystemException catch (error) {
              commonPrint.log(
                'provider directories unavailable: ${compactError(error)}',
                logLevel: LogLevel.warning,
              );
            }
          }
          try {
            await _core.setupConfig(
              params: setupParams,
              preloadInvoke: startAfterApply,
            );
          } on CoreMethodException catch (error) {
            if (error.code != 'config_rejected') {
              rethrow;
            }
            globalState.lastConfigCounts = configCountsOf(const {});
            await globalState.safeRun(() => onUpdated?.call());
            throw MessageException(error.message);
          }
        } catch (e, s) {
          if (_core.isConcord && _core.concordMixedPort == null) {
            if (_core.concordStopped) _setLocalRunning(false);
            ref.read(groupsProvider.notifier).value = [];
          }
          setupFailed = true;
          if (preloadInvoke != null) {
            handoffFailure = (e, s);
          } else if (_core.isConcord) {
            dialogs.showBanner(
              userFacingErrorMessage(e, currentAppLocalizations),
              level: BannerLevel.error,
            );
          }
          rethrow;
        }
        globalState.lastConfigMd5 = yamlMd5;
        ref.invalidate(activeRulesProvider);
        globalState.lastConfigCounts =
            realProfile?.counts ?? configCountsOf(const {});
        _appliedInputs = inputs;
        if (system.isMobile) {
          await preferences.saveAppliedConfigMd5(yamlMd5);
        }
        await onUpdated?.call();
      },
      silence: true,
      tag: !silence ? LoadingTag.proxies : null,
    );
    _lastPushDuration = pushWatch.elapsed;
    if (handoffFailure != null) {
      Error.throwWithStackTrace(handoffFailure!.$1, handoffFailure!.$2);
    }
    if (setupFailed || profileFailed) {
      return _SetupTaskResult.failed;
    }
    return _SetupTaskResult.completed;
  }
}
