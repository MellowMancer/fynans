import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';

/// A small round dot of one colour, for example a tag's colour beside its
/// name.
class AppSwatch extends StatelessWidget {
  const AppSwatch(this.color, {super.key});

  final Color color;

  /// The dot's width and height.
  static const size = 8.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.pillAll),
    );
  }
}

/// A thin, rounded bar that fills from the left by [value], from 0 to 1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color});

  /// How full the bar is. Values outside 0 to 1 are clamped. Null shows a
  /// bar that moves without end, for work of unknown length.
  final double? value;

  /// The fill. The accent when not given.
  final Color? color;

  /// The bar's height.
  static const height = 6.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: AppRadius.pillAll,
      child: LinearProgressIndicator(
        value: value?.clamp(0.0, 1.0),
        minHeight: height,
        backgroundColor: colors.surfaceMuted,
        color: color ?? colors.accent,
      ),
    );
  }
}

/// A half-pixel line between the rows of a list of figures.
class AppHairline extends StatelessWidget {
  const AppHairline({super.key, this.height = AppSpacing.sm, this.color});

  /// The space that the line takes, with the line in its middle.
  final double height;

  /// The line's colour. The theme's divider colour when not given.
  final Color? color;

  /// The line's thickness.
  static const thickness = 0.5;

  @override
  Widget build(BuildContext context) =>
      Divider(height: height, thickness: thickness, color: color);
}
