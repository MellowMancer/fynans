import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_palette.dart';

/// WCAG AA for normal-size text.
const double _kAaText = 4.5;

/// AA for large/bold text and for non-text indicators such as chart labels.
const double _kAaLarge = 3.0;

/// Distance below which two fills start reading as the same colour in a chart.
const double _kMinDeltaE = 18;

/// How far an unoutlined control's fill must sit from the page and a card.
const double _kMinControlDeltaE = 6;

/// The step, in degrees, between the wallpaper hues that are checked.
const _kHueStep = 5;

void main() {
  // Every rule is checked against both themes, in every accent. A wallpaper
  // can give any hue, so its accent is checked all round the hue circle.
  final accents = {
    for (final preference in AccentPreference.values)
      preference.name: AppAccent.of(preference),
    for (var hue = 0; hue < 360; hue += _kHueStep)
      'wallpaper hue $hue': AppAccent.fromHue(hue.toDouble()),
  };
  final themes = {
    for (final MapEntry(key: name, value: accent) in accents.entries) ...{
      'light $name': AppColors.lightFor(accent),
      'dark $name': AppColors.darkFor(accent),
    },
  };

  themes.forEach((name, colors) {
    group('$name theme', () {
      final backgrounds = {
        'canvas': colors.canvas,
        'surface': colors.surface,
        'surfaceMuted': colors.surfaceMuted,
      };

      backgrounds.forEach((bgName, bg) {
        test('text tokens clear AA on $bgName', () {
          expect(contrast(colors.ink, bg), greaterThanOrEqualTo(7.0));
          expect(contrast(colors.inkSecondary, bg),
              greaterThanOrEqualTo(_kAaText));
          expect(contrast(colors.inkMuted, bg), greaterThanOrEqualTo(_kAaText));
          expect(contrast(colors.accent, bg), greaterThanOrEqualTo(_kAaText));
          expect(
              contrast(colors.accentText, bg), greaterThanOrEqualTo(_kAaText));
          expect(contrast(colors.success, bg), greaterThanOrEqualTo(_kAaText));
          expect(contrast(colors.danger, bg), greaterThanOrEqualTo(_kAaText));
          expect(contrast(colors.primary, bg), greaterThanOrEqualTo(_kAaText));
          // Placeholder text is exempt from AA, but must stay visible.
          expect(
              contrast(colors.inkFaint, bg), greaterThanOrEqualTo(_kAaLarge));
        });
      });

      test('a toast action reads on the toast', () {
        // The toast is ink; its action text is onAccent (see AppTheme).
        expect(contrast(colors.onAccent, colors.ink),
            greaterThanOrEqualTo(_kAaText));
      });

      test('soft fills stay legible under their own semantic ink', () {
        expect(contrast(colors.accent, colors.accentSoft),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.success, colors.successSoft),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.danger, colors.dangerSoft),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.primary, colors.primarySoft),
            greaterThanOrEqualTo(_kAaText));
      });

      test('filled surfaces carry onAccent text', () {
        expect(contrast(colors.onAccent, colors.accentStrong),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.onAccent, colors.primary),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.canvas, colors.ink),
            greaterThanOrEqualTo(_kAaText));
      });

      test('inkOn picks a legible label for every categorical swatch', () {
        for (final fill in colors.categorical) {
          expect(contrast(colors.inkOn(fill), fill),
              greaterThanOrEqualTo(_kAaLarge),
              reason: 'no legible label ink for $fill');
        }
      });

      // Contrast is a luminance ratio, so it cannot see a hue difference: the
      // money colours sit at almost the same lightness on purpose.
      test('money in and money out are perceptually distant', () {
        expect(deltaE(colors.success, colors.danger), greaterThan(_kMinDeltaE));
      });

      // Sage Green and Lobster Pink mean credit/debit and success/failure.
      test('no chart colour resembles the money colours', () {
        const reserved = {
          'sage green': AppPalette.positive,
          'lobster pink': AppPalette.negative,
        };
        for (final signal in {
          ...reserved,
          'success': colors.success,
          'danger': colors.danger,
        }.entries) {
          for (final fill in colors.categorical) {
            expect(deltaE(fill, signal.value), greaterThan(_kMinDeltaE),
                reason: 'chart colour $fill reads as ${signal.key}');
          }
        }
      });

      // Green means money in and red means danger, so an accent must not
      // read as either.
      test('the accent does not resemble the money colours', () {
        for (final accent in {colors.highlight, colors.accentText}) {
          for (final signal in {colors.success, colors.danger}) {
            expect(deltaE(accent, signal), greaterThan(_kMinDeltaE),
                reason: 'accent $accent reads like $signal');
          }
        }
      });

      test('adjacent categorical swatches are distinguishable', () {
        final scale = colors.categorical;
        for (var i = 0; i < scale.length; i++) {
          final a = scale[i];
          final b = scale[(i + 1) % scale.length];
          expect(deltaE(a, b), greaterThan(_kMinDeltaE),
              reason: 'categorical $i and ${(i + 1) % scale.length} collide');
        }
      });

      test('text on the card colour clears AA, and so does the inverse', () {
        // A yellow card has near-black text; an inverted card is the reverse.
        expect(contrast(colors.onFill, colors.highlight),
            greaterThanOrEqualTo(7.0));
        expect(contrast(colors.onFillMuted, colors.highlight),
            greaterThanOrEqualTo(_kAaText));
        expect(contrast(colors.onOutflow, colors.outflowFill),
            greaterThanOrEqualTo(7.0));
        // A large icon is a graphic: AA asks 3:1 of it.
        expect(contrast(colors.outflowIcon, colors.outflowFill),
            greaterThanOrEqualTo(3.0));
      });

      test('text on the quiet card clears AA', () {
        expect(
            contrast(colors.ink, colors.quietFill), greaterThanOrEqualTo(7.0));
        expect(contrast(colors.inkSecondary, colors.quietFill),
            greaterThanOrEqualTo(_kAaText));
      });

      test('the text that a control shows clears AA on its fill', () {
        final fill = colors.controlFill;
        expect(contrast(colors.ink, fill), greaterThanOrEqualTo(7.0));
        expect(contrast(colors.inkSecondary, fill),
            greaterThanOrEqualTo(_kAaText));
        // A disabled control's text: exempt from AA, but must stay visible.
        expect(
            contrast(colors.inkFaint, fill), greaterThanOrEqualTo(_kAaLarge));
      });

      test('a control stands apart from the page and a card, unoutlined', () {
        expect(deltaE(colors.controlFill, colors.canvas),
            greaterThan(_kMinControlDeltaE));
        expect(deltaE(colors.controlFill, colors.surface),
            greaterThan(_kMinControlDeltaE));
      });

      test('no pure white or pure black', () {
        const white = Color(0xFFFFFFFF);
        const black = Color(0xFF000000);
        for (final c in [
          colors.canvas,
          colors.surface,
          colors.surfaceMuted,
          colors.ink,
          colors.highlight,
          colors.onFill,
        ]) {
          expect(c, isNot(white));
          expect(c, isNot(black));
        }
      });
    });
  });

  test('the two themes define the same tokens', () {
    // lerp walks both lists in step, so a length mismatch would throw during a
    // theme crossfade rather than at build time.
    expect(
        AppColors.light.categorical.length, AppColors.dark.categorical.length);
    expect(
      AppColors.light.lerp(AppColors.dark, 0.5),
      isA<AppColors>(),
      reason: 'themes must interpolate for an animated switch',
    );
  });
}

double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// CIE76 colour difference in L*a*b*.
double deltaE(Color a, Color b) {
  final la = _lab(a);
  final lb = _lab(b);
  var sum = 0.0;
  for (var i = 0; i < 3; i++) {
    sum += (la[i] - lb[i]) * (la[i] - lb[i]);
  }
  return math.sqrt(sum);
}

List<double> _lab(Color c) {
  double toLinear(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();

  final r = toLinear(c.r);
  final g = toLinear(c.g);
  final b = toLinear(c.b);

  // sRGB -> XYZ (D65), normalised by the white point.
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;

  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;

  final fx = f(x);
  final fy = f(y);
  final fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}
