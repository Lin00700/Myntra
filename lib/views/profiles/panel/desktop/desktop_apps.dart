import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/app_icon.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:flutter/widgets.dart';

/// A page of the panel's own as an app of the desktop, in the order the
/// desktop lays out its icons.
enum PanelFunction {
  overview,
  activity,
  lines,
  visitors,
  exits,
  rules,
  reach,
  attacks,
  audit,
  logs,
  apps,
  settings,
  account,
  terminal;

  static PanelFunction? ofTab(PanelDesktopTab tab) => switch (tab) {
    PanelDesktopTab.overview => overview,
    PanelDesktopTab.lines => lines,
    PanelDesktopTab.visitors => visitors,
    PanelDesktopTab.manage => null,
  };

  static PanelFunction ofPage(PanelManagePage page) => switch (page) {
    PanelManagePage.exits => exits,
    PanelManagePage.rules => rules,
    PanelManagePage.reach => reach,
    PanelManagePage.attacks => attacks,
    PanelManagePage.apps => apps,
    PanelManagePage.audit => audit,
    PanelManagePage.logs => logs,
    PanelManagePage.settings => settings,
    PanelManagePage.account => account,
  };

  /// The management page it opens, for all but the three sections.
  PanelManagePage? get page => switch (this) {
    overview || activity || lines || visitors => null,
    exits => PanelManagePage.exits,
    rules => PanelManagePage.rules,
    reach => PanelManagePage.reach,
    attacks => PanelManagePage.attacks,
    apps => PanelManagePage.apps,
    audit => PanelManagePage.audit,
    logs => PanelManagePage.logs,
    settings => PanelManagePage.settings,
    account => PanelManagePage.account,
    terminal => null,
  };

  String label(AppLocalizations appLocalizations) => switch (this) {
    overview => appLocalizations.overview,
    activity => appLocalizations.panelActivityMonitor,
    lines => appLocalizations.panelLines,
    visitors => appLocalizations.panelVisitors,
    apps => appLocalizations.panelAppCenter,
    terminal => appLocalizations.panelTerminal,
    _ => page!.label(appLocalizations),
  };

  PanelIconArt get art => switch (this) {
    overview => PanelIconArt.status,
    activity => PanelIconArt.activity,
    lines => PanelIconArt.lines,
    visitors => PanelIconArt.visitors,
    exits => PanelIconArt.exits,
    rules => PanelIconArt.rules,
    reach => PanelIconArt.reach,
    attacks => PanelIconArt.attacks,
    audit => PanelIconArt.audit,
    logs => PanelIconArt.logs,
    apps => PanelIconArt.store,
    settings => PanelIconArt.settings,
    account => PanelIconArt.account,
    terminal => PanelIconArt.terminal,
  };

  Size get windowSize => switch (this) {
    overview => const Size(880, 640),
    activity => const Size(760, 640),
    lines || visitors => const Size(660, 600),
    attacks || logs => const Size(800, 600),
    apps => const Size(720, 620),
    settings || account => const Size(620, 580),
    terminal => const Size(760, 520),
    _ => const Size(680, 580),
  };
}

/// What a window of the panel desktop shows: a page of the panel's own, or a
/// piece of software the server runs.
@immutable
sealed class PanelDesktopApp {
  const PanelDesktopApp();

  String label(AppLocalizations appLocalizations);

  Widget icon({required double size});

  Size get windowSize;
}

final class PanelFunctionApp extends PanelDesktopApp {
  const PanelFunctionApp(this.function);

  final PanelFunction function;

  @override
  String label(AppLocalizations appLocalizations) =>
      function.label(appLocalizations);

  @override
  Widget icon({required double size}) =>
      PanelAppIcon(art: function.art, size: size);

  @override
  Size get windowSize => function.windowSize;

  @override
  bool operator ==(Object other) =>
      other is PanelFunctionApp && other.function == function;

  @override
  int get hashCode => function.hashCode;
}

final class PanelSoftwareApp extends PanelDesktopApp {
  const PanelSoftwareApp(this.id);

  final String id;

  @override
  String label(AppLocalizations appLocalizations) => panelAppName(id);

  @override
  Widget icon({required double size}) => PanelAppIcon(
    art: panelSoftwareArt(id),
    monogram: panelAppName(id),
    size: size,
  );

  @override
  Size get windowSize => const Size(520, 560);

  @override
  bool operator ==(Object other) => other is PanelSoftwareApp && other.id == id;

  @override
  int get hashCode => Object.hash(PanelSoftwareApp, id);
}

/// One terminal session. Unlike the launcher's stable identity, [serial]
/// lets several shells stay open beside one another.
final class PanelTerminalApp extends PanelDesktopApp {
  const PanelTerminalApp(this.serial, {this.command = ''});

  final int serial;
  final String command;

  @override
  String label(AppLocalizations appLocalizations) =>
      appLocalizations.panelTerminal;

  @override
  Widget icon({required double size}) =>
      PanelAppIcon(art: PanelIconArt.terminal, size: size);

  @override
  Size get windowSize => const Size(760, 520);

  @override
  bool operator ==(Object other) =>
      other is PanelTerminalApp && other.serial == serial;

  @override
  int get hashCode => Object.hash(PanelTerminalApp, serial);
}

const panelTerminalLauncher = PanelFunctionApp(PanelFunction.terminal);

/// The functions the dock keeps, in dock order; the rest wait on the desktop.
const panelDockFunctions = [
  PanelFunction.overview,
  PanelFunction.lines,
  PanelFunction.visitors,
  PanelFunction.exits,
  PanelFunction.rules,
  PanelFunction.reach,
  PanelFunction.attacks,
];

/// The dock's end, past the software, where macOS keeps its store and settings.
const panelDockTrailingFunctions = [
  PanelFunction.apps,
  PanelFunction.terminal,
  PanelFunction.settings,
];
