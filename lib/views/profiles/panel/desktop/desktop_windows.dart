import 'dart:math' as math;

import 'package:fl_clash/views/profiles/panel/desktop/desktop_apps.dart';
import 'package:flutter/widgets.dart';

const panelWindowMinSize = Size(380, 320);

/// How much of a window stays on the desktop however far it is dragged off.
const _keptOnDesktop = 96.0;
const _cascade = Offset(28, 28);
const _margin = 24.0;
const _snapReach = 16.0;
const _tileGap = 16.0;

/// One window of a panel desktop. Its frame is a listenable of its own, so a
/// drag moves the window without building anything else.
class PanelWindow {
  PanelWindow._(this.app, Rect frame) : frame = ValueNotifier(frame);

  final PanelDesktopApp app;
  final ValueNotifier<Rect> frame;
  GlobalKey<NavigatorState>? _navigatorKey;

  NavigatorState? get navigator => _navigatorKey?.currentState;

  void attachNavigator(GlobalKey<NavigatorState> key) => _navigatorKey = key;

  void detachNavigator(GlobalKey<NavigatorState> key) {
    if (identical(_navigatorKey, key)) {
      _navigatorKey = null;
    }
  }

  /// How many sheets and dialogs are up over the window's pages: while any
  /// is, the window stays open, as macOS keeps a window with a sheet.
  int sheetsUp = 0;

  bool get hasSheet => sheetsUp > 0;

  Rect? _unzoomed;
  var _minimized = false;
  var _closing = false;

  bool get isZoomed => _unzoomed != null;

  bool get isMinimized => _minimized;

  /// On its way out: it plays its exit and then goes.
  bool get isClosing => _closing;

  bool get isShown => !_minimized && !_closing;
}

/// The windows open on a panel desktop, frontmost last.
class PanelWindows extends ChangeNotifier {
  /// A window's frame moved or resized; unlike [notifyListeners], this does
  /// not ask the desktop to build again.
  void Function()? onGeometryChanged;

  final _windows = <PanelWindow>[];
  final _untiled = <PanelWindow, ({Rect frame, Rect? unzoomed})>{};
  var _bounds = Rect.zero;
  var _zoomArea = Rect.zero;
  Rect? _snapPreview;
  var _tiled = false;

  Rect? get snapPreview => _snapPreview;

  bool get isTiled => _tiled;

  List<PanelWindow> get windows => List.unmodifiable(_windows);

  List<PanelWindow> get _shown => [
    for (final window in _windows)
      if (window.isShown) window,
  ];

  PanelWindow? get focused {
    for (final window in _windows.reversed) {
      if (window.isShown) {
        return window;
      }
    }
    return null;
  }

  PanelWindow? windowOf(PanelDesktopApp app) {
    for (final window in _windows) {
      if (window.app == app && !window.isClosing) {
        return window;
      }
    }
    return null;
  }

  Iterable<PanelDesktopApp> get openApps =>
      _windows.where((window) => !window.isClosing).map((window) => window.app);

  /// Where windows live, and the part of it a zoomed window fills, clear of
  /// the dock. Windows that fall off a smaller desktop come back onto it.
  void layOut({required Rect bounds, required Rect zoomArea}) {
    if (bounds == _bounds && zoomArea == _zoomArea) {
      return;
    }
    _bounds = bounds;
    _zoomArea = zoomArea;
    _exitTile();
    for (final window in _windows) {
      window.frame.value = window.isZoomed
          ? zoomArea
          : _kept(_fitted(window.frame.value));
    }
  }

  PanelWindow open(PanelDesktopApp app) {
    final existing = windowOf(app);
    if (existing != null) {
      focus(existing);
      return existing;
    }
    _exitTile();
    final window = PanelWindow._(app, _placed(app.windowSize));
    _windows.add(window);
    _watch(window);
    notifyListeners();
    return window;
  }

  void focus(PanelWindow window) {
    if (window.isClosing) {
      return;
    }
    if (_tiled) {
      _exitTile();
      _raise(window);
      window._minimized = false;
      notifyListeners();
      return;
    }
    if (identical(focused, window)) {
      return;
    }
    window._minimized = false;
    _raise(window);
    notifyListeners();
  }

  bool focusNext() {
    final shown = _shown;
    if (shown.length < 2) {
      return false;
    }
    final current = focused;
    final at = current == null ? -1 : shown.indexOf(current);
    focus(shown[(at + 1) % shown.length]);
    return true;
  }

  void minimize(PanelWindow window) {
    if (!window.isShown) {
      return;
    }
    _exitTile();
    window._minimized = true;
    notifyListeners();
  }

  void close(PanelWindow window) {
    if (window.isClosing || window.hasSheet) {
      return;
    }
    _exitTile();
    window._closing = true;
    notifyListeners();
  }

  void remove(PanelWindow window) {
    if (_windows.remove(window)) {
      window.frame.removeListener(_geometryChanged);
      notifyListeners();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => window.frame.dispose(),
      );
    }
  }

  /// Closes every window that can close. One with a sheet up stays open, as
  /// it does when closed on its own.
  void closeAll() {
    _exitTile();
    var changed = false;
    for (final window in _windows) {
      if (!window.isClosing && !window.hasSheet) {
        window._closing = true;
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void toggleZoom(PanelWindow window) {
    _exitTile();
    final unzoomed = window._unzoomed;
    if (unzoomed != null) {
      window._unzoomed = null;
      window.frame.value = _kept(_fitted(unzoomed));
    } else {
      window._unzoomed = window.frame.value;
      window.frame.value = _zoomArea;
    }
    _raise(window);
    notifyListeners();
  }

  void move(PanelWindow window, Offset delta) {
    final leaving = window._unzoomed != null;
    final frame = leaving
        ? _leaveZoom(window, delta)
        : window.frame.value.shift(delta);
    window.frame.value = _kept(frame);
    if (leaving) {
      notifyListeners();
    }
  }

  /// A window dragged out of zoom takes its old size back under the pointer.
  Rect _leaveZoom(PanelWindow window, Offset delta) {
    final zoomed = window.frame.value;
    final size = window._unzoomed!.size;
    window._unzoomed = null;
    final left = zoomed.left + (zoomed.width - size.width) / 2;
    return Rect.fromLTWH(
      left,
      zoomed.top,
      size.width,
      size.height,
    ).shift(delta);
  }

  void resize(PanelWindow window, Alignment grip, Offset delta) {
    window._unzoomed = null;
    final frame = window.frame.value;
    var left = frame.left;
    var top = frame.top;
    var right = frame.right;
    var bottom = frame.bottom;
    const min = panelWindowMinSize;
    final kept = !_bounds.isEmpty;
    if (grip.x < 0) {
      left = math.min(left + delta.dx, right - min.width);
      if (kept) {
        left = math.min(left, _bounds.right - _keptOnDesktop);
      }
    } else if (grip.x > 0) {
      right = math.max(right + delta.dx, left + min.width);
      if (kept) {
        right = math.max(right, _bounds.left + _keptOnDesktop);
      }
    }
    if (grip.y < 0) {
      top = math.min(
        math.max(top + delta.dy, _bounds.top),
        bottom - min.height,
      );
      if (kept) {
        top = math.min(top, _bounds.bottom - _keptOnDesktop);
      }
    } else if (grip.y > 0) {
      bottom = math.max(bottom + delta.dy, top + min.height);
    }
    window.frame.value = Rect.fromLTRB(left, top, right, bottom);
  }

  /// The layout to restore after Myntra starts again, frontmost last. A
  /// zoomed frame saves the frame zooming returns to, not the desktop-filling
  /// one every window shares.
  List<Map<String, Object?>> snapshot() {
    final layout = <Map<String, Object?>>[];
    for (final window in _windows) {
      if (window.isClosing) continue;
      final app = _appToJson(window.app);
      if (app == null) continue;
      final before = _untiled[window];
      final unzoomed = before == null ? window._unzoomed : before.unzoomed;
      layout.add({
        'app': app,
        'frame': _frameToJson(unzoomed ?? before?.frame ?? window.frame.value),
        'zoomed': unzoomed != null,
        'minimized': window.isMinimized,
      });
    }
    return layout;
  }

  /// Restores a saved layout behind anything the user already opened.
  /// Software windows whose server no longer installs the software are left
  /// out.
  void restore(
    List<Map<String, Object?>> layout, {
    required bool Function(PanelSoftwareApp app) includeSoftware,
  }) {
    final restored = <PanelWindow>[];
    for (final item in layout) {
      final app = _appFromJson(item['app']);
      final frame = app == null ? null : _frameFromJson(item['frame']);
      if (app == null ||
          frame == null ||
          (app is PanelSoftwareApp && !includeSoftware(app)) ||
          restored.any((window) => window.app == app) ||
          _windows.any((window) => window.app == app)) {
        continue;
      }
      final placed = _kept(_fitted(frame));
      final window = PanelWindow._(app, placed)
        .._minimized = item['minimized'] == true;
      if (item['zoomed'] == true) {
        window._unzoomed = placed;
        if (!_zoomArea.isEmpty) {
          window.frame.value = _zoomArea;
        }
      }
      restored.add(window);
    }
    if (restored.isEmpty) {
      return;
    }
    _windows.insertAll(0, restored);
    for (final window in restored) {
      _watch(window);
    }
    notifyListeners();
  }

  void _watch(PanelWindow window) => window.frame.addListener(_geometryChanged);

  void _geometryChanged() => onGeometryChanged?.call();

  Rect? _snapFrame(Offset point) {
    final room = _zoomArea.isEmpty ? _bounds : _zoomArea;
    if (room.isEmpty) {
      return null;
    }
    if (point.dy <= room.top + _snapReach) {
      return room;
    }
    final half = room.width / 2;
    if (point.dx <= room.left + _snapReach) {
      return Rect.fromLTWH(room.left, room.top, half, room.height);
    }
    if (point.dx >= room.right - _snapReach) {
      return Rect.fromLTWH(room.left + half, room.top, half, room.height);
    }
    return null;
  }

  void previewSnap(Offset point) {
    final next = _snapFrame(point);
    if (next == _snapPreview) {
      return;
    }
    _snapPreview = next;
    notifyListeners();
  }

  void dropSnap(PanelWindow window, Offset point) {
    final frame = _snapFrame(point);
    final hadPreview = _snapPreview != null;
    _snapPreview = null;
    if (frame == null) {
      if (hadPreview) {
        notifyListeners();
      }
      return;
    }
    _exitTile();
    if (frame == _zoomArea) {
      window._unzoomed ??= window.frame.value;
    } else {
      window._unzoomed = null;
    }
    window.frame.value = frame;
    _raise(window);
    notifyListeners();
  }

  void cancelSnap() {
    if (_snapPreview == null) {
      return;
    }
    _snapPreview = null;
    notifyListeners();
  }

  void tile() {
    if (_tiled) {
      return;
    }
    final shown = _shown;
    final room = _zoomArea.isEmpty ? _bounds : _zoomArea;
    if (shown.isEmpty || room.isEmpty) {
      return;
    }
    _untiled
      ..clear()
      ..addEntries([
        for (final window in shown)
          MapEntry(window, (
            frame: window.frame.value,
            unzoomed: window._unzoomed,
          )),
      ]);
    final columns = math.sqrt(shown.length).ceil();
    final rows = (shown.length / columns).ceil();
    final width = (room.width - _tileGap * (columns + 1)) / columns;
    final height = (room.height - _tileGap * (rows + 1)) / rows;
    for (final (index, window) in shown.indexed) {
      final left =
          room.left + _tileGap + (index % columns) * (width + _tileGap);
      final top =
          room.top + _tileGap + (index ~/ columns) * (height + _tileGap);
      window._unzoomed = null;
      window.frame.value = Rect.fromLTWH(left, top, width, height);
    }
    _tiled = true;
    notifyListeners();
  }

  void _exitTile() {
    if (!_tiled) {
      return;
    }
    _tiled = false;
    for (final MapEntry(key: window, value: before) in _untiled.entries) {
      if (!_windows.contains(window)) {
        continue;
      }
      window._unzoomed = before.unzoomed;
      window.frame.value = before.frame;
    }
    _untiled.clear();
  }

  void _raise(PanelWindow window) {
    _windows
      ..remove(window)
      ..add(window);
  }

  Rect _fitted(Rect frame) {
    final room = _bounds.deflate(_margin);
    if (room.isEmpty) {
      return frame;
    }
    final width = frame.width
        .clamp(math.min(panelWindowMinSize.width, room.width), room.width)
        .toDouble();
    final height = frame.height
        .clamp(math.min(panelWindowMinSize.height, room.height), room.height)
        .toDouble();
    return frame.topLeft & Size(width, height);
  }

  Rect _placed(Size size) {
    final room = _zoomArea.isEmpty ? _bounds : _zoomArea;
    final fitted = _fitted(Offset.zero & size).size;
    final anchor = focused?.frame.value.topLeft;
    var origin = anchor == null
        ? Offset(
            room.left + (room.width - fitted.width) / 2,
            room.top + math.max(_margin, (room.height - fitted.height) / 3),
          )
        : anchor + _cascade;
    if (origin.dx + fitted.width > room.right - _margin ||
        origin.dy + fitted.height > room.bottom) {
      origin = room.topLeft + const Offset(_margin * 2, _margin);
    }
    return _kept(origin & fitted);
  }

  /// Keeps the title strip under the menu bar's edge and enough of the window
  /// on the desktop to drag it back.
  Rect _kept(Rect frame) {
    if (_bounds.isEmpty) {
      return frame;
    }
    final dx = frame.left
        .clamp(
          _bounds.left - frame.width + _keptOnDesktop,
          math.max(_bounds.left, _bounds.right - _keptOnDesktop),
        )
        .toDouble();
    final dy = frame.top
        .clamp(
          _bounds.top,
          math.max(_bounds.top, _bounds.bottom - _keptOnDesktop),
        )
        .toDouble();
    return Offset(dx, dy) & frame.size;
  }

  /// Null for a terminal: its window holds a live shell session, which does
  /// not survive a restart.
  static Map<String, Object?>? _appToJson(PanelDesktopApp app) => switch (app) {
    PanelFunctionApp(:final function) => {
      'type': 'function',
      'id': function.name,
    },
    PanelSoftwareApp(:final id) => {'type': 'software', 'id': id},
    PanelTerminalApp() => null,
  };

  static PanelDesktopApp? _appFromJson(Object? json) {
    if (json is! Map) {
      return null;
    }
    final id = json['id'];
    if (id is! String) {
      return null;
    }
    switch (json['type']) {
      case 'function':
        for (final function in PanelFunction.values) {
          if (function.name == id) {
            return PanelFunctionApp(function);
          }
        }
      case 'software':
        if (id.isNotEmpty) {
          return PanelSoftwareApp(id);
        }
    }
    return null;
  }

  static List<double> _frameToJson(Rect frame) => [
    frame.left,
    frame.top,
    frame.width,
    frame.height,
  ];

  static Rect? _frameFromJson(Object? json) {
    if (json is! List || json.length != 4) {
      return null;
    }
    final values = [
      for (final value in json)
        if (value is num) value.toDouble(),
    ];
    if (values.length != 4 ||
        values.any((value) => !value.isFinite) ||
        values[2] <= 0 ||
        values[3] <= 0) {
      return null;
    }
    return Rect.fromLTWH(values[0], values[1], values[2], values[3]);
  }

  @override
  void dispose() {
    for (final window in _windows) {
      window.frame.removeListener(_geometryChanged);
      window.frame.dispose();
    }
    super.dispose();
  }
}
