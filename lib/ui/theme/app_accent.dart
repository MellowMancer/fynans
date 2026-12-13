import 'package:flutter/painting.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ui/theme/app_palette.dart';

/// The four shades of one accent colour, which [AppColors.lightFor] and
/// [AppColors.darkFor] put into the accent tokens.
class AppAccent {
  const AppAccent({
    required this.base,
    required this.tintLight,
    required this.tintDark,
    required this.deep,
  });

  /// The accent itself: the transaction cards' fill, under near-black text.
  final Color base;

  /// A soft fill on the light theme.
  final Color tintLight;

  /// A soft fill on the dark theme, under [base] text.
  final Color tintDark;

  /// [base] as text on the light theme, where [base] is too pale to read.
  final Color deep;

  static const mango = AppAccent(
    base: AppPalette.mango,
    tintLight: AppPalette.mangoTintLight,
    tintDark: AppPalette.mangoTintDark,
    deep: AppPalette.mangoDeep,
  );

  static const sky = AppAccent(
    base: AppPalette.sky,
    tintLight: AppPalette.skyTintLight,
    tintDark: AppPalette.skyTintDark,
    deep: AppPalette.skyDeep,
  );

  static const lilac = AppAccent(
    base: AppPalette.lilac,
    tintLight: AppPalette.lilacTintLight,
    tintDark: AppPalette.lilacTintDark,
    deep: AppPalette.lilacDeep,
  );

  static const teal = AppAccent(
    base: AppPalette.teal,
    tintLight: AppPalette.tealTintLight,
    tintDark: AppPalette.tealTintDark,
    deep: AppPalette.tealDeep,
  );

  /// The shades for [preference]. [wallpaperHue] is the wallpaper's hue, or
  /// null where the device does not give one; then the wallpaper choice
  /// falls back to [mango]. [customHue] is the hue of the custom choice.
  static AppAccent of(AccentPreference preference,
          {double? wallpaperHue, double customHue = defaultCustomHue}) =>
      switch (preference) {
        AccentPreference.mango => mango,
        AccentPreference.sky => sky,
        AccentPreference.lilac => lilac,
        AccentPreference.teal => teal,
        AccentPreference.wallpaper =>
          wallpaperHue == null ? mango : fromHue(wallpaperHue),
        AccentPreference.custom => fromHue(customHue),
      };

  /// An accent of the given HCT [hue], from Material's tonal steps, with the
  /// same roles as the presets. A hue near the money-in green or the danger
  /// red moves to the edge of its gap, so the accent never reads as either.
  static AppAccent fromHue(double hue) {
    final palette = TonalPalette.of(_awayFromSignals(hue), _wallpaperChroma);
    Color tone(int t) => Color(palette.get(t));
    return AppAccent(
      base: tone(_baseTone),
      tintLight: tone(_tintLightTone),
      tintDark: tone(_tintDarkTone),
      deep: tone(_deepTone),
    );
  }

  /// The HCT hues of the money-in green and the danger red.
  static const _signalHues = [146.0, 19.0];

  /// How far, in degrees of hue, a wallpaper accent stays from each signal.
  static const _signalGap = 35.0;

  /// Chroma and tones of a wallpaper accent, near the mango preset's.
  static const _wallpaperChroma = 48.0;
  static const _baseTone = 80;
  static const _tintLightTone = 92;
  static const _tintDarkTone = 20;
  static const _deepTone = 40;

  static double _awayFromSignals(double hue) {
    for (final signal in _signalHues) {
      // The signed distance from the signal, in -180..180.
      final offset = (hue - signal + 540) % 360 - 180;
      if (offset.abs() < _signalGap) {
        final edge = offset < 0 ? -_signalGap : _signalGap;
        return (signal + edge + 360) % 360;
      }
    }
    return hue;
  }
}
