import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart';

/// Flover Sky's palette: the day sky in light mode, its night stage in dark.
@immutable
class SkyColors {
  const SkyColors._({
    required this.gradient,
    required this.clouds,
    required this.land,
    required this.stars,
    required this.card,
    required this.cardEdge,
    required this.paper,
    required this.well,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.danger,
    required this.primary,
    required this.onPrimary,
    required this.shadow,
  });

  factory SkyColors.of(BuildContext context) =>
      context.colorScheme.brightness == Brightness.dark ? dark : light;

  static const light = SkyColors._(
    gradient: [
      Color(0xFFB7CDE6),
      Color(0xFFCFDFF0),
      Color(0xFFE6EFF8),
      Color(0xFFF3E9F0),
    ],
    clouds: [Color(0x99FFFFFF), Color(0x80F8FBFE), Color(0x8CFBE3EE)],
    land: Color(0x8C7E9BC0),
    stars: [],
    card: Color(0xBFF8FBFE),
    cardEdge: Color(0x99FFFFFF),
    paper: Color(0xFFF8FBFE),
    well: Color(0xFFE6EFF8),
    ink: Color(0xFF1B2738),
    inkMuted: Color(0xFF40516A),
    accent: Color(0xFFB83A73),
    accentSoft: Color(0xFFF6D3E2),
    onAccentSoft: Color(0xFF7A2149),
    danger: Color(0xFFC0393B),
    primary: Color(0xFF1B2738),
    onPrimary: Color(0xFFFFFFFF),
    shadow: Color(0x141B2738),
  );

  static const dark = SkyColors._(
    gradient: [
      Color(0xFF0F1622),
      Color(0xFF111927),
      Color(0xFF141D2B),
      Color(0xFF1A1A28),
    ],
    clouds: [Color(0x3326344A), Color(0x2E3A4C66), Color(0x335B3350)],
    land: Color(0xB33A4C66),
    stars: [Color(0xFF3A4C66), Color(0xFF5B3350)],
    card: Color(0xE618212E),
    cardEdge: Color(0xFF26344A),
    paper: Color(0xFF18212E),
    well: Color(0xFF0F1622),
    ink: Color(0xFFE8EFF8),
    inkMuted: Color(0xFFC0CDDD),
    accent: Color(0xFFF08BB6),
    accentSoft: Color(0x33F08BB6),
    onAccentSoft: Color(0xFFF08BB6),
    danger: Color(0xFFFFB4AB),
    primary: Color(0xFFE8EFF8),
    onPrimary: Color(0xFF0F1622),
    shadow: Color(0x00000000),
  );

  final List<Color> gradient;
  final List<Color> clouds;
  final Color land;
  final List<Color> stars;
  final Color card;
  final Color cardEdge;
  final Color paper;
  final Color well;
  final Color ink;
  final Color inkMuted;
  final Color accent;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color danger;
  final Color primary;
  final Color onPrimary;
  final Color shadow;

  /// A page fill that lets the sky through; a bar's scrim takes its hue, so
  /// it fades into the sky instead of into black.
  Color get clear => clearAt(1);

  /// [clear] under a [SkyBackdrop] of this saturation.
  Color clearAt(double saturation) =>
      _washed(gradient.first, saturation).withValues(alpha: 0);

  /// What is left of the colors in an overcast sky; the night has less to lose
  /// before it reads as plain black.
  double get overcast => stars.isEmpty ? 0.35 : 0.7;
}

Color _washed(Color color, double saturation) {
  if (saturation == 1) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.withSaturation(hsl.saturation * saturation).toColor();
}

/// The still sky behind a page, painted once: no backdrop blur, so the cards
/// over it cost nothing per frame. Less [saturation] clouds it over.
class SkyBackdrop extends StatelessWidget {
  const SkyBackdrop({super.key, this.saturation = 1});

  final double saturation;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _SkyPainter(SkyColors.of(context), saturation),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.colors, this.saturation);

  final SkyColors colors;
  final double saturation;

  static const _clouds = [
    (Rect.fromLTWH(-0.15, 0.08, 0.75, 0.14), 0),
    (Rect.fromLTWH(0.45, 0.22, 0.7, 0.13), 1),
    (Rect.fromLTWH(-0.1, 0.42, 0.85, 0.16), 0),
    (Rect.fromLTWH(0.3, 0.64, 0.8, 0.18), 2),
    (Rect.fromLTWH(-0.2, 0.82, 0.9, 0.16), 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (final color in colors.gradient) _washed(color, saturation),
          ],
          stops: const [0, 0.3, 0.62, 1],
        ).createShader(bounds),
    );
    final blur = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 34);
    for (final (rect, tone) in _clouds) {
      canvas.drawOval(
        Rect.fromLTWH(
          rect.left * size.width,
          rect.top * size.height,
          rect.width * size.width,
          rect.height * size.height,
        ),
        blur..color = _washed(colors.clouds[tone], saturation),
      );
    }
    for (final (index, color) in colors.stars.indexed) {
      final step = index == 0 ? 46.0 : 78.0;
      final shift = index == 0 ? Offset.zero : const Offset(23, 31);
      final dot = Paint()..color = _washed(color, saturation);
      for (var y = shift.dy; y < size.height; y += step) {
        for (var x = shift.dx; x < size.width; x += step) {
          canvas.drawCircle(Offset(x, y), index == 0 ? 1 : 1.4, dot);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.saturation != saturation;
}

/// A sheet of frosted paper over the sky.
class SkyCard extends StatelessWidget {
  const SkyCard({
    super.key,
    this.padding = const EdgeInsets.all(20),
    this.semanticLabel,
    required this.child,
  });

  static const radius = 26.0;

  final EdgeInsetsGeometry padding;
  final String? semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.card,
          shape: AppShape.all(
            radius,
          ).copyWith(side: BorderSide(color: colors.cardEdge)),
          shadows: [
            BoxShadow(
              color: colors.shadow,
              blurRadius: 32,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// The one ink capsule a screen is for.
class SkyButton extends StatelessWidget {
  const SkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final enabled = onPressed != null;
    final fill = enabled ? colors.primary : colors.well;
    final foreground = enabled ? colors.onPrimary : colors.inkMuted;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 46,
        child: PressSurface(
          fill: fill,
          shape: AppShape.full,
          look: PressLook.tint,
          foreground: foreground,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          onPressed: loading ? null : onPressed,
          child: Center(
            widthFactor: 1,
            child: loading
                ? ActivityIndicator(size: 18, color: foreground)
                : Text(
                    label,
                    maxLines: 1,
                    style: AppTextStyle.callout
                        .of(context, emphasized: true)
                        .copyWith(color: foreground),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A frosted round button for an action beside the screen's main one.
class SkyIconButton extends StatelessWidget {
  const SkyIconButton({
    super.key,
    required this.glyph,
    required this.label,
    required this.onPressed,
  });

  static const _size = 46.0;

  final Glyph glyph;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        label: label,
        excludeSemantics: true,
        child: SizedBox.square(
          dimension: _size,
          child: PressSurface(
            fill: colors.card,
            shape: AppShape.circle,
            side: BorderSide(color: colors.cardEdge),
            look: PressLook.tint,
            onPressed: onPressed,
            child: Center(child: GlyphIcon(glyph, size: 22, color: colors.ink)),
          ),
        ),
      ),
    );
  }
}

/// A capsule switch whose thumb carries what it turns on.
class SkySwitch extends StatelessWidget {
  const SkySwitch({
    super.key,
    required this.value,
    required this.glyph,
    required this.label,
    required this.hint,
    required this.onChanged,
  });

  static const _size = Size(88, 48);
  static const _slide = Duration(milliseconds: 280);

  final bool value;
  final Glyph glyph;
  final String label;
  final String hint;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final onChanged = this.onChanged;
    return Tooltip(
      message: '$label\n$hint',
      excludeFromSemantics: true,
      child: Semantics(
        toggled: value,
        enabled: onChanged != null,
        label: label,
        hint: hint,
        excludeSemantics: true,
        child: SizedBox.fromSize(
          size: _size,
          child: PressSurface(
            fill: value ? colors.accent : colors.card,
            shape: AppShape.full,
            side: BorderSide(color: value ? colors.accent : colors.cardEdge),
            look: PressLook.tint,
            padding: const EdgeInsets.all(4),
            onPressed: onChanged == null ? null : () => onChanged(!value),
            child: AnimatedAlign(
              duration: context.motionDuration(_slide),
              curve: Curves.easeOutCubic,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: AspectRatio(
                aspectRatio: 1,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.paper,
                    shape: AppShape.circle,
                    shadows: [
                      BoxShadow(
                        color: colors.shadow.withValues(
                          alpha: colors.shadow.a * 2,
                        ),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: GlyphIcon(
                      glyph,
                      size: 24,
                      fill: value ? 1 : 0,
                      color: value ? colors.accent : colors.inkMuted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two or three choices on a frosted track; the chosen one takes the
/// blossom pill.
class SkySegmented<T> extends StatelessWidget {
  const SkySegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    this.glyphOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;

  /// Shown in place of the label, which then answers a hover.
  final Glyph Function(T value)? glyphOf;
  final ValueChanged<T> onChanged;

  Widget _face(T value, Color color, TextStyle style) {
    final glyph = glyphOf?.call(value);
    if (glyph == null) {
      return Center(
        child: Text(
          labelOf(value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: color),
        ),
      );
    }
    return Tooltip(
      message: labelOf(value),
      excludeFromSemantics: true,
      child: Center(child: GlyphIcon(glyph, size: 24, color: color)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final style = AppTextStyle.subheadline.of(context, emphasized: true);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.card,
        shape: AppShape.full.copyWith(side: BorderSide(color: colors.cardEdge)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          spacing: 4,
          children: [
            for (final value in values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == selected,
                  label: labelOf(value),
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 40,
                    child: PressSurface(
                      fill: value == selected
                          ? colors.accentSoft
                          : const Color(0x00000000),
                      shape: AppShape.full,
                      look: PressLook.tint,
                      selected: value == selected,
                      onPressed: value == selected
                          ? null
                          : () => onChanged(value),
                      child: _face(
                        value,
                        value == selected
                            ? colors.onAccentSoft
                            : colors.inkMuted,
                        style,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
