import 'package:fl_clash/views/profiles/panel/desktop/desktop_apps.dart';
import 'package:fl_clash/views/profiles/panel/desktop/desktop_windows.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _lines = PanelFunctionApp(PanelFunction.lines);
const _visitors = PanelFunctionApp(PanelFunction.visitors);
const _overview = PanelFunctionApp(PanelFunction.overview);
const _nginx = PanelSoftwareApp('nginx');
const _bounds = Rect.fromLTWH(0, 0, 1200, 800);
const _zoomArea = Rect.fromLTWH(0, 0, 1200, 720);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  PanelWindows desktop() {
    final windows = PanelWindows()
      ..layOut(bounds: _bounds, zoomArea: _zoomArea);
    addTearDown(windows.dispose);
    return windows;
  }

  test('a first window opens centered, the next cascades off the front one, '
      'and one that would run off the desktop starts over at its top left', () {
    final windows = desktop();

    final lines = windows.open(_lines);
    final visitors = windows.open(_visitors);
    final overview = windows.open(_overview);

    expect(lines.frame.value, const Rect.fromLTWH(270, 40, 660, 600));
    expect(visitors.frame.value, const Rect.fromLTWH(298, 68, 660, 600));
    expect(overview.frame.value, const Rect.fromLTWH(48, 24, 880, 640));
    expect(windows.windows, [lines, visitors, overview]);
    expect(windows.focused, overview);
  });

  test('opening an app again raises its window, out of the dock if '
      'minimized, in place of another', () {
    final windows = desktop();
    var changes = 0;
    windows.addListener(() => changes++);
    final lines = windows.open(_lines);
    windows
      ..open(_visitors)
      ..minimize(lines);

    expect(lines.isMinimized, isTrue);
    expect(windows.focused?.app, _visitors);
    expect(windows.openApps, [_lines, _visitors]);

    expect(windows.open(_lines), same(lines));
    expect(lines.isShown, isTrue);
    expect(windows.windows.last, lines);
    expect(windows.focused, lines);
    expect(changes, 4);
  });

  test('focus goes to the frontmost window still shown and back to one '
      'clicked, out of the dock', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    final visitors = windows.open(_visitors);
    final overview = windows.open(_overview);

    windows.minimize(overview);
    expect(windows.focused, visitors);
    windows.close(visitors);
    expect(windows.focused, lines);
    windows.minimize(lines);
    expect(windows.focused, isNull);

    windows.focus(overview);
    expect(overview.isShown, isTrue);
    expect(windows.focused, overview);
    expect(windows.windows.last, overview);
  });

  test('a closing window gives its app up at once and goes once removed', () {
    final windows = desktop();
    final lines = windows.open(_lines);

    windows.close(lines);

    expect(lines.isClosing, isTrue);
    expect(windows.windowOf(_lines), isNull);
    expect(windows.openApps, isEmpty);
    expect(windows.focused, isNull);

    final reopened = windows.open(_lines);
    expect(reopened, isNot(same(lines)));
    expect(windows.windows, [lines, reopened]);

    windows.remove(lines);
    expect(windows.windows, [reopened]);
  });

  test('a window with a sheet up stays open until the sheet goes, but '
      'minimizes', () {
    final windows = desktop();
    final lines = windows.open(_lines)..sheetsUp = 1;

    windows.close(lines);
    expect(lines.isClosing, isFalse);
    windows.minimize(lines);
    expect(lines.isMinimized, isTrue);

    lines.sheetsUp = 0;
    windows.close(lines);
    expect(lines.isClosing, isTrue);
  });

  test('closing all leaves only a window whose sheet is up', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    final nginx = windows.open(_nginx)..sheetsUp = 1;

    windows.closeAll();

    expect(lines.isClosing, isTrue);
    expect(nginx.isClosing, isFalse);
    expect(windows.openApps, [_nginx]);
  });

  test('zoom fills the desktop above the dock and gives the old frame back; '
      'a drag out of zoom keeps the old size under the pointer', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    final placed = lines.frame.value;
    windows.open(_visitors);

    windows.toggleZoom(lines);
    expect(lines.isZoomed, isTrue);
    expect(lines.frame.value, _zoomArea);
    expect(windows.focused, lines);

    windows.toggleZoom(lines);
    expect(lines.isZoomed, isFalse);
    expect(lines.frame.value, placed);

    windows
      ..toggleZoom(lines)
      ..move(lines, const Offset(10, 20));
    expect(lines.isZoomed, isFalse);
    expect(lines.frame.value, const Rect.fromLTWH(280, 20, 660, 600));
  });

  test('a resize keeps the smallest frame and the top edge under the menu '
      'bar; a drag keeps enough of the window on the desktop to drag it '
      'back', () {
    final windows = desktop();
    final lines = windows.open(_lines);

    windows.resize(lines, Alignment.topLeft, const Offset(-50, -100));
    expect(lines.frame.value, const Rect.fromLTRB(220, 0, 930, 640));

    windows.resize(lines, Alignment.bottomRight, const Offset(-1000, -1000));
    expect(lines.frame.value.size, panelWindowMinSize);

    windows.resize(lines, Alignment.centerRight, const Offset(40, 0));
    expect(lines.frame.value, const Rect.fromLTRB(220, 0, 640, 320));

    windows.move(lines, const Offset(-2000, 2000));
    expect(lines.frame.value.topLeft, const Offset(-324, 704));

    windows.move(lines, const Offset(4000, -4000));
    expect(lines.frame.value.topLeft, const Offset(1104, 0));
  });

  test('a smaller desktop brings windows back onto it and a zoomed one '
      'fills its new area', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    final visitors = windows.open(_visitors);
    windows.toggleZoom(visitors);
    var changes = 0;
    windows.addListener(() => changes++);

    const bounds = Rect.fromLTWH(0, 0, 800, 600);
    const zoomArea = Rect.fromLTWH(0, 0, 800, 520);
    windows.layOut(bounds: bounds, zoomArea: zoomArea);

    expect(lines.frame.value, const Rect.fromLTWH(270, 40, 660, 552));
    expect(visitors.frame.value, zoomArea);
    expect(changes, 0);

    windows.layOut(bounds: bounds, zoomArea: zoomArea);
    windows.toggleZoom(visitors);
    expect(visitors.frame.value, const Rect.fromLTWH(298, 68, 660, 552));
  });
  test('a snapshot restores order, frames, zoom and minimization, leaving '
      'software out when the server no longer installs it', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    final visitors = windows.open(_visitors);
    final nginx = windows.open(_nginx);
    final linesFrame = lines.frame.value.shift(const Offset(-40, 30));
    final visitorsFrame = visitors.frame.value;
    windows
      ..move(lines, const Offset(-40, 30))
      ..minimize(nginx)
      ..toggleZoom(visitors);

    final layout = windows.snapshot();
    final restored = desktop();
    restored.restore(layout, includeSoftware: (_) => true);

    expect(restored.openApps, [_lines, _nginx, _visitors]);
    expect(restored.windows[0].frame.value, linesFrame);
    expect(restored.windows[1].isMinimized, isTrue);
    expect(restored.windows[2].isZoomed, isTrue);
    expect(restored.windows[2].frame.value, _zoomArea);
    restored.toggleZoom(restored.windows[2]);
    expect(restored.windows[2].frame.value, visitorsFrame);

    final withoutSoftware = desktop();
    withoutSoftware.restore(layout, includeSoftware: (_) => false);
    expect(withoutSoftware.openApps, [_lines, _visitors]);

    final openedFirst = desktop();
    final overview = openedFirst.open(_overview);
    openedFirst.restore(layout, includeSoftware: (_) => true);
    expect(openedFirst.openApps, [_lines, _nginx, _visitors, _overview]);
    expect(openedFirst.windows.last, overview);
  });

  test('a drag out of zoom rebuilds the desktop, which shows the grips '
      'again', () {
    final windows = desktop();
    final lines = windows.open(_lines);
    windows.toggleZoom(lines);
    var rebuilds = 0;
    windows.addListener(() => rebuilds++);

    windows.move(lines, const Offset(10, 20));
    expect(lines.isZoomed, isFalse);
    expect(rebuilds, 1);

    windows.move(lines, const Offset(10, 20));
    expect(rebuilds, 1);
  });

  test('a resize never takes the edges it moves past where a drag could '
      'bring the window back', () {
    final windows = desktop();
    final lines = windows.open(_lines);

    windows.move(lines, const Offset(4000, 4000));
    expect(lines.frame.value.topLeft, const Offset(1104, 704));
    windows.resize(lines, Alignment.centerLeft, const Offset(400, 0));
    expect(lines.frame.value.left, 1104);
    windows.resize(lines, Alignment.topCenter, const Offset(0, 400));
    expect(lines.frame.value.top, 704);

    windows.move(lines, const Offset(-4000, 0));
    final width = lines.frame.value.width;
    expect(lines.frame.value.left, 96 - width);
    windows.resize(lines, Alignment.centerRight, const Offset(-400, 0));
    expect(lines.frame.value.right, 96);
  });

  test('a layout saved on a larger screen comes back onto this desktop', () {
    final windows = desktop();
    windows.restore([
      {
        'app': {'type': 'function', 'id': 'lines'},
        'frame': [2400.0, 1600.0, 660.0, 600.0],
        'zoomed': false,
        'minimized': false,
      },
      {
        'app': {'type': 'function', 'id': 'visitors'},
        'frame': [0.0, 0.0, 3000.0, 2000.0],
        'zoomed': true,
        'minimized': false,
      },
    ], includeSoftware: (_) => true);

    final [lines, visitors] = windows.windows;
    expect(lines.frame.value, const Rect.fromLTWH(1104, 704, 660, 600));
    expect(visitors.frame.value, _zoomArea);
    windows.toggleZoom(visitors);
    expect(visitors.frame.value, const Rect.fromLTWH(0, 0, 1152, 752));
  });

  test('opening a window raises a geometry callback but not a rebuild one', () {
    final windows = desktop();
    var rebuilds = 0;
    var geometry = 0;
    windows
      ..addListener(() => rebuilds++)
      ..onGeometryChanged = () => geometry++;
    final lines = windows.open(_lines);

    windows.move(lines, const Offset(1, 1));

    expect(geometry, greaterThan(0));
    expect(rebuilds, 1);
  });
}
