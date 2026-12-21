import 'dart:async';
import 'dart:io' show ProcessResult;
import 'dart:ui' show Brightness, Color;

import 'package:fl_clash/common/app_ports.dart';
import 'package:fl_clash/common/app_update.dart';
import 'package:fl_clash/common/preferences.dart';
import 'package:fl_clash/common/provider_reader.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/wsl.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/actions/system_exit.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/preferences.dart';

class TestSystemAction extends SystemAction {
  final List<String> calls = [];
  final List<bool> cleanupNeedSave = [];
  Completer<void>? closeCoreGate;
  Object? cleanupError;
  Duration watchdog = const Duration(hours: 1);

  @override
  Duration get exitWatchdogDuration => watchdog;

  @override
  Future<void> cleanupExitResources(bool needSave) async {
    calls.add('cleanup');
    cleanupNeedSave.add(needSave);
    final error = cleanupError;
    if (error != null) {
      Error.throwWithStackTrace(error, StackTrace.current);
    }
  }

  @override
  Future<void> closeWindow() async => calls.add('window');

  @override
  Future<void> closeCore() async {
    calls.add('core');
    final gate = closeCoreGate;
    if (gate != null) {
      await gate.future;
    }
  }

  @override
  Future<void> exitApplication() async => calls.add('exit');
}

class _ConfirmingSystemAction extends TestSystemAction {
  bool? answer;
  int asked = 0;
  Completer<bool?>? pending;
  bool blocks = true;
  bool closeEchoes = false;
  StrictChoice? strictChoice;
  int strictAsked = 0;
  bool allowed = false;
  final allowCalls = <bool>[];

  @override
  bool get quitOpensTheBlock => blocks;

  @override
  Future<StrictChoice?> showStrictQuitChoice() async {
    strictAsked++;
    return strictChoice;
  }

  @override
  Future<bool> allowDirect({required bool stopFirst}) async {
    allowCalls.add(stopFirst);
    return allowed;
  }

  /// The platform answers a window close with a close event, as a click does.
  @override
  Future<void> closeWindow() async {
    await super.closeWindow();
    if (closeEchoes) unawaited(handleClose());
  }

  @override
  Future<bool?> showExitConfirmation() async {
    asked++;
    final gate = pending;
    return gate != null ? gate.future : answer;
  }
}

class _HandingOverCommonAction extends CommonAction {
  final handover = Completer<bool>();
  int installs = 0;

  @override
  Future<bool> startInstall(
    UpdateReady download, {
    required bool relaunch,
    required bool unattended,
  }) {
    installs++;
    return handover.future;
  }
}

/// One WSL VM running in [mode], or none while it is null.
class _WslSystemAction extends TestSystemAction {
  String? mode;
  bool? answer;
  GuardStatus status = const GuardStatus(wsl: wslCovered, wslPinnedAt: 1);
  bool stops = true;
  bool unanswered = false;
  int asked = 0;
  int outdated = 0;
  final List<List<String>> wslCalls = [];

  @override
  Future<GuardStatus> wslGuardStatus() async => status;

  @override
  Wsl get wsl => Wsl(
    run: (tool, arguments) async {
      wslCalls.add(arguments);
      if (unanswered) return ProcessResult(0, 1, '', '');
      if (arguments.first == '--shutdown' && stops) mode = null;
      final out = switch ((tool, arguments.first)) {
        (WslTool.tasklist, _) when mode != null => '"vmmemWSL","4321"\r\n',
        (WslTool.wsl, '--list') when mode != null => 'Ubuntu\n',
        (WslTool.wsl, '--distribution') => '$mode\n',
        _ => '',
      };
      return ProcessResult(0, 0, out, '');
    },
  );

  @override
  Future<bool?> showWslRestart() async {
    asked++;
    return answer;
  }

  @override
  Future<void> showWslOutdated() async => outdated++;
}

class _MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

class _KillSwitchSystemAction extends SystemAction {
  int releases = 0;

  @override
  Future<void> cleanupExitResources(bool needSave) async {}

  @override
  Future<void> closeWindow() async {}

  @override
  Future<void> releaseKillSwitch() async => releases++;

  @override
  Future<void> exitApplication() async {}
}

class _PersistenceSystemAction extends SystemAction {
  Future<void> persist() => savePreferences();
}

class _GeometryWindowPort implements WindowPort {
  final WindowProps geometry;
  final Error? error;
  int hidden = 0;
  int minimized = 0;

  _GeometryWindowPort(this.geometry, {this.error});

  @override
  Future<void> Function()? beforeHide;

  @override
  Future<WindowProps?> captureNormalGeometry(WindowProps current) async {
    final failure = error;
    if (failure != null) {
      throw failure;
    }
    return geometry;
  }

  @override
  Future<double?> setBlur({
    required bool enabled,
    required Brightness brightness,
    required Color tint,
  }) async => null;

  @override
  Future<void> close() async {}

  @override
  void forceExit() {}

  @override
  Future<void> hide() async => hidden++;

  @override
  Future<void> minimize() async => minimized++;

  @override
  Future<void> toggle() async {}

  @override
  Future<void> show() async {}
}

class _FakeTrayPort implements TrayPort {
  _FakeTrayPort({required this.hostAvailable});

  bool hostAvailable;

  @override
  Future<bool> hasHost() async => hostAvailable;

  @override
  Future<void> shutdown() async {}

  @override
  Future<void> update({
    required TrayState trayState,
    required Traffic traffic,
    required ProviderReader read,
  }) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('coalesces repeated exit requests and runs cleanup once', () async {
    final closeCoreCompleter = Completer<void>();
    final calls = <String>[];
    final coordinator = SystemExitCoordinator(
      watchdogDuration: const Duration(hours: 1),
      closeWindow: () async => calls.add('window'),
      closeCore: () async {
        calls.add('core');
        await closeCoreCompleter.future;
      },
      exitApplication: () async => calls.add('exit'),
    );

    final first = coordinator.exit(cleanup: () async => calls.add('cleanup'));
    final second = coordinator.exit(
      cleanup: () async => calls.add('unexpected cleanup'),
    );
    await Future<void>.delayed(Duration.zero);

    expect(identical(first, second), isTrue);
    expect(calls, ['cleanup', 'window', 'core']);

    closeCoreCompleter.complete();
    await Future.wait([first, second]);

    expect(calls, ['cleanup', 'window', 'core', 'exit']);
  });

  test('watchdog and normal completion share one application exit', () async {
    final closeCoreCompleter = Completer<void>();
    var exitCount = 0;
    final coordinator = SystemExitCoordinator(
      watchdogDuration: const Duration(milliseconds: 1),
      closeWindow: () async {},
      closeCore: () => closeCoreCompleter.future,
      exitApplication: () async => exitCount++,
    );

    final operation = coordinator.exit(cleanup: () async {});
    await Future<void>.delayed(const Duration(milliseconds: 10));

    expect(exitCount, 1);
    closeCoreCompleter.complete();
    await operation;
    expect(exitCount, 1);
  });

  test('cleanup failure does not skip window or Core shutdown', () async {
    final calls = <String>[];
    final coordinator = SystemExitCoordinator(
      watchdogDuration: const Duration(hours: 1),
      closeWindow: () async => calls.add('window'),
      closeCore: () async => calls.add('core'),
      exitApplication: () async => calls.add('exit'),
    );

    await expectLater(
      coordinator.exit(
        cleanup: () async {
          calls.add('cleanup');
          throw StateError('cleanup failed');
        },
      ),
      throwsStateError,
    );

    expect(calls, ['cleanup', 'window', 'core', 'exit']);
  });

  group('SystemAction exit orchestration', () {
    late TestSystemAction action;
    late ProviderContainer container;

    setUp(() {
      action = TestSystemAction();
      container = ProviderContainer(
        overrides: [systemActionProvider.overrideWith(() => action)],
      );
      globalState.container = container;
      container.read(systemActionProvider.notifier);
    });

    tearDown(() {
      final gate = action.closeCoreGate;
      if (gate != null && !gate.isCompleted) {
        gate.complete();
      }
      container.dispose();
    });

    SystemAction notifier() => container.read(systemActionProvider.notifier);

    test('runs cleanup, window, Core and application exit in order', () async {
      await notifier().handleExit();

      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
      expect(action.cleanupNeedSave, [true]);
    });

    test('forwards an explicit save opt-out to resource cleanup', () async {
      await notifier().handleExit(false);

      expect(action.cleanupNeedSave, [false]);
    });

    test('concurrent exit requests share one shutdown', () async {
      action.closeCoreGate = Completer<void>();

      final first = notifier().handleExit();
      final second = notifier().handleExit(true);
      await Future<void>.delayed(Duration.zero);

      expect(action.calls, ['cleanup', 'window', 'core']);

      action.closeCoreGate!.complete();
      await Future.wait([first, second]);

      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
      expect(action.cleanupNeedSave, [true]);
    });

    test('a later exit request never restarts a finished shutdown', () async {
      await notifier().handleExit();
      await notifier().handleExit();

      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test(
      'the watchdog exits the application when Core shutdown hangs',
      () async {
        action.watchdog = const Duration(milliseconds: 1);
        action.closeCoreGate = Completer<void>();

        final operation = notifier().handleExit();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(action.calls, ['cleanup', 'window', 'core', 'exit']);

        action.closeCoreGate!.complete();
        await operation;

        expect(
          action.calls.where((call) => call == 'exit').length,
          1,
          reason: 'the watchdog and normal completion share one exit',
        );
      },
    );

    test('a cleanup failure still closes the window, Core and app', () async {
      action.cleanupError = StateError('cleanup failed');

      await expectLater(notifier().handleExit(), throwsStateError);

      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });
  });

  group('SystemAction exit for an update', () {
    late _KillSwitchSystemAction action;
    late _MockCoreHandlerInterface core;

    setUp(() async {
      await mockPreferences();
      action = _KillSwitchSystemAction();
      core = _MockCoreHandlerInterface();
      when(core.close).thenAnswer(
        (_) async => const CoreLifecycleResult(
          revision: 0,
          outcome: CoreLifecycleOutcome.applied,
        ),
      );
    });

    SystemAction notifier({required bool running, bool strict = false}) {
      final container = ProviderContainer(
        overrides: [
          systemActionProvider.overrideWith(() => action),
          coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
          isStartProvider.overrideWithValue(running),
          strictHoldsProvider.overrideWithValue(strict),
        ],
      );
      addTearDown(container.dispose);
      globalState.container = container;
      return container.read(systemActionProvider.notifier);
    }

    test('keeps a run blocked and resumes it after the relaunch', () async {
      await notifier(running: true).exitForUpdate();

      verify(core.close).called(1);
      expect(action.releases, 0);
      expect(await preferences.hasResumeAfterUpdate(), isTrue);
    });

    test('releases the block when nothing was running', () async {
      await notifier(running: false).exitForUpdate();

      expect(action.releases, 1);
      expect(await preferences.hasResumeAfterUpdate(), isFalse);
    });

    test('a plain exit still releases a run', () async {
      await notifier(running: true).handleExit();

      expect(action.releases, 1);
      expect(await preferences.hasResumeAfterUpdate(), isFalse);
    });

    test('strict mode leaves a stopped machine as it stands', () async {
      await notifier(running: false, strict: true).handleExit();

      verify(core.close).called(1);
      expect(action.releases, 0);
    });

    test('strict mode still stops a run, which holds the block', () async {
      await notifier(running: true, strict: true).handleExit();

      expect(action.releases, 1);
    });
  });

  group('SystemAction quit the user asks for', () {
    late _ConfirmingSystemAction action;

    SystemAction notifier({
      bool running = true,
      bool paused = false,
      bool strict = false,
      bool opened = false,
      CommonAction? common,
    }) {
      action = _ConfirmingSystemAction();
      final container = ProviderContainer(
        overrides: [
          systemActionProvider.overrideWith(() => action),
          isStartProvider.overrideWithValue(running),
          strictHoldsProvider.overrideWithValue(strict),
          strictOpenedProvider.overrideWithValue(opened),
          if (common != null) commonActionProvider.overrideWith(() => common),
        ],
      );
      addTearDown(container.dispose);
      globalState.container = container;
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(protectionPaused: paused));
      return container.read(systemActionProvider.notifier);
    }

    test('a declined confirmation keeps a run going', () async {
      final systemAction = notifier();
      action.answer = false;

      await systemAction.requestExit();

      expect(action.asked, 1);
      expect(action.calls, isEmpty);
    });

    test('a confirmed quit exits', () async {
      final systemAction = notifier();
      action.answer = true;

      await systemAction.requestExit();

      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('nothing to open quits without asking', () async {
      for (final (running, paused) in [(false, false), (true, true)]) {
        await notifier(running: running, paused: paused).requestExit();

        expect(action.asked, 0);
        expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
      }
    });

    test('a platform without a kill switch quits without asking', () async {
      final systemAction = notifier();
      action.blocks = false;

      await systemAction.requestExit();

      expect(action.asked, 0);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('the close a quitting window raises does not ask again', () async {
      final systemAction = notifier();
      action
        ..answer = true
        ..closeEchoes = true;
      globalState.container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(minimizeOnExit: false));

      await systemAction.requestExit();
      await pumpEventQueue();

      expect(action.asked, 1);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test(
      'strict mode can quit keeping the block, with nobody to ask',
      () async {
        final systemAction = notifier(strict: true);
        action.strictChoice = StrictChoice.keepBlocked;

        await systemAction.requestExit();

        expect(action.strictAsked, 1);
        expect(action.asked, 0);
        expect(action.allowCalls, isEmpty);
        expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
      },
    );

    test('strict mode quits with direct access only once allowed', () async {
      final systemAction = notifier(strict: true);
      action.strictChoice = StrictChoice.allowDirect;

      await systemAction.requestExit();

      expect(action.allowCalls, [true]);
      expect(action.calls, isEmpty);

      action.allowed = true;
      await systemAction.requestExit();

      expect(action.allowCalls, [true, true]);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('strict mode asks a stopped run too, with nothing to stop', () async {
      final systemAction = notifier(running: false, strict: true);
      action
        ..strictChoice = StrictChoice.allowDirect
        ..allowed = true;

      await systemAction.requestExit();

      expect(action.allowCalls, [false]);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('a cancelled strict quit stays', () async {
      await notifier(strict: true).requestExit();

      expect(action.strictAsked, 1);
      expect(action.calls, isEmpty);
    });

    test('strict mode quits without asking once traffic is let out', () async {
      await notifier(running: false, strict: true, opened: true).requestExit();

      expect(action.strictAsked, 0);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('a second quit while asking shares the one dialog', () async {
      final systemAction = notifier();
      final gate = action.pending = Completer<bool?>();

      final first = systemAction.requestExit();
      final second = systemAction.requestExit();
      gate.complete(true);
      await Future.wait([first, second]);

      expect(action.asked, 1);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test('a second quit waits while the update is handed over', () async {
      final common = _HandingOverCommonAction();
      final systemAction = notifier(common: common);
      final container = globalState.container;
      container.read(commonActionProvider);
      container.read(updateDownloadStateProvider.notifier).value =
          const UpdateReady('v9.9.9', 'setup.exe');
      common.deferUpdateToExit();
      action.answer = true;

      final first = systemAction.requestExit();
      await pumpEventQueue();
      final second = systemAction.requestExit();
      await pumpEventQueue();

      expect(action.asked, 1);
      expect(action.calls, isEmpty);

      common.handover.complete(true);
      await Future.wait([first, second]);

      expect(common.installs, 1);
      expect(action.calls, ['cleanup', 'window', 'core', 'exit']);
    });

    test(
      'clearing data during a handover keeps the quit from saving',
      () async {
        final common = _HandingOverCommonAction();
        final systemAction = notifier(common: common);
        final container = globalState.container;
        container.read(commonActionProvider);
        container.read(updateDownloadStateProvider.notifier).value =
            const UpdateReady('v9.9.9', 'setup.exe');
        common.deferUpdateToExit();
        action.answer = true;

        final quit = systemAction.requestExit();
        await pumpEventQueue();
        final cleared = systemAction.handleExit(false);
        common.handover.complete(true);
        await Future.wait([quit, cleared]);

        expect(action.cleanupNeedSave, [false]);
      },
    );
  }, skip: system.isDesktop ? false : 'desktop only');

  group('SystemAction WSL restart offer', () {
    late _WslSystemAction action;
    late ProviderContainer container;

    SystemAction notifier(String? mode, {bool? answer}) {
      action = _WslSystemAction()
        ..mode = mode
        ..answer = answer;
      container = ProviderContainer(
        overrides: [systemActionProvider.overrideWith(() => action)],
      );
      addTearDown(container.dispose);
      return container.read(systemActionProvider.notifier);
    }

    test(
      'a guest still in NAT is offered a restart that shuts WSL down',
      () async {
        await notifier('nat', answer: true).offerWslRestart();

        expect(action.asked, 1);
        expect(action.wslCalls, anyElement(equals(['--shutdown'])));
        expect(action.mode, isNull);
      },
    );

    test('a restart WSL did not finish is offered again', () async {
      final systemAction = notifier('nat', answer: true);
      action.stops = false;

      await systemAction.offerWslRestart();
      await systemAction.offerWslRestart();

      expect(action.asked, 2);
    });

    test('a WSL that did not answer is asked at the next engage', () async {
      final systemAction = notifier('nat', answer: false);
      action.unanswered = true;

      await systemAction.offerWslRestart();
      expect(action.asked, 0);

      action.unanswered = false;
      await systemAction.offerWslRestart();
      expect(action.asked, 1);
    });

    test('a mode pinned before this boot is not probed', () async {
      final systemAction = notifier('nat', answer: true);
      action.status = const GuardStatus(wsl: wslCovered);

      await systemAction.offerWslRestart();

      expect(action.wslCalls, isEmpty);
      expect(action.asked, 0);
    });

    test('an outdated WSL is told to update, once', () async {
      final systemAction = notifier('nat', answer: true);
      action.status = const GuardStatus(wsl: wslOutdated);

      await systemAction.offerWslRestart();
      await systemAction.offerWslRestart();

      expect(action.outdated, 1);
      expect(action.asked, 0);
      expect(container.read(wslCoverageProvider), wslOutdated);
    });

    test(
      'a declined restart leaves WSL running and is not asked again',
      () async {
        final systemAction = notifier('mirrored', answer: false);

        await systemAction.offerWslRestart();
        await systemAction.offerWslRestart();

        expect(action.asked, 1);
        expect(action.wslCalls, isNot(anyElement(equals(['--shutdown']))));
      },
    );

    test('a guarded or stopped WSL is not asked about', () async {
      for (final mode in ['virtioproxy', 'consomme', null]) {
        await notifier(mode).offerWslRestart();

        expect(action.asked, 0, reason: '$mode');
      }
    });
  }, skip: system.isWindows ? false : 'Windows only');

  test(
    'saving preferences captures the latest normal window geometry',
    () async {
      await mockPreferences();
      const geometry = WindowProps(width: 1180, height: 760, left: 72, top: 48);
      windowPort = _GeometryWindowPort(geometry);
      final action = _PersistenceSystemAction();
      final container = ProviderContainer(
        overrides: [systemActionProvider.overrideWith(() => action)],
      );
      globalState.container = container;
      addTearDown(() {
        windowPort = null;
        container.dispose();
      });

      container.read(systemActionProvider.notifier);
      await action.persist();

      expect(container.read(windowSettingProvider), geometry);
      expect((await preferences.getConfig())?.windowProps, geometry);
    },
  );

  test('ending the session saves at once and leaves the app running', () async {
    await mockPreferences();
    const geometry = WindowProps(width: 420, height: 760, left: 40, top: 32);
    windowPort = _GeometryWindowPort(geometry);
    final action = TestSystemAction();
    final container = ProviderContainer(
      overrides: [systemActionProvider.overrideWith(() => action)],
    );
    globalState.container = container;
    addTearDown(() {
      windowPort = null;
      container.dispose();
    });

    container.read(systemActionProvider.notifier);
    await action.handleEndSession();

    expect((await preferences.getConfig())?.windowProps, geometry);
    expect(action.calls, isEmpty);
  });

  test(
    'a geometry failure does not prevent saving the current config',
    () async {
      await mockPreferences();
      const current = WindowProps(width: 900, height: 640, left: 24, top: 16);
      windowPort = _GeometryWindowPort(
        const WindowProps(),
        error: StateError('window unavailable'),
      );
      final action = _PersistenceSystemAction();
      final container = ProviderContainer(
        overrides: [
          windowSettingProvider.overrideWithBuild((_, _) => current),
          systemActionProvider.overrideWith(() => action),
        ],
      );
      globalState.container = container;
      addTearDown(() {
        windowPort = null;
        container.dispose();
      });

      container.read(systemActionProvider.notifier);
      await action.persist();

      expect((await preferences.getConfig())?.windowProps, current);
    },
  );

  test(
    'saving preferences writes quota usage still waiting for its save',
    () async {
      await mockPreferences({
        'server_quotas': '{"a.example":{"resetDay":1,"limitGb":10}}',
      });
      final action = _PersistenceSystemAction();
      final container = ProviderContainer(
        overrides: [systemActionProvider.overrideWith(() => action)],
      );
      globalState.container = container;
      addTearDown(container.dispose);
      container.read(serverQuotasProvider);
      await pumpEventQueue();
      final at = DateTime.now();
      container.read(serverQuotasProvider.notifier).add({
        'a.example': {at: 300},
      });

      container.read(systemActionProvider.notifier);
      await action.persist();

      expect(
        (await preferences.getServerQuotas())['a.example']?.usedAt(at),
        300,
      );
    },
  );

  group('SystemAction setting toggles', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      globalState.container = container;
    });

    tearDown(() => container.dispose());

    test('updateTun flips the patched Core tun flag', () {
      final before = container.read(patchClashConfigProvider).tun.enable;

      container.read(systemActionProvider.notifier).updateTun();

      expect(container.read(patchClashConfigProvider).tun.enable, !before);
    });

    test('updateSystemProxy flips the system proxy flag', () {
      final before = container.read(networkSettingProvider).systemProxy;

      container.read(systemActionProvider.notifier).updateSystemProxy();

      expect(container.read(networkSettingProvider).systemProxy, !before);
    });

    test('updateAutoLaunch flips the auto launch flag', () {
      final before = container.read(appSettingProvider).autoLaunch;

      container.read(systemActionProvider.notifier).updateAutoLaunch();

      expect(container.read(appSettingProvider).autoLaunch, !before);
    });
  });

  group('Linux Concord protection and GNOME close recovery', () {
    test(
      'enables strict mode and quit confirmation for guarded Linux Concord',
      () {
        expect(
          isStrictModeSupported(
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            safeMode: false,
            isConcord: true,
            guardsTraffic: true,
          ),
          isTrue,
        );
        expect(
          isStrictModeSupported(
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            safeMode: false,
            isConcord: true,
            guardsTraffic: false,
          ),
          isFalse,
        );
        expect(
          isStrictModeSupported(
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            safeMode: true,
            isConcord: true,
            guardsTraffic: true,
          ),
          isFalse,
        );
        expect(
          isStrictModeSupported(
            isWindows: false,
            isMacOS: false,
            isLinux: true,
            safeMode: false,
            isConcord: false,
            guardsTraffic: true,
          ),
          isFalse,
        );
        expect(
          SystemAction.platformQuitOpensTheBlock(
            isWindows: false,
            isMacOS: false,
            isConcord: true,
          ),
          isTrue,
        );
        expect(
          SystemAction.platformQuitOpensTheBlock(
            isWindows: false,
            isMacOS: false,
            isConcord: false,
          ),
          isFalse,
        );
      },
    );

    test(
      'handleClose minimizes instead of hiding when no tray host is present',
      () async {
        await mockPreferences();
        final port = _GeometryWindowPort(const WindowProps());
        final tray = _FakeTrayPort(hostAvailable: false);
        windowPort = port;
        trayPort = tray;
        final container = ProviderContainer();
        globalState.container = container;
        addTearDown(() {
          windowPort = null;
          trayPort = null;
          container.dispose();
        });

        await container.read(systemActionProvider.notifier).handleClose();
        expect(port.minimized, 1);
        expect(port.hidden, 0);

        tray.hostAvailable = true;
        await container.read(systemActionProvider.notifier).handleClose();
        expect(port.minimized, 1);
        expect(port.hidden, 1);
      },
    );
  });
}
