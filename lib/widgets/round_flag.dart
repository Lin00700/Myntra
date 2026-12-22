import 'package:fl_clash/common/string.dart';
import 'package:fl_clash/ui/fonts.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/typography.dart';

/// A country's flag cut to a disc, from the emoji font that comes with the app.
class RoundFlag extends StatelessWidget {
  const RoundFlag({super.key, required this.country, required this.size});

  /// Twemoji draws a flag 26 high in its 36 square.
  static const _flagHeight = 26 / 36;
  static const _bleed = 1.06;

  final String country;
  final double size;

  @override
  Widget build(BuildContext context) {
    final emoji = size / _flagHeight * _bleed;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            child: Text(
              country.countryFlagEmoji,
              textScaler: TextScaler.noScaling,
              style: AppTextStyle.custom(
                context,
                size: emoji,
                leading: emoji,
              ).copyWith(fontFamily: FontFamily.twEmoji.value),
            ),
          ),
        ),
      ),
    );
  }
}
