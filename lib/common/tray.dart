import 'dart:async';
import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:rust_api/tray.dart';

import 'app_localizations.dart';
import 'app_ports.dart';
import 'concord_edition.dart';
import 'keyboard.dart';
import 'provider_reader.dart';
import 'system.dart';
import 'window.dart';

class AppTray implements TrayPort {
  static AppTray? _instance;

  final bool isMacOS;
  final bool isWindows;

  bool _isShutDown = false;

  AppTray._internal({required this.isMacOS, required this.isWindows});

  factory AppTray() {
    _instance ??= AppTray._internal(
      isMacOS: system.isMacOS,
      isWindows: system.isWindows,
    );
    return _instance!;
  }

  @visibleForTesting
  factory AppTray.forPlatform({
    required bool isMacOS,
    required bool isWindows,
  }) {
    return AppTray._internal(isMacOS: isMacOS, isWindows: isWindows);
  }

  String get _trayIconSuffix {
    return isWindows ? 'ico' : 'png';
  }

  bool _isTemplate(bool monochrome) => isMacOS && monochrome;

  String _trayIconDir(bool monochrome) {
    if (isWindows) {
      return 'assets/images/tray/windows';
    }
    return _isTemplate(monochrome)
        ? 'assets/images/tray/macos'
        : 'assets/images/tray/unix';
  }

  String getTrayIcon({
    required bool isStart,
    required bool tunEnable,
    required bool safeMode,
    bool monochrome = true,
    GuardState guardState = GuardState.off,
    bool strict = false,
    bool unprotected = false,
  }) {
    final status = switch ((
      safeMode,
      isStart || strict ? guardState : GuardState.off,
      _isTemplate(monochrome) || !isStart,
      tunEnable,
    )) {
      (true, _, _, _) => 4,
      (false, GuardState.exposed, _, _) => 6,
      (false, _, _, _) when unprotected => 6,
      (false, GuardState.blocked, _, _) => 5,
      (false, _, true, _) => 1,
      (false, _, false, false) => 2,
      (false, _, false, true) => 3,
    };
    return '${_trayIconDir(monochrome)}/status_$status.$_trayIconSuffix';
  }

  @override
  Future<bool> hasHost() async =>
      isMacOS || isWindows || await hasLinuxTrayHost();

  @override
  Future<void> shutdown() async {
    _isShutDown = true;
    // Removing a status item makes macOS forget where the user dragged it in
    // the menu bar; one that goes away with the process keeps its place.
    if (isMacOS) {
      return;
    }
    await Tray.instance.hide();
  }

  @override
  Future<void> update({
    required TrayState trayState,
    required Traffic traffic,
    required ProviderReader read,
  }) async {
    if (_isShutDown) {
      return;
    }
    final isStart = trayState.isStart && !trayState.suspended;
    await Tray.instance.show(
      TraySpec(
        icon: TrayIcon.asset(
          getTrayIcon(
            isStart: isStart,
            tunEnable: trayState.tunEnable,
            safeMode: trayState.safeMode,
            monochrome: trayState.monochromeTrayIcon,
            guardState: trayState.guardState,
            strict: trayState.strict,
            unprotected: trayState.unprotected,
          ),
          isTemplate: _isTemplate(trayState.monochromeTrayIcon),
          size: isMacOS ? 18 : 16,
        ),
        toolTip: _toolTip(trayState, isStart: isStart),
        menu: _buildMenu(trayState: trayState, read: read),
      ),
    );
    await updateTitle(showTrayTitle: trayState.showTrayTitle, traffic: traffic);
  }

  String _toolTip(TrayState trayState, {required bool isStart}) {
    final appLocalizations = currentAppLocalizations;
    final displayName = appDisplayName();
    if (trayState.safeMode) {
      return appLocalizations.safeModeAppTitle(displayName);
    }
    if (trayState.protectionPaused && !isStart) {
      return '$displayName - ${appLocalizations.protectionPaused}';
    }
    if (trayState.unprotected) {
      return '$displayName - ${appLocalizations.guardOff}';
    }
    return switch (isStart || trayState.strict
        ? trayState.guardState
        : GuardState.off) {
      GuardState.blocked when !isStart =>
        '$displayName - ${appLocalizations.guardHeld}',
      GuardState.blocked => '$displayName - ${appLocalizations.guardBlocked}',
      GuardState.exposed => '$displayName - ${appLocalizations.guardExposed}',
      _ => displayName,
    };
  }

  Future<void> updateTitle({
    required bool showTrayTitle,
    required Traffic traffic,
  }) async {
    if (_isShutDown || !isMacOS) {
      return;
    }
    await Tray.instance.setTitle(showTrayTitle ? traffic.trayTitle : '');
  }

  List<TrayMenuItem> _buildMenu({
    required TrayState trayState,
    required ProviderReader read,
  }) {
    final commonAction = read(commonActionProvider.notifier);
    final systemAction = read(systemActionProvider.notifier);
    final setupAction = read(setupActionProvider.notifier);
    final appLocalizations = currentAppLocalizations;
    String? shortcut(HotAction action) => _shortcut(trayState, action);
    final routing = trayState.mode == Mode.rule ? Mode.rule : Mode.global;
    return [
      TrayMenuAction(
        label: appLocalizations.show,
        detail: shortcut(HotAction.view),
        onSelected: () {
          window?.show();
        },
      ),
      TrayMenuAction(
        label: trayState.isStart
            ? appLocalizations.disconnect
            : appLocalizations.connect,
        detail: shortcut(HotAction.start),
        onSelected: commonAction.toggleRunning,
      ),
      const TrayMenuSeparator(),
      for (final (mode, label, action) in [
        (Mode.global, appLocalizations.routingGlobal, HotAction.globalMode),
        (Mode.rule, appLocalizations.routingChinaDirect, HotAction.ruleMode),
      ])
        TrayMenuCheckbox(
          label: label,
          checked: mode == routing,
          detail: shortcut(action),
          onSelected: () {
            setupAction.changeMode(mode);
          },
        ),
      const TrayMenuSeparator(),
      if (read(coreHandlerProvider).guardsTraffic && !trayState.strict) ...[
        TrayMenuCheckbox(
          label: appLocalizations.pauseProtection,
          checked: trayState.protectionPaused,
          onSelected: () =>
              commonAction.setProtectionPaused(!trayState.protectionPaused),
        ),
        const TrayMenuSeparator(),
      ] else if (!trayState.isStart &&
          trayState.guardState == GuardState.blocked) ...[
        TrayMenuAction(
          label: appLocalizations.allowDirect,
          onSelected: commonAction.allowDirect,
        ),
        const TrayMenuSeparator(),
      ],
      TrayMenuAction(
        label: appLocalizations.exit,
        detail: shortcut(HotAction.exit),
        onSelected: () {
          systemAction.requestExit();
        },
      ),
    ];
  }

  String? _shortcut(TrayState trayState, HotAction action) {
    final hotKey = trayState.hotKeys[action];
    final key = hotKey?.key;
    if (hotKey == null || key == null) {
      return null;
    }
    return ShortcutLabels(
      isMacOS: isMacOS,
      isWindows: isWindows,
    ).text(hotKey.modifiers, key);
  }
}

/// Stock GNOME has no StatusNotifierHost, so hiding leaves no tray icon.
@visibleForTesting
Future<bool> hasLinuxTrayHost({ProcessRunner run = Process.run}) async {
  try {
    final result = await run('gdbus', const [
      'call',
      '--session',
      '--timeout',
      '1',
      '--dest',
      'org.kde.StatusNotifierWatcher',
      '--object-path',
      '/StatusNotifierWatcher',
      '--method',
      'org.freedesktop.DBus.Properties.Get',
      'org.kde.StatusNotifierWatcher',
      'IsStatusNotifierHostRegistered',
    ]).timeout(const Duration(seconds: 2));
    if (result.exitCode == 0) {
      return RegExp(r'\btrue\b').hasMatch(result.stdout.toString());
    }
    return false;
  } on ProcessException {
    return _hasBusctlTrayHost(run);
  } on TimeoutException {
    return false;
  }
}

Future<bool> _hasBusctlTrayHost(ProcessRunner run) async {
  try {
    final result = await run('busctl', const [
      '--user',
      'get-property',
      'org.kde.StatusNotifierWatcher',
      '/StatusNotifierWatcher',
      'org.kde.StatusNotifierWatcher',
      'IsStatusNotifierHostRegistered',
    ]).timeout(const Duration(seconds: 2));
    if (result.exitCode == 0) {
      return result.stdout.toString().trim() == 'b true';
    }
    return false;
  } on ProcessException {
    return true;
  } on TimeoutException {
    return false;
  }
}

final appTray = system.isDesktop ? AppTray() : null;
