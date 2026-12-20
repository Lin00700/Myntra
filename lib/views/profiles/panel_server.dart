import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/panel_pairing_issue.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/panel.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/providers/panel_overview.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/profiles/deploy_panel_server.dart';
import 'package:fl_clash/views/profiles/panel/account.dart';
import 'package:fl_clash/views/profiles/panel/activity_monitor.dart';
import 'package:fl_clash/views/profiles/panel/apps.dart';
import 'package:fl_clash/views/profiles/panel/common.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_windows.dart';
import 'package:fl_clash/views/profiles/panel/destinations.dart';
import 'package:fl_clash/views/profiles/panel/desktop_tabs.dart';
import 'package:fl_clash/views/profiles/panel/lines.dart';
import 'package:fl_clash/views/profiles/panel/overview_board.dart';
import 'package:fl_clash/views/profiles/panel/quick_open.dart';
import 'package:fl_clash/views/profiles/panel/settings.dart';
import 'package:fl_clash/views/profiles/panel/terminal.dart';
import 'package:fl_clash/views/profiles/panel/visitors.dart';
import 'package:fl_clash/views/profiles/panel/visitors_detail.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

void openPanelInBrowser(WidgetRef ref, PanelServer server) {
  if (!server.isSsh) {
    unawaited(launchUrl(Uri.parse(server.url)));
    return;
  }
  unawaited(
    globalState.safeRun(() async {
      final uri = await ref
          .read(panelActionsProvider.notifier)
          .openInBrowser(server);
      await launchUrl(uri);
    }),
  );
}

/// True once the server and its token are gone.
Future<bool> removePanelServer(WidgetRef ref, PanelServer server) async {
  final appLocalizations = currentAppLocalizations;
  final confirmed = await dialogs.showMessage(
    message: TextSpan(text: appLocalizations.removePanelServerTip(server.name)),
    confirmText: appLocalizations.remove,
    destructive: true,
  );
  if (confirmed != true) {
    return false;
  }
  final removed = await globalState.safeRun(() async {
    await ref.read(panelActionsProvider.notifier).remove(server);
    return true;
  });
  return removed ?? false;
}

/// A server's panel: a desktop of app windows when wide; on a phone, four
/// sections under a dock, each built on its first visit and kept, still.
class PanelServerView extends ConsumerStatefulWidget {
  PanelServerView({super.key, required this.serverId});

  final String serverId;

  /// Kept on the widget: the mobile layout reopens the page from this one.
  final _place = _PanelDesktopPlace();

  @override
  ConsumerState<PanelServerView> createState() => _PanelServerViewState();
}

class _PanelServerViewState extends ConsumerState<PanelServerView>
    with SingleTickerProviderStateMixin {
  static const _tabFade = Duration(milliseconds: 150);
  static const _digitKeys = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
    LogicalKeyboardKey.digit6,
    LogicalKeyboardKey.digit7,
    LogicalKeyboardKey.digit8,
    LogicalKeyboardKey.digit9,
  ];
  static const _desktopSections = [
    PanelDesktopTab.overview,
    PanelDesktopTab.lines,
    PanelDesktopTab.visitors,
  ];

  late var _serverId = widget._place.serverId ?? widget.serverId;
  late var _tab = widget._place.tab;
  late var _visited = {_tab};
  String? _refreshingId;

  static const _reconnectDelays = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 16),
  ];
  static const _reconnectAttempts = 5;
  PanelConnectionStatus? _connection;
  var _reconnectGeneration = 0;
  Object? _connectionError;

  bool? _hadOverview;
  var _justAnswered = false;

  /// The dock stays over a switch to a server still on its way.
  var _docked = false;
  late final _fade = AnimationController(vsync: this, value: 1);
  late final _fadeIn = _fade.drive(CurveTween(curve: fadeTabCurve));

  var _desktop = false;

  bool get _refreshing => _refreshingId == _serverId;

  late PanelWindows _windows;
  Timer? _layoutSave;

  @override
  void initState() {
    super.initState();
    _windows = widget._place.windowsFor(_serverId);
    _listenToWindows(_windows);
    unawaited(_restoreWindows(_serverId));
    if (system.isDesktop) {
      HardwareKeyboard.instance.addHandler(_handleShortcut);
    }
  }

  @override
  void dispose() {
    _reconnectGeneration++;
    HardwareKeyboard.instance.removeHandler(_handleShortcut);
    _layoutSave?.cancel();
    _stopListeningToWindows(_windows);
    unawaited(_saveWindowLayout(_serverId, _windows));
    widget._place.closeTerminals();
    _fade.dispose();
    super.dispose();
  }

  void _listenToWindows(PanelWindows windows) {
    windows
      ..addListener(_queueLayoutSave)
      ..addListener(widget._place.pruneTerminals);
    windows.onGeometryChanged = _queueLayoutSave;
  }

  void _stopListeningToWindows(PanelWindows windows) {
    windows
      ..removeListener(_queueLayoutSave)
      ..removeListener(widget._place.pruneTerminals);
    if (windows.onGeometryChanged == _queueLayoutSave) {
      windows.onGeometryChanged = null;
    }
  }

  void _queueLayoutSave() {
    final serverId = _serverId;
    final windows = _windows;
    _layoutSave?.cancel();
    _layoutSave = Timer(const Duration(milliseconds: 500), () {
      unawaited(_saveWindowLayout(serverId, windows));
    });
  }

  Future<void> _saveWindowLayout(String serverId, PanelWindows windows) async {
    try {
      await preferences.savePanelWindowLayout(serverId, windows.snapshot());
    } catch (e) {
      commonPrint.log(
        'panel window layout save failed: $e',
        logLevel: LogLevel.warning,
      );
    }
  }

  Future<void> _restoreWindows(String serverId) async {
    final windows = widget._place.windowsFor(serverId);
    if (windows.windows.isNotEmpty) {
      return;
    }
    final layout = await preferences.getPanelWindowLayout(serverId);
    if (layout.isEmpty || !mounted || windows.windows.isNotEmpty) {
      return;
    }
    final installed = <String>{};
    var softwareUnknown = false;
    try {
      final apps = await ref.read(panelAppsProvider(serverId).future);
      installed.addAll([
        for (final app in apps.apps)
          if (app.onServer) app.id,
      ]);
    } catch (_) {
      softwareUnknown = true;
    }
    if (!mounted || windows.windows.isNotEmpty) {
      return;
    }
    windows.restore(
      layout,
      includeSoftware: (app) => softwareUnknown || installed.contains(app.id),
    );
  }

  bool get _reconnectPaused =>
      _connection == PanelConnectionStatus.reconnecting ||
      _connection == PanelConnectionStatus.disconnected;

  bool _currentReconnect(String serverId, int generation) =>
      mounted &&
      serverId == _serverId &&
      generation == _reconnectGeneration &&
      _connection == PanelConnectionStatus.reconnecting;

  void _overviewAnswered(String serverId, AsyncValue<PanelOverview> overview) {
    if (!mounted || serverId != _serverId) {
      return;
    }
    if (overview.error case final error?) {
      if (_connection != null) {
        _beginReconnect(serverId, error);
      }
      return;
    }
    if (!overview.hasValue || overview.isLoading) {
      return;
    }
    final recovered =
        _connection == PanelConnectionStatus.reconnecting ||
        _connection == PanelConnectionStatus.disconnected;
    _connection = PanelConnectionStatus.connected;
    if (recovered) {
      _finishReconnect();
    }
  }

  void _beginReconnect(String serverId, Object error) {
    if (panelPairingIssueOf(error) != null) {
      _reconnectGeneration++;
      setState(() {
        _connection = PanelConnectionStatus.disconnected;
        _connectionError = error;
      });
      return;
    }
    if (_connection != PanelConnectionStatus.connected) {
      setState(() => _connectionError = error);
      return;
    }
    _startReconnect(serverId, error);
  }

  void _startReconnect(String serverId, Object? error) {
    final generation = ++_reconnectGeneration;
    setState(() {
      _connection = PanelConnectionStatus.reconnecting;
      _connectionError = error;
    });
    unawaited(_reconnectLoop(serverId, generation));
  }

  Future<void> _reconnectLoop(String serverId, int generation) async {
    for (var attempt = 1; attempt <= _reconnectAttempts; attempt++) {
      if (attempt > 1) {
        await Future<void>.delayed(_reconnectDelays[attempt - 2]);
        if (!_currentReconnect(serverId, generation)) {
          return;
        }
      }
      ref.invalidate(panelApiProvider(serverId));
      final error = await ref
          .read(panelOverviewProvider(serverId).future)
          .then<Object?>((_) => null, onError: (Object error) => error);
      if (!_currentReconnect(serverId, generation)) {
        return;
      }
      if (error == null) {
        _finishReconnect();
        return;
      }
      if (panelPairingIssueOf(error) != null || attempt == _reconnectAttempts) {
        _reconnectGeneration++;
        setState(() {
          _connection = PanelConnectionStatus.disconnected;
          _connectionError = error;
        });
        return;
      }
      setState(() => _connectionError = error);
    }
  }

  void _finishReconnect() {
    if (!mounted) {
      return;
    }
    _reconnectGeneration++;
    setState(() {
      _connection = PanelConnectionStatus.connected;
      _connectionError = null;
    });
  }

  void _reconnectManually() {
    if (_connection != PanelConnectionStatus.reconnecting) {
      _startReconnect(_serverId, _connectionError);
    }
  }

  void _fadeInContent() {
    final duration = context.motionDuration(_tabFade);
    if (duration == Duration.zero) {
      _fade.value = 1;
      return;
    }
    _fade
      ..duration = duration
      ..forward(from: 0);
  }

  void _selectTab(PanelDesktopTab tab) {
    if (tab == _tab) {
      return;
    }
    setState(() {
      _tab = widget._place.tab = tab;
      _visited = {..._visited, tab};
    });
    _fadeInContent();
  }

  void _openManagePage(PanelManagePage page) {
    if (_desktop) {
      _windows.open(PanelFunctionApp(PanelFunction.ofPage(page)));
      return;
    }
    unawaited(BaseNavigator.push(context, page.page(_serverId)));
  }

  void _openTab(PanelDesktopTab tab) {
    if (!_desktop) {
      _selectTab(tab);
      return;
    }
    if (PanelFunction.ofTab(tab) case final function?) {
      _windows.open(PanelFunctionApp(function));
    }
  }

  void _openTerminal([String command = '']) {
    final place = widget._place;
    _windows.open(PanelTerminalApp(++place.terminalSerial, command: command));
  }

  /// Brings [app]'s window out and gives the context its pages open from,
  /// once the window has built.
  Future<BuildContext?> _windowContext(PanelDesktopApp app) async {
    final window = _windows.open(app);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return null;
    }
    return window.navigator?.context ?? context;
  }

  Widget _pageOf(
    BuildContext context,
    PanelDesktopApp app,
    PanelServer server,
  ) {
    final appLocalizations = context.appLocalizations;
    return switch (app) {
      PanelSoftwareApp(:final id) => PanelAppView(
        serverId: server.id,
        appId: id,
        onOpenTerminal: _openTerminal,
      ),
      final PanelTerminalApp terminal => PanelTerminalView(
        serverId: server.id,
        session: widget._place.terminalFor(terminal),
      ),
      PanelFunctionApp(:final function) => switch (function) {
        PanelFunction.overview => PanelSectionPage(
          title: function.label(appLocalizations),
          child: PanelOverviewBoard(
            serverId: server.id,
            fresh: _justAnswered,
            onOpenTab: _openTab,
            onOpenPage: _openManagePage,
          ),
        ),
        PanelFunction.activity => PanelSectionPage(
          title: function.label(appLocalizations),
          child: PanelActivityMonitorView(serverId: server.id),
        ),
        PanelFunction.lines => PanelSectionPage(
          title: function.label(appLocalizations),
          iconActions: [panelAddLineAction(context, server)],
          child: PanelLinesTab(server: server, titled: false),
        ),
        PanelFunction.visitors => PanelSectionPage(
          title: function.label(appLocalizations),
          iconActions: [panelAddVisitorAction(context, server)],
          child: PanelVisitorsTab(server: server, titled: false),
        ),
        PanelFunction.account => PanelAccountView(
          serverId: server.id,
          withSignInMode: true,
        ),
        PanelFunction.settings => PanelSettingsView(
          serverId: server.id,
          onOpenPage: _openManagePage,
        ),
        _ => function.page!.page(server.id),
      },
    };
  }

  /// Takes the desktop where quick open's pick lies: a line or a visitor
  /// opens over its own section.
  Future<void> _quickOpen() async {
    final serverId = _serverId;
    final target = await showPanelQuickOpen(
      context,
      serverId: serverId,
      sections: _desktop ? _desktopSections : PanelDesktopTab.values,
    );
    if (!mounted || target == null || serverId != _serverId) {
      return;
    }
    final server = ref.read(panelServerProvider(serverId));
    if (server == null) {
      return;
    }
    switch (target) {
      case PanelQuickOpenTab(:final tab):
        _openTab(tab);
      case PanelQuickOpenPage(:final page):
        _openManagePage(page);
      case PanelQuickOpenLine(:final lineId):
        final line = ref
            .read(panelLineListProvider(serverId))
            .value
            ?.lines
            .where((line) => line.id == lineId)
            .firstOrNull;
        final opener = _desktop
            ? await _windowContext(const PanelFunctionApp(PanelFunction.lines))
            : _sectionContext(PanelDesktopTab.lines);
        if (line != null && opener != null && opener.mounted) {
          unawaited(openPanelLineEditor(opener, server, line: line));
        }
      case PanelQuickOpenVisitor(:final visitorId):
        final opener = _desktop
            ? await _windowContext(
                const PanelFunctionApp(PanelFunction.visitors),
              )
            : _sectionContext(PanelDesktopTab.visitors);
        if (opener != null && opener.mounted) {
          unawaited(
            BaseNavigator.push(
              opener,
              PanelVisitorView(serverId: serverId, visitorId: visitorId),
            ),
          );
        }
      case PanelQuickOpenServer(:final serverId):
        _switchServer(serverId);
    }
  }

  BuildContext _sectionContext(PanelDesktopTab tab) {
    _selectTab(tab);
    return context;
  }

  /// Keeps the route, the section and the windows, and builds only what
  /// shows anew; the old server's software goes with it.
  void _switchServer(String serverId) {
    if (serverId == _serverId) {
      return;
    }
    final previousId = _serverId;
    final previousWindows = _windows;
    _layoutSave?.cancel();
    unawaited(_saveWindowLayout(previousId, previousWindows));
    _stopListeningToWindows(previousWindows);
    _windows = widget._place.windowsFor(serverId);
    _listenToWindows(_windows);
    _reconnectGeneration++;
    setState(() {
      _serverId = widget._place.serverId = serverId;
      _visited = {_tab};
      _hadOverview = null;
      _connection = null;
      _connectionError = null;
    });
    unawaited(_restoreWindows(serverId));
    _fadeInContent();
  }

  Future<void> _refresh() async {
    final serverId = _serverId;
    // Reopening the panel would close the SSH session its terminals ride on.
    final api = panelApiProvider(serverId);
    if (ref.read(api).hasError) {
      ref.invalidate(api);
    }
    ref
      ..invalidate(panelOverviewProvider(serverId))
      ..invalidate(panelLineListProvider(serverId))
      ..invalidate(panelVisitorsProvider(serverId))
      ..invalidate(panelSshPasswordLoginProvider(serverId))
      ..invalidate(panelHostHealthProvider(serverId));
    setState(() => _refreshingId = serverId);
    await ref
        .read(panelOverviewProvider(serverId).future)
        .then<void>((_) {}, onError: (Object _) {});
    if (mounted && _refreshingId == serverId) {
      setState(() => _refreshingId = null);
    }
  }

  Future<void> _restartXray() async {
    final serverId = _serverId;
    final appLocalizations = currentAppLocalizations;
    final confirmed = await dialogs.showMessage(
      title: appLocalizations.restartXray,
      message: TextSpan(text: appLocalizations.restartXrayTip),
      confirmText: appLocalizations.restart,
    );
    if (confirmed != true) {
      return;
    }
    await globalState.safeRun(
      () => ref.read(panelActionsProvider.notifier).restartEngine(serverId),
    );
  }

  Future<void> _remove(PanelServer server) async {
    final navigator = Navigator.of(context);
    if (await removePanelServer(ref, server)) {
      navigator.maybePop();
    }
  }

  Future<void> _refreshLocalSubscriptions(PanelServer server) async {
    final refreshed = await globalState.safeRun(
      () => ref
          .read(panelActionsProvider.notifier)
          .refreshLocalSubscriptions(server),
    );
    if (refreshed != null && refreshed > 0) {
      dialogs.showBanner(
        currentAppLocalizations.subscriptionRefreshed,
        level: BannerLevel.success,
      );
    }
  }

  // Kept-alive pages and pages under another route stay mounted too.
  bool get _isFrontmost {
    if (!mounted ||
        context.getInheritedWidgetOfExactType<PageActivityScope>()?.isActive ==
            false) {
      return false;
    }
    BuildContext? current = context;
    while (current != null && current.mounted) {
      final route = ModalRoute.of(current);
      if (route == null) {
        return true;
      }
      if (!route.isCurrent) {
        return false;
      }
      current = route.navigator?.context;
    }
    return true;
  }

  bool get _terminalHasKeys =>
      !system.isMacOS &&
      FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<PanelTerminalView>() !=
          null;

  bool _handleShortcut(KeyEvent event) {
    if (event is! KeyDownEvent || !_isFrontmost || _terminalHasKeys) {
      return false;
    }
    bool pressed(LogicalKeyboardKey key) =>
        controlSingleActivator(key).accepts(event, HardwareKeyboard.instance);
    final server = ref.read(panelServerProvider(_serverId));
    if (server == null) {
      return false;
    }
    if (pressed(LogicalKeyboardKey.keyR)) {
      if (!_refreshing &&
          !_firstLoad(ref.read(panelOverviewProvider(_serverId)))) {
        unawaited(_refresh());
      }
      return true;
    }
    if (!_docked) {
      return false;
    }
    if (pressed(LogicalKeyboardKey.keyK)) {
      unawaited(_quickOpen());
      return true;
    }
    if (_desktop) {
      return _handleDesktopShortcut(pressed, server);
    }
    for (final (index, tab) in PanelDesktopTab.values.indexed) {
      if (pressed(_digitKeys[index])) {
        _selectTab(tab);
        return true;
      }
    }
    if (!pressed(LogicalKeyboardKey.keyN)) {
      return false;
    }
    switch (_tab) {
      case PanelDesktopTab.lines:
        unawaited(openPanelLineEditor(context, server));
        return true;
      case PanelDesktopTab.visitors:
        unawaited(openPanelVisitorEditor(context, server));
        return true;
      case PanelDesktopTab.overview || PanelDesktopTab.manage:
        return false;
    }
  }

  bool _handleDesktopShortcut(
    bool Function(LogicalKeyboardKey key) pressed,
    PanelServer server,
  ) {
    final focused = _windows.focused;
    if (pressed(LogicalKeyboardKey.backquote)) {
      return _windows.focusNext();
    }
    if (pressed(LogicalKeyboardKey.keyW)) {
      if (focused == null) {
        return false;
      }
      _windows.close(focused);
      return true;
    }
    if (pressed(LogicalKeyboardKey.keyM)) {
      if (focused == null) {
        return false;
      }
      _windows.minimize(focused);
      return true;
    }
    for (final (index, key) in _digitKeys.indexed) {
      if (pressed(key)) {
        if (index >= panelDockFunctions.length) {
          return false;
        }
        _windows.open(PanelFunctionApp(panelDockFunctions[index]));
        return true;
      }
    }
    if (!pressed(LogicalKeyboardKey.keyN)) {
      return false;
    }
    final opener = focused?.navigator?.context ?? context;
    switch (focused?.app) {
      case PanelFunctionApp(function: PanelFunction.lines):
        unawaited(openPanelLineEditor(opener, server));
        return true;
      case PanelFunctionApp(function: PanelFunction.visitors):
        unawaited(openPanelVisitorEditor(opener, server));
        return true;
      default:
        return false;
    }
  }

  NullStatus _neverAnswered(
    AppLocalizations appLocalizations,
    PanelServer server,
    Object? error,
  ) {
    final retry = TonalButton(
      size: TonalButtonSize.bar,
      glyph: AppGlyphs.refresh,
      label: appLocalizations.retry,
      onPressed: _refreshing ? null : _refresh,
    );
    if (error == null || panelPairingIssueOf(error) == null) {
      return NullStatus(
        illustration: NullStatusIllustration.error,
        label: appLocalizations.panelUnreachable,
        description: error == null
            ? null
            : userFacingErrorMessage(error, appLocalizations),
        action: retry,
      );
    }
    final (:text, :command) = panelRepairHint(appLocalizations, server);
    final canRepairInApp =
        ref.watch(secretStoreProvider) != null &&
        canRepairPanelServerOverSsh(server);
    final repairActions = PanelRepairActions(command: command, retry: retry);
    return NullStatus(
      illustration: NullStatusIllustration.error,
      label: appLocalizations.panelNeedsPairing,
      description: [?_pairingCause(appLocalizations, error), text].join('\n'),
      action: canRepairInApp
          ? Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                FilledButton.icon(
                  onPressed: () => showRepairPanelServerSheet(context, server),
                  icon: const GlyphIcon(AppGlyphs.key, fill: 1),
                  label: Text(appLocalizations.panelRepairServer),
                ),
                repairActions,
              ],
            )
          : repairActions,
    );
  }

  Widget _buildTab(PanelDesktopTab tab, PanelServer server) => switch (tab) {
    PanelDesktopTab.overview => PanelOverviewBoard(
      serverId: server.id,
      fresh: _justAnswered,
      onOpenTab: _openTab,
      onOpenPage: _openManagePage,
    ),
    PanelDesktopTab.lines => PanelLinesTab(server: server),
    PanelDesktopTab.visitors => PanelVisitorsTab(server: server),
    PanelDesktopTab.manage => PanelManageGrid(
      server: server,
      onOpen: _openManagePage,
    ),
  };

  Widget _buildTabs(PanelServer server) {
    final pageActive = PageActivityScope.isActiveOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final tab in PanelDesktopTab.values)
          if (_visited.contains(tab))
            _TabSlot(
              key: ValueKey(tab),
              active: tab == _tab,
              pageActive: pageActive,
              opacity: tab == _tab ? _fadeIn : kAlwaysCompleteAnimation,
              child: _buildTab(tab, server),
            ),
      ],
    );
  }

  Widget _buildDock(AppLocalizations appLocalizations) {
    return NavigationDock(
      destinations: [
        for (final tab in PanelDesktopTab.values)
          NavigationDockDestination(
            glyph: tab.glyph,
            label: tab.label(appLocalizations),
          ),
      ],
      selectedIndex: _tab.index,
      onSelected: (index) => _selectTab(PanelDesktopTab.values[index]),
    );
  }

  Widget _buildSections(
    AppLocalizations appLocalizations,
    PanelServer server,
    AsyncValue<PanelOverview> overview,
  ) {
    final answered = overview.hasValue;
    final firstLoad = _firstLoad(overview);
    return _DockFrame(
      docked: _docked,
      dock: _buildDock(appLocalizations),
      child: KeyedSubtree(
        key: ValueKey(server.id),
        child: _PanelPolling(
          serverId: server.id,
          answered: answered,
          suspended: _reconnectPaused,
          child: NullStatusSwitcher(
            isLoading: firstLoad,
            isEmpty: overview.hasError && !answered,
            nullStatus: _neverAnswered(
              appLocalizations,
              server,
              overview.error,
            ),
            child: _buildTabs(server),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final serverId = _serverId;
    final server = ref.watch(panelServerProvider(serverId));
    final servers = ref.watch(panelServersProvider);
    ref.listen(
      panelOverviewProvider(serverId),
      (_, overview) => _overviewAnswered(serverId, overview),
    );
    final overview = ref.watch(panelOverviewProvider(serverId));
    final hasLocalSubscriptions =
        server != null &&
        server.isSsh &&
        server.visitorProfiles.isNotEmpty &&
        ref.watch(
          profilesProvider.select(
            (profiles) => server.visitorProfiles.values.any(
              (profileId) => profiles.getProfile(profileId) != null,
            ),
          ),
        );
    final firstLoad = _firstLoad(overview);
    if (server != null) {
      _justAnswered = _hadOverview == false && overview.hasValue;
      _hadOverview = overview.hasValue;
      _docked = overview.hasValue || (_docked && firstLoad);
      if (overview.hasValue) {
        _connection ??= PanelConnectionStatus.connected;
        if (overview.error case final error?
            when _connection == PanelConnectionStatus.connected) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && serverId == _serverId) {
              _beginReconnect(serverId, error);
            }
          });
        }
      }
    }
    _desktop = !ViewScope.isMobileOf(context);
    final canMaintainSsh =
        server != null &&
        ref.watch(secretStoreProvider) != null &&
        canRepairPanelServerOverSsh(server);
    final actions = server == null
        ? const <PopupMenuItem>[]
        : [
            PopupMenuItem(
              section: const PopupMenuSection(),
              glyph: AppGlyphs.openExternal,
              label: appLocalizations.openInBrowser,
              onPressed: () => openPanelInBrowser(ref, server),
            ),
            if (hasLocalSubscriptions)
              PopupMenuItem(
                glyph: AppGlyphs.sync,
                label: appLocalizations.refreshSubscriptions,
                onPressed: () => _refreshLocalSubscriptions(server),
              ),
            PopupMenuItem(
              glyph: AppGlyphs.reset,
              label: appLocalizations.restartXray,
              onPressed: _restartXray,
            ),
            if (canMaintainSsh) ...[
              PopupMenuItem(
                section: const PopupMenuSection(),
                glyph: AppGlyphs.key,
                label: appLocalizations.panelRepairServer,
                onPressed: () => showRepairPanelServerSheet(context, server),
              ),
              PopupMenuItem(
                glyph: AppGlyphs.upload,
                label: appLocalizations.mintyxUpgradeTitle,
                onPressed: () => showUpgradePanelServerSheet(context, server),
              ),
              PopupMenuItem(
                glyph: AppGlyphs.password,
                label: appLocalizations.mintyxResetPasswordTitle,
                onPressed: () => showResetPanelPasswordSheet(context, server),
              ),
            ],
            PopupMenuItem(
              section: canMaintainSsh ? const PopupMenuSection() : null,
              danger: true,
              glyph: AppGlyphs.delete,
              label: appLocalizations.remove,
              onPressed: () => _remove(server),
            ),
          ];
    if (_desktop && server != null) {
      const overviewApp = PanelFunctionApp(PanelFunction.overview);
      return ListenableBuilder(
        listenable: _windows,
        builder: (context, desktop) => _PanelPolling(
          serverId: server.id,
          answered: overview.hasValue,
          keepsOverview: !(_windows.windowOf(overviewApp)?.isShown ?? false),
          suspended: _reconnectPaused,
          child: desktop!,
        ),
        child: PanelDesktop(
          server: server,
          windows: _windows,
          answered: _docked,
          loading: firstLoad,
          refreshing: _refreshing,
          connection: _connection,
          connectionError: _connectionError,
          onReconnect: _reconnectManually,
          serverMenu: () => [
            for (final other in servers)
              PopupMenuItem(
                label: other.name,
                checked: other.id == serverId,
                onPressed: () => _switchServer(other.id),
              ),
            ...actions,
          ],
          unreachable: _neverAnswered(appLocalizations, server, overview.error),
          pageOf: (context, app) => _pageOf(context, app, server),
          onRefresh: _refresh,
          onQuickOpen: _quickOpen,
          onOpenTerminal: _openTerminal,
        ),
      );
    }
    final scaffold = Scaffold(
      backgroundColor: SkyColors.of(context).clear,
      title: server?.name ?? '',
      titleMenuItems: [
        for (final other in servers)
          if (other.id != serverId)
            PopupMenuItem(
              label: other.name,
              onPressed: () => _switchServer(other.id),
            ),
      ],
      iconActions: [
        if (_docked)
          IconButtonData(
            glyph: AppGlyphs.search,
            tooltip: appLocalizations.panelQuickOpen,
            onPressed: _quickOpen,
          ),
        IconButtonData(
          glyph: AppGlyphs.refresh,
          tooltip: appLocalizations.refresh,
          isLoading: _refreshing || firstLoad,
          onPressed: _refresh,
        ),
      ],
      menuItems: actions,
      body: server == null
          ? const SizedBox.shrink()
          : _buildSections(appLocalizations, server, overview),
    );
    return PanelBackdrop(child: scaffold);
  }
}

class _PanelDesktopPlace {
  String? serverId;
  var tab = PanelDesktopTab.overview;
  var terminalSerial = 0;
  final _windowsByServer = <String, PanelWindows>{};

  final _terminals = <PanelTerminalApp, PanelTerminalSession>{};

  PanelWindows windowsFor(String serverId) =>
      _windowsByServer.putIfAbsent(serverId, PanelWindows.new);

  PanelTerminalSession terminalFor(PanelTerminalApp app) => _terminals
      .putIfAbsent(app, () => PanelTerminalSession(command: app.command));

  void pruneTerminals() {
    final open = {
      for (final windows in _windowsByServer.values)
        ...windows.openApps.whereType<PanelTerminalApp>(),
    };
    _terminals.removeWhere((app, session) {
      if (open.contains(app)) {
        return false;
      }
      session.dispose();
      return true;
    });
  }

  void closeTerminals() {
    for (final session in _terminals.values) {
      session.dispose();
    }
    _terminals.clear();
  }
}

bool _firstLoad(AsyncValue<PanelOverview> overview) =>
    overview.isLoading && !overview.hasValue && !overview.hasError;

/// The body under a floating dock, placed as the home page places its own.
class _DockFrame extends StatelessWidget {
  const _DockFrame({
    required this.docked,
    required this.dock,
    required this.child,
  });

  final bool docked;
  final Widget dock;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BottomInsetScope(
            inset: docked ? NavigationDock.insetOf(context) : 0,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: docked,
              child: child,
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: AnimatedVisibility.bottomNavigation(
            visible: docked,
            child: BarItemPresence.foot(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeLeft: true,
                removeRight: true,
                child: dock,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A section on a phone: off stage, still and out of focus while another
/// shows, so what it polls waits for its return.
class _TabSlot extends StatelessWidget {
  const _TabSlot({
    super.key,
    required this.active,
    required this.pageActive,
    required this.opacity,
    required this.child,
  });

  final bool active;

  /// Whether the desktop's page shows, which a section can only narrow.
  final bool pageActive;
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !active,
      child: PageActivityScope(
        isActive: active && pageActive,
        child: TickerMode(
          enabled: active,
          child: ExcludeFocus(
            excluding: !active,
            child: FadeTransition(opacity: opacity, child: child),
          ),
        ),
      ),
    );
  }
}

const _pollInterval = Duration(seconds: 30);

/// Asks a panel that never answered again on coming into view and every 30
/// seconds; once it has, the overview asks while it shows. [keepsOverview]
/// asks for both, overview and host health, while no overview window shows.
/// [suspended] leaves reconnecting to the desktop's backoff, or to the user
/// once that has stopped.
class _PanelPolling extends ConsumerStatefulWidget {
  const _PanelPolling({
    required this.serverId,
    required this.answered,
    this.keepsOverview = false,
    this.suspended = false,
    required this.child,
  });

  final String serverId;
  final bool answered;
  final bool keepsOverview;
  final bool suspended;
  final Widget child;

  @override
  ConsumerState<_PanelPolling> createState() => _PanelPollingState();
}

class _PanelPollingState extends ConsumerState<_PanelPolling>
    with
        WidgetsBindingObserver,
        ActivePollingMixin<_PanelPolling>,
        RouteMotionHoldMixin<_PanelPolling> {
  /// Not when the panel only just answered or an overview window only just
  /// stopped asking.
  var _askOnStart = true;

  @override
  Duration get pollInterval => _pollInterval;

  @override
  bool get pollOnStart => _askOnStart;

  @override
  bool get canPoll =>
      super.canPoll &&
      !widget.suspended &&
      (!widget.answered || widget.keepsOverview);

  @override
  void didUpdateWidget(_PanelPolling oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverId != widget.serverId) {
      _askOnStart = true;
    } else if (widget.answered &&
        (!oldWidget.answered ||
            (widget.keepsOverview && !oldWidget.keepsOverview))) {
      _askOnStart = false;
    }
    if (oldWidget.serverId != widget.serverId ||
        oldWidget.answered != widget.answered ||
        oldWidget.keepsOverview != widget.keepsOverview ||
        oldWidget.suspended != widget.suspended) {
      restartPolling();
    }
  }

  @override
  Future<void> poll(PollGuard isCurrent) {
    _askOnStart = true;
    return _askAgain(
      this,
      ref,
      widget.serverId,
      isCurrent,
      hostHealth: !widget.answered || widget.keepsOverview,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

Future<void> _askAgain(
  RouteMotionHoldMixin hold,
  WidgetRef ref,
  String serverId,
  PollGuard isCurrent, {
  bool hostHealth = true,
}) async {
  await whenNothingAnimates();
  if (!isCurrent()) {
    return;
  }
  hold.updateWhenRouteSettled(
    () => panelAskAgain(ref, serverId, [
      panelOverviewProvider(serverId),
      if (hostHealth) panelHostHealthProvider(serverId),
    ]),
  );
}

/// The panel's own reason, unless it only says the pairing is gone, which
/// "needs pairing again" already does.
String? _pairingCause(AppLocalizations appLocalizations, Object error) =>
    panelPairingIssueOf(error) == PanelPairingIssue.missing
    ? null
    : userFacingErrorMessage(error, appLocalizations);
