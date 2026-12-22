import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/fingerprint_report.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';

import 'labels.dart';

const fingerprintGap = 12.0;

(Glyph?, Color) verdictMark(BuildContext context, CheckVerdict verdict) {
  final colors = SkyColors.of(context);
  return switch (verdict) {
    CheckVerdict.neutral => (null, colors.inkMuted),
    CheckVerdict.good => (AppGlyphs.check, context.colorScheme.success),
    CheckVerdict.notice => (AppGlyphs.warning, context.colorScheme.warning),
    CheckVerdict.risk => (AppGlyphs.warning, colors.danger),
  };
}

class CountryFlag extends StatelessWidget {
  const CountryFlag(this.code, {super.key, required this.size});

  static const _aspect = 1.2;

  final String code;
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: countryNameOf(context.appLocalizations, code),
    child: SizedBox(
      width: size * _aspect,
      child: FittedBox(
        child: EmojiText(
          code.countryFlagEmoji,
          maxLines: 1,
          style: AppTextStyle.custom(context, size: size, leading: size * 1.2),
        ),
      ),
    ),
  );
}

/// Cut off at the shoulders, so a round frame hides where it ends.
class PersonaPortrait extends StatelessWidget {
  const PersonaPortrait(this.persona, {super.key, this.size});

  final FingerprintPersona persona;

  /// The width of the round frame; none without it.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final picture = Image.asset(
      persona.portrait,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
    return size == null ? picture : ClipOval(child: picture);
  }
}

class PersonaTile extends StatelessWidget {
  const PersonaTile({
    super.key,
    required this.label,
    this.detail = '',
    required this.selected,
    required this.onPressed,
    this.countryCode,
    required this.picture,
  });

  static const _pictureSize = 68.0;

  final String label;
  final String detail;
  final bool selected;
  final VoidCallback onPressed;
  final String? countryCode;
  final Widget picture;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: [label, if (detail.isNotEmpty) detail].join(', '),
      excludeSemantics: true,
      child: Tooltip(
        message: detail,
        child: PressSurface(
          fill: selected ? colors.accentSoft : colors.card,
          shape: AppShape.all(SkyCard.radius),
          side: BorderSide(
            color: selected ? colors.accent : colors.cardEdge,
            width: selected ? 2 : 1,
          ),
          look: PressLook.tint,
          selected: selected,
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
          onPressed: onPressed,
          child: Column(
            spacing: 6,
            children: [
              SizedBox(
                width: _pictureSize + 16,
                height: _pictureSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    picture,
                    if (countryCode case final code?)
                      PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: CountryFlag(code, size: 20),
                      ),
                  ],
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyle.footnote
                    .of(context, emphasized: selected)
                    .copyWith(
                      color: selected ? colors.onAccentSoft : colors.ink,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A country among the checks it was held against: how much of the ring each
/// colour takes is how many of them came out that way.
class VerdictRing extends StatelessWidget {
  const VerdictRing({super.key, required this.report, required this.child});

  static const _size = 96.0;
  static const innerSize = _size - 2 * (_RingPainter._stroke + 2);

  final FingerprintReport report;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: _size,
    child: CustomPaint(
      painter: _RingPainter(
        track: SkyColors.of(context).well,
        shares: [
          for (final verdict in const [
            CheckVerdict.good,
            CheckVerdict.notice,
            CheckVerdict.risk,
          ])
            (report.count(verdict), verdictMark(context, verdict).$2),
        ],
      ),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.track, required this.shares});

  static const _stroke = 7.0;
  static const _space = 0.22;

  final Color track;
  final List<(int, Color)> shares;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).deflate(_stroke / 2);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawOval(bounds, pen);
    final shown = shares.where((share) => share.$1 > 0).toList();
    final total = shown.fold(0, (sum, share) => sum + share.$1);
    final space = shown.length > 1 ? _space : 0.0;
    var start = -math.pi / 2 + space / 2;
    for (final (count, color) in shown) {
      final sweep = 2 * math.pi * count / total;
      canvas.drawArc(
        bounds,
        start,
        math.max(sweep - space, 0.01),
        false,
        pen..color = color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.track != track || !listEquals(oldDelegate.shares, shares);
}

/// Fills every row: the ones left short come first, with wider tiles.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, this.minTileWidth = 150, required this.children});

  final double minTileWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => WidthBuilder(
    builder: (context, width) {
      final columns = math.max(
        1,
        (width + fingerprintGap) ~/ (minTileWidth + fingerprintGap),
      );
      final rows = (children.length / columns).ceil();
      final short = rows == 0 ? 0 : children.length ~/ rows;
      final long = rows == 0 ? 0 : children.length % rows;
      var next = 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: fingerprintGap,
        children: [
          for (var row = 0; row < rows; row++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: fingerprintGap,
                children: [
                  for (
                    final end = next + short + (row < rows - long ? 0 : 1);
                    next < end;
                    next++
                  )
                    Expanded(child: children[next]),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class CheckTile extends StatelessWidget {
  const CheckTile({
    super.key,
    required this.item,
    required this.wording,
    required this.onPressed,
    this.editable = false,
  });

  static const _glyphSize = 18.0;
  static const _minHeight = 108.0;

  final FingerprintItem item;
  final FingerprintWording wording;
  final VoidCallback onPressed;

  /// Pressing it changes the setting rather than telling more about it.
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final colors = SkyColors.of(context);
    final label = item.check.label(wording.l);
    final face = wording.faceOf(item);
    final target = wording.targetOf(item);
    final (mark, tone) = verdictMark(context, item.verdict);
    final small = AppTextStyle.footnote.of(context);
    final headline = AppTextStyle.headline.of(context);
    final text = face.text;
    final value = text == null
        ? null
        : Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: headline.copyWith(color: colors.ink),
          );
    return Semantics(
      button: true,
      label: [label, wording.valueOf(item), ?wording.tipOf(item)].join(', '),
      excludeSemantics: true,
      child: PressSurface(
        fill: colors.card,
        shape: AppShape.all(SkyCard.radius),
        side: BorderSide(color: colors.cardEdge),
        look: PressLook.tint,
        padding: const EdgeInsets.all(14),
        onPressed: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minHeight - 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Row(
                spacing: 6,
                children: [
                  GlyphIcon(
                    item.check.glyph,
                    size: _glyphSize,
                    color: colors.inkMuted,
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small.copyWith(color: colors.inkMuted),
                    ),
                  ),
                  if (mark != null)
                    GlyphIcon(mark, size: _glyphSize, color: tone),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  if (face.country case final country?)
                    CountryFlag(country, size: 28),
                  if (value != null)
                    Flexible(
                      fit: target == null ? FlexFit.tight : FlexFit.loose,
                      child: value,
                    ),
                  if (target != null) ...[
                    GlyphIcon(
                      AppGlyphs.chevronForward,
                      size: _glyphSize,
                      color: tone,
                    ),
                    if (target.country case final country?)
                      CountryFlag(country, size: 28)
                    else
                      Flexible(
                        child: Text(
                          target.text ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: headline.copyWith(color: tone),
                        ),
                      ),
                  ] else if (editable)
                    GlyphIcon(
                      AppGlyphs.picker,
                      size: _glyphSize,
                      color: colors.inkMuted,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
