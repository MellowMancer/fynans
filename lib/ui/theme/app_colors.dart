import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_palette.dart';

/// Tier 2: semantic colour tokens, resolved per theme.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.surfaceAccent,
    required this.highlight,
    required this.quietFill,
    required this.controlFill,
    required this.outflowFill,
    required this.onOutflow,
    required this.outflowIcon,
    required this.heroLine,
    required this.onFill,
    required this.onFillMuted,
    required this.border,
    required this.borderStrong,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.inkFaint,
    required this.onAccent,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.accentText,
    required this.primary,
    required this.primarySoft,
    required this.success,
    required this.successSoft,
    required this.successBorder,
    required this.danger,
    required this.dangerSoft,
    required this.dangerBorder,
    required this.categorical,
  });

  /// Page background.
  final Color canvas;

  /// Card / raised surface.
  final Color surface;

  /// Inset rows and inactive segments.
  final Color surfaceMuted;

  /// Callout and eyebrow panels.
  final Color surfaceAccent;

  /// The transaction cards' colour: mango, always under [onFill] ink.
  final Color highlight;

  /// A card a step away from the page: slightly grey, under [ink].
  final Color quietFill;

  /// The fill of a secondary control (a button, a chip, a switch) on the
  /// page or a card. It stands apart from both without an outline.
  final Color controlFill;

  /// A money-out transaction card: paper grey on light, near-black on dark.
  final Color outflowFill;

  /// The text on [outflowFill]: ink on light, off-white on dark.
  final Color onOutflow;

  /// The large icon on [outflowFill]: ink on light, mango on dark, where the
  /// text is off-white.
  final Color outflowIcon;

  /// The outline of a hero label's letters, and of its icon on light: ink on
  /// light, where a thin mango line fades into the page, and off-white on
  /// dark, where the icon is [highlight].
  final Color heroLine;

  /// The strongest text on [highlight]. Also the inverted cards' fill.
  final Color onFill;

  /// Secondary text on [highlight].
  final Color onFillMuted;

  final Color border;
  final Color borderStrong;

  /// Headings — the strongest text colour.
  final Color ink;

  /// Body copy.
  final Color inkSecondary;

  /// Mono eyebrow labels and metadata.
  final Color inkMuted;

  /// Disabled / placeholder.
  final Color inkFaint;

  /// Text drawn on a filled accent or primary surface.
  final Color onAccent;

  final Color accent;
  final Color accentStrong;
  final Color accentSoft;

  /// Mango that reads as text on a plain surface: deep mango on light,
  /// mango on dark.
  final Color accentText;

  final Color primary;
  final Color primarySoft;

  /// Money in.
  final Color success;
  final Color successSoft;
  final Color successBorder;

  /// Money out.
  final Color danger;
  final Color dangerSoft;
  final Color dangerBorder;

  /// Tag/category accents.
  final List<Color> categorical;

  static const AppColors light = AppColors(
    // A warm grey page, so that the saturated cards stand out from it.
    canvas: AppPalette.pageGrey,
    // Neutral greys a step lighter than the page; pure white stays out of
    // the UI entirely.
    surface: AppPalette.paperGrey,
    surfaceMuted: AppPalette.paperGreyMuted,
    surfaceAccent: AppPalette.mangoTintLight,
    highlight: AppPalette.mango,
    quietFill: AppPalette.pageGreyDeep,
    controlFill: AppPalette.pageGreyControl,
    outflowFill: AppPalette.paperGrey,
    onOutflow: AppPalette.neutral,
    outflowIcon: AppPalette.neutral,
    heroLine: AppPalette.neutral,
    onFill: AppPalette.neutral900,
    onFillMuted: AppPalette.neutral,
    border: AppPalette.lineGrey,
    borderStrong: AppPalette.lineGreyStrong,
    ink: AppPalette.neutral,
    inkSecondary: AppPalette.neutralInk,
    inkMuted: AppPalette.neutralInkMuted,
    inkFaint: AppPalette.neutral400,
    // Yellow and black: near-black controls with mango text.
    onAccent: AppPalette.mango,
    accent: AppPalette.neutral900,
    accentStrong: AppPalette.neutral900,
    accentSoft: AppPalette.mangoTintLight,
    accentText: AppPalette.mangoDeep,
    primary: AppPalette.neutral900,
    primarySoft: AppPalette.mangoTintLight,
    success: AppPalette.positiveDeep,
    successSoft: AppPalette.positiveTintLight,
    successBorder: AppPalette.positiveBorderLight,
    danger: AppPalette.negativeDeep,
    dangerSoft: AppPalette.negativeTintLight,
    dangerBorder: AppPalette.negativeBorderLight,
    categorical: <Color>[
      AppPalette.primary,
      AppPalette.accent,
      AppPalette.background3,
      AppPalette.neutral400,
      AppPalette.secondary,
      AppPalette.primaryMid,
      AppPalette.primaryPale,
      AppPalette.neutral,
      AppPalette.primaryDusty,
    ],
  );

  /// [light] with [accent] in place of mango.
  static AppColors lightFor(AppAccent accent) => light.copyWith(
        surfaceAccent: accent.tintLight,
        highlight: accent.base,
        onAccent: accent.base,
        accentSoft: accent.tintLight,
        accentText: accent.deep,
        primarySoft: accent.tintLight,
      );

  /// [dark] with [accent] in place of mango.
  static AppColors darkFor(AppAccent accent) => dark.copyWith(
        highlight: accent.base,
        outflowIcon: accent.base,
        accent: accent.base,
        accentStrong: accent.base,
        accentSoft: accent.tintDark,
        accentText: accent.base,
        primary: accent.base,
        primarySoft: accent.tintDark,
      );

  static const AppColors dark = AppColors(
    canvas: AppPalette.neutral900,
    surface: AppPalette.neutral800,
    surfaceMuted: AppPalette.neutral700,
    surfaceAccent: AppPalette.neutral,
    highlight: AppPalette.mango,
    quietFill: AppPalette.neutral800,
    controlFill: AppPalette.neutral650,
    outflowFill: AppPalette.graphite,
    // Off-white, the dark theme's ink; the mango stays in the edge.
    onOutflow: AppPalette.background,
    outflowIcon: AppPalette.mango,
    heroLine: AppPalette.background,
    onFill: AppPalette.neutral900,
    onFillMuted: AppPalette.neutral,
    border: AppPalette.neutral600,
    borderStrong: AppPalette.neutral500,
    ink: AppPalette.background,
    inkSecondary: AppPalette.warmInk,
    inkMuted: AppPalette.warmInkMuted,
    inkFaint: AppPalette.warmInkFaint,
    // Yellow and black: mango controls with near-black text.
    onAccent: AppPalette.neutral900,
    accent: AppPalette.mango,
    accentStrong: AppPalette.mango,
    accentSoft: AppPalette.mangoTintDark,
    accentText: AppPalette.mango,
    primary: AppPalette.mango,
    primarySoft: AppPalette.mangoTintDark,
    success: AppPalette.positive,
    successSoft: AppPalette.positiveTintDark,
    successBorder: AppPalette.positiveBorderDark,
    danger: AppPalette.negativeLight,
    dangerSoft: AppPalette.negativeTintDark,
    dangerBorder: AppPalette.negativeBorderDark,
    categorical: <Color>[
      AppPalette.background3,
      AppPalette.neutral200,
      AppPalette.secondary,
      AppPalette.primaryDusty,
      AppPalette.neutral100,
      AppPalette.primarySky,
      AppPalette.secondaryTint,
      AppPalette.neutral300,
      AppPalette.primaryPaler,
    ],
  );

  /// Legible text colour for a filled swatch, using this theme's own inks.
  Color inkOn(Color fill) =>
      _contrast(ink, fill) >= _contrast(canvas, fill) ? ink : canvas;

  /// WCAG contrast ratio between two opaque colours.
  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  @override
  AppColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? surfaceAccent,
    Color? highlight,
    Color? quietFill,
    Color? controlFill,
    Color? outflowFill,
    Color? onOutflow,
    Color? outflowIcon,
    Color? heroLine,
    Color? onFill,
    Color? onFillMuted,
    Color? border,
    Color? borderStrong,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? inkFaint,
    Color? onAccent,
    Color? accent,
    Color? accentStrong,
    Color? accentSoft,
    Color? accentText,
    Color? primary,
    Color? primarySoft,
    Color? success,
    Color? successSoft,
    Color? successBorder,
    Color? danger,
    Color? dangerSoft,
    Color? dangerBorder,
    List<Color>? categorical,
  }) {
    return AppColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      surfaceAccent: surfaceAccent ?? this.surfaceAccent,
      highlight: highlight ?? this.highlight,
      quietFill: quietFill ?? this.quietFill,
      controlFill: controlFill ?? this.controlFill,
      outflowFill: outflowFill ?? this.outflowFill,
      onOutflow: onOutflow ?? this.onOutflow,
      outflowIcon: outflowIcon ?? this.outflowIcon,
      heroLine: heroLine ?? this.heroLine,
      onFill: onFill ?? this.onFill,
      onFillMuted: onFillMuted ?? this.onFillMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      onAccent: onAccent ?? this.onAccent,
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      accentSoft: accentSoft ?? this.accentSoft,
      accentText: accentText ?? this.accentText,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      successBorder: successBorder ?? this.successBorder,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      categorical: categorical ?? this.categorical,
    );
  }

  @override
  AppColors lerp(covariant AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      surfaceAccent: mix(surfaceAccent, other.surfaceAccent),
      highlight: mix(highlight, other.highlight),
      quietFill: mix(quietFill, other.quietFill),
      controlFill: mix(controlFill, other.controlFill),
      outflowFill: mix(outflowFill, other.outflowFill),
      onOutflow: mix(onOutflow, other.onOutflow),
      outflowIcon: mix(outflowIcon, other.outflowIcon),
      heroLine: mix(heroLine, other.heroLine),
      onFill: mix(onFill, other.onFill),
      onFillMuted: mix(onFillMuted, other.onFillMuted),
      border: mix(border, other.border),
      borderStrong: mix(borderStrong, other.borderStrong),
      ink: mix(ink, other.ink),
      inkSecondary: mix(inkSecondary, other.inkSecondary),
      inkMuted: mix(inkMuted, other.inkMuted),
      inkFaint: mix(inkFaint, other.inkFaint),
      onAccent: mix(onAccent, other.onAccent),
      accent: mix(accent, other.accent),
      accentStrong: mix(accentStrong, other.accentStrong),
      accentSoft: mix(accentSoft, other.accentSoft),
      accentText: mix(accentText, other.accentText),
      primary: mix(primary, other.primary),
      primarySoft: mix(primarySoft, other.primarySoft),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      successBorder: mix(successBorder, other.successBorder),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      dangerBorder: mix(dangerBorder, other.dangerBorder),
      categorical: [
        for (var i = 0; i < categorical.length; i++)
          mix(categorical[i], other.categorical[i]),
      ],
    );
  }
}

/// `context.colors.ink` — how widgets reach a colour.
extension AppColorsX on BuildContext {
  AppColors get colors {
    final colors = Theme.of(this).extension<AppColors>();
    assert(
      colors != null,
      'No AppColors in the theme. Build it with AppTheme.light()/dark(); a '
      'bare ThemeData does not carry the app tokens.',
    );
    return colors!;
  }
}
