import 'package:flutter/material.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/ui/theme/app_colors.dart';

/// Type tokens — metrics only. The font of each style comes from the active
/// [AppFonts], so the user can switch it at run time.
abstract final class AppTypography {
  /// The proportional font.
  static const String sunflower = 'Sunflower';

  /// The monospaced font.
  static const String iosevka = 'Iosevka';

  /// The font for the symbols that Sunflower lacks: ₹, •, −, ↔ and ·.
  static const String symbols = iosevka;

  /// Every style falls back to [symbols].
  static const List<String> fallback = [symbols];

  // --- Headings ---
  /// Block letters over a hero card's top edge, such as a person's type.
  /// One per screen, for a short known word.
  static const TextStyle hero = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 44,
    // The heaviest weight bundled. A heavier one is synthesised by
    // thickening the strokes, which thickens the outline too.
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -1,
  );

  static const TextStyle display = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.4,
  );

  static const TextStyle h1 = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.3,
  );

  static const TextStyle h2 = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static const TextStyle h3 = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  // --- Prose ---
  static const TextStyle body = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const TextStyle bodyStrong = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );

  static const TextStyle small = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  /// Button text.
  static const TextStyle button = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
  );

  /// A small eyebrow label over a section, in sentence case.
  static const TextStyle label = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.2,
  );

  // --- Mono ---

  /// Metadata / code-ish values.
  static const TextStyle monoBody = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );

  static const TextStyle monoSmall = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: 1.35,
  );

  /// Money and other headline figures.
  static const TextStyle amount = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.4,
  );

  static const TextStyle amountSmall = TextStyle(
    fontFamilyFallback: fallback,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.25,
  );

  /// Material text theme for [colors], so stock widgets inherit the right fonts
  /// *and* the right inks for the active theme.
  static TextTheme textThemeFor(AppColors colors, AppFonts fonts) {
    final styles = AppTextStyles(colors, fonts);
    return TextTheme(
      displaySmall: styles.display,
      headlineMedium: styles.h1,
      headlineSmall: styles.h1,
      titleLarge: styles.h2,
      titleMedium: styles.h3,
      titleSmall: styles.bodyStrong,
      bodyLarge: styles.body,
      bodyMedium: styles.body,
      bodySmall: styles.small,
      labelLarge: styles.button,
      labelMedium: styles.label,
      labelSmall: styles.label,
    );
  }
}

/// The font of each type role, carried on the theme so that every style
/// follows the user's [FontPreference].
@immutable
class AppFonts extends ThemeExtension<AppFonts> {
  const AppFonts({required this.sans, required this.mono});

  /// The fonts for a [FontPreference].
  factory AppFonts.of(FontPreference preference) => switch (preference) {
        FontPreference.mono => const AppFonts(
            sans: AppTypography.iosevka, mono: AppTypography.iosevka),
        FontPreference.mixed => standard,
        FontPreference.sans => const AppFonts(
            sans: AppTypography.sunflower, mono: AppTypography.sunflower),
      };

  /// The fonts when nothing chose: [FontPreference.mixed].
  static const standard =
      AppFonts(sans: AppTypography.sunflower, mono: AppTypography.iosevka);

  /// Titles, labels, names, body text and buttons.
  final String sans;

  /// Amounts and values, such as dates and card numbers.
  final String mono;

  @override
  AppFonts copyWith({String? sans, String? mono}) =>
      AppFonts(sans: sans ?? this.sans, mono: mono ?? this.mono);

  /// A font cannot be blended, so a theme crossfade switches it halfway.
  @override
  AppFonts lerp(AppFonts? other, double t) =>
      other == null || t < 0.5 ? this : other;
  @override
  bool operator ==(Object other) =>
      other is AppFonts && other.sans == sans && other.mono == mono;

  @override
  int get hashCode => Object.hash(sans, mono);
}

/// The type scale with this theme's inks and fonts applied.
@immutable
class AppTextStyles {
  const AppTextStyles(this._colors, this._fonts);

  final AppColors _colors;
  final AppFonts _fonts;

  TextStyle _sans(TextStyle style, Color? color) =>
      style.copyWith(fontFamily: _fonts.sans, color: color);

  TextStyle _mono(TextStyle style, Color color) =>
      style.copyWith(fontFamily: _fonts.mono, color: color);

  TextStyle get hero => _sans(AppTypography.hero, _colors.ink);
  TextStyle get display => _sans(AppTypography.display, _colors.ink);
  TextStyle get h1 => _sans(AppTypography.h1, _colors.ink);
  TextStyle get h2 => _sans(AppTypography.h2, _colors.ink);
  TextStyle get h3 => _sans(AppTypography.h3, _colors.ink);

  TextStyle get body => _sans(AppTypography.body, _colors.inkSecondary);
  TextStyle get bodyStrong => _sans(AppTypography.bodyStrong, _colors.ink);
  TextStyle get small => _sans(AppTypography.small, _colors.inkSecondary);

  /// Left uncoloured: buttons set their own foreground per variant.
  TextStyle get button => _sans(AppTypography.button, null);

  TextStyle get label => _sans(AppTypography.label, _colors.inkMuted);
  TextStyle get monoBody => _mono(AppTypography.monoBody, _colors.ink);
  TextStyle get monoSmall => _mono(AppTypography.monoSmall, _colors.inkMuted);
  TextStyle get amount => _mono(AppTypography.amount, _colors.ink);
  TextStyle get amountSmall => _mono(AppTypography.amountSmall, _colors.ink);
}

extension AppTypographyX on BuildContext {
  /// `context.type.h2`: the type scale, resolved for the active theme.
  AppTextStyles get type => AppTextStyles(colors, fonts);

  /// The fonts of the active theme.
  AppFonts get fonts =>
      Theme.of(this).extension<AppFonts>() ?? AppFonts.standard;
}
