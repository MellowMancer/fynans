import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';

/// A word in block letters, and an icon, on one row over the top edge of
/// the hero card in [child]: half above the card, half over it. One per
/// screen, for a short known word such as a type.
///
/// The letters are outlines, filled with the card's colour: they give the
/// card its character, but read as texture, so that the eye goes first to
/// the card's own headline. The icon is outlined too: in ink like the
/// letters on the light page, where a mango outline is too faint, and in
/// mango on the dark one.
///
/// The card must start its content [overlap] below its top edge, so that
/// the label does not cover it.
class HeroLabel extends StatelessWidget {
  const HeroLabel({
    super.key,
    required this.label,
    required this.icon,
    required this.cardColor,
    required this.child,
  });

  /// The word, set in capitals.
  final String label;
  final IconData icon;

  /// The card's fill. The letters and the icon have an outline in it, so
  /// that they cut the card's edge where they cross it.
  final Color cardColor;

  /// The card.
  final Widget child;

  /// The size of the letters, and of the icon.
  static final _size = AppTypography.hero.fontSize!;

  /// How far the label rises above the card's top edge: half of it.
  static final rise = _size / 2;

  /// How far the label reaches into the card, below its top edge.
  static final overlap = _size - rise;

  /// The width of the halo in the card's colour, which cuts the card's edge.
  static const _halo = 5.0;

  /// The width of the letters' outline.
  static const _line = 1.0;

  Text _text(String text, TextStyle style, Paint paint) => Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: style.copyWith(foreground: paint),
      );

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  /// [text] in [style] as an outline in [line]: a halo in the card's colour,
  /// then the letters filled with it, then their outline.
  Widget _outlined(String text, TextStyle style, Color line) => Stack(
        children: [
          _text(text, style, _stroke(cardColor, _halo)),
          _text(text, style, Paint()..color = cardColor),
          _text(text, style, _stroke(line, _line)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onLightPage = Theme.of(context).brightness == Brightness.light;
    final iconGlyph = String.fromCharCode(icon.codePoint);
    final iconStyle = TextStyle(
      fontFamily: icon.fontFamily,
      package: icon.fontPackage,
      fontSize: _size,
      height: 1,
    );
    return Stack(
      children: [
        Padding(padding: EdgeInsets.only(top: rise), child: child),
        // Over the card's top edge, not clipped by it.
        Positioned(
          top: 0,
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          child: IgnorePointer(
            child: Row(
              children: [
                Expanded(
                  child: _outlined(
                      label.toUpperCase(), context.type.hero, colors.heroLine),
                ),
                // An icon font's glyph, as text, so that it takes the halo
                // and the outline too.
                ExcludeSemantics(
                  child: _outlined(iconGlyph, iconStyle,
                      onLightPage ? colors.heroLine : colors.highlight),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
