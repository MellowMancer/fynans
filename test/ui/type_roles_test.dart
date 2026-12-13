import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_typography.dart';

void main() {
  // The default fonts: Sunflower for words, Iosevka for figures and values.
  final type = AppTextStyles(AppColors.light, AppFonts.standard);

  test('headings, labels and body text are sans', () {
    for (final style in [type.h1, type.h2, type.h3, type.label, type.body]) {
      expect(style.fontFamily, AppTypography.sunflower);
    }
  });

  test('amounts and values are mono', () {
    for (final style in [type.amount, type.amountSmall, type.monoSmall]) {
      expect(style.fontFamily, AppTypography.iosevka);
    }
  });
}
