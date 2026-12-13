import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/entities/theme_preference.dart';

/// Abstract seam for small, device-local user settings.
abstract class SettingsRepository {
  /// The stored appearance choice, or [ThemePreference.system] if never set.
  Future<ThemePreference> readThemePreference();

  Future<void> writeThemePreference(ThemePreference preference);

  Future<bool> readDeveloperMode();

  Future<void> writeDeveloperMode(bool enabled);

  /// The stored font choice, or [FontPreference.mixed] if never set.
  Future<FontPreference> readFontPreference();

  Future<void> writeFontPreference(FontPreference preference);

  /// The stored accent choice, or [AccentPreference.mango] if never set.
  Future<AccentPreference> readAccentPreference();

  Future<void> writeAccentPreference(AccentPreference preference);

  /// The stored custom accent hue, or [defaultCustomHue] if never set.
  Future<double> readAccentHue();

  Future<void> writeAccentHue(double hue);
}
