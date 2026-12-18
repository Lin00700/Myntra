import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/panel_admin.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const panelMenuBarHeight = 32.0;
const _itemHeight = 24.0;
const _edgeInset = 10.0;

var _timeZonesReady = false;

/// The bar across the top of the desktop, frosted over the wallpaper: menus
/// at its start, status items at its end, clear of the window's own controls.
class PanelMenuBar extends StatelessWidget {
  const PanelMenuBar({
    super.key,
    required this.leading,
    required this.trailing,
  });

  final List<Widget> leading;
  final List<Widget> trailing;

  static double heightOf(BuildContext context) =>
      math.max(panelMenuBarHeight, ViewScope.windowControlsOf(context).height);

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dark = colorScheme.brightness == Brightness.dark;
    final controls = ViewScope.windowControlsOf(context);
    return SizedBox(
      height: heightOf(context),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: ColoredBox(
            color: (dark ? Colors.black : Colors.white).withValues(
              alpha: dark ? 0.34 : 0.46,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: math.max(controls.width, _edgeInset),
                end: _edgeInset,
              ),
              child: DefaultTextStyle.merge(
                style: AppTextStyle.footnote
                    .of(context)
                    .copyWith(color: colorScheme.onSurface),
                child: Row(
                  spacing: 2,
                  children: [...leading, const Spacer(), ...trailing],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A menu bar item: its menu drops from under it, as a macOS menu does, or
/// it acts at once.
class PanelMenuBarItem extends StatefulWidget {
  const PanelMenuBarItem({
    super.key,
    required this.child,
    required this.label,
    this.glyphOnly = false,
    this.menu,
    this.onPressed,
  });

  final Widget child;

  /// What it reads as, for one that shows only a glyph or a reading.
  final String label;

  /// Whether it shows only a glyph, whose [label] hovering it then shows.
  final bool glyphOnly;
  final List<PopupMenuItem> Function()? menu;
  final VoidCallback? onPressed;

  @override
  State<PanelMenuBarItem> createState() => _PanelMenuBarItemState();
}

class _PanelMenuBarItemState extends State<PanelMenuBarItem> {
  var _hovered = false;
  var _open = false;

  Future<void> _openMenu() async {
    final items = widget.menu?.call();
    final navigator = Navigator.of(context);
    final navigatorBox = navigator.context.findRenderObject();
    final box = context.findRenderObject();
    if (items == null ||
        items.isEmpty ||
        navigatorBox is! RenderBox ||
        box is! RenderBox) {
      return;
    }
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(navigatorBox),
      Offset.zero & box.size,
    );
    setState(() => _open = true);
    await navigator.push(
      AnchoredPopupRoute<void>(
        barrierLabel: UiLocalizations.of(context).close,
        placement: PopupPlacement.belowPoint,
        anchorOf: () => Offset(rect.left, rect.bottom + 4) & Size.zero,
        builder: (_) => PopupMenu(items: items),
      ),
    );
    if (mounted) {
      setState(() => _open = false);
    }
  }

  void _press() {
    if (widget.menu != null) {
      unawaited(_openMenu());
      return;
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final enabled = widget.menu != null || widget.onPressed != null;
    final highlight = _open
        ? 0.16
        : _hovered && enabled
        ? 0.08
        : 0.0;
    final item = Semantics(
      button: true,
      enabled: enabled,
      label: widget.glyphOnly ? null : widget.label,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _press : null,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: AppShape.xs,
              color: colorScheme.onSurface.withValues(alpha: highlight),
            ),
            child: SizedBox(
              height: _itemHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  widthFactor: 1,
                  child: ExcludeSemantics(child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.glyphOnly) {
      return item;
    }
    return Tooltip(message: widget.label, child: item);
  }
}

/// The menu-bar clock, kept to the minute. Its server time uses the time
/// zone saved in the panel's settings, not a fixed offset of the moment.
class PanelMenuBarClock extends ConsumerStatefulWidget {
  const PanelMenuBarClock({super.key, required this.serverId});

  final String serverId;

  @override
  ConsumerState<PanelMenuBarClock> createState() => _PanelMenuBarClockState();
}

class _PanelMenuBarClockState extends ConsumerState<PanelMenuBarClock> {
  Timer? _timer;
  var _now = DateTime.now();
  var _mode = PanelClockMode.local;
  bool? _hour12;

  @override
  void initState() {
    super.initState();
    _schedule();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(PanelMenuBarClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverId != widget.serverId) {
      setState(() {
        _mode = PanelClockMode.local;
        _hour12 = null;
      });
      unawaited(_load());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final serverId = widget.serverId;
    final mode = await preferences.getPanelClockMode(serverId);
    final hour12 = await preferences.getPanelClockHour12(serverId);
    if (!mounted || widget.serverId != serverId) {
      return;
    }
    setState(() {
      _mode = mode ?? PanelClockMode.local;
      _hour12 = hour12;
    });
  }

  void _schedule() {
    final now = DateTime.now();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    _timer = Timer(next.difference(now), () {
      if (!mounted) {
        return;
      }
      setState(() => _now = DateTime.now());
      _schedule();
    });
  }

  void _pickMode(PanelClockMode mode) {
    setState(() => _mode = mode);
    unawaited(preferences.savePanelClockMode(widget.serverId, mode));
  }

  void _pickHour12(bool? hour12) {
    setState(() => _hour12 = hour12);
    unawaited(preferences.savePanelClockHour12(widget.serverId, hour12));
  }

  DateTime? _serverTime(String zoneName) {
    if (_mode == PanelClockMode.local || zoneName.isEmpty) {
      return null;
    }
    try {
      if (!_timeZonesReady) {
        tz_data.initializeTimeZones();
        _timeZonesReady = true;
      }
      return tz.TZDateTime.now(tz.getLocation(zoneName));
    } catch (_) {
      return null;
    }
  }

  String _format(BuildContext context, DateTime time) {
    final minute = time.minute.toString().padLeft(2, '0');
    final use12 = _hour12 ?? !MediaQuery.alwaysUse24HourFormatOf(context);
    if (!use12) {
      return '${time.hour.toString().padLeft(2, '0')}:$minute';
    }
    final l = context.appLocalizations;
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final meridiem = time.hour < 12 ? l.panelClockAm : l.panelClockPm;
    return '$hour:$minute $meridiem';
  }

  List<PopupMenuItem> _items(BuildContext context) {
    final l = context.appLocalizations;
    return [
      for (final mode in PanelClockMode.values)
        PopupMenuItem(
          label: mode.label,
          checked: mode == _mode,
          onPressed: () => _pickMode(mode),
        ),
      PopupMenuItem(
        label: l.panelClockSystemFormat,
        checked: _hour12 == null,
        section: const PopupMenuSection(),
        onPressed: () => _pickHour12(null),
      ),
      PopupMenuItem(
        label: l.panelClock12Hour,
        checked: _hour12 == true,
        onPressed: () => _pickHour12(true),
      ),
      PopupMenuItem(
        label: l.panelClock24Hour,
        checked: _hour12 == false,
        onPressed: () => _pickHour12(false),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final settings = ref.watch(panelSettingsProvider(widget.serverId));
    final serverTime = _serverTime(settings.value?.timeZone ?? '');
    final local = _format(context, _now);
    final text = switch (_mode) {
      PanelClockMode.local => local,
      PanelClockMode.server =>
        serverTime == null ? local : _format(context, serverTime),
      PanelClockMode.both =>
        serverTime == null ? local : '$local · ${_format(context, serverTime)}',
    };
    return PanelMenuBarItem(
      label: l.panelClock,
      menu: () => _items(context),
      child: Text(
        text,
        style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
      ),
    );
  }
}
