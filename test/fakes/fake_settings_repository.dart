import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/entities/theme_preference.dart';
import 'package:fynans/ports/settings_repository.dart';

/// An in-memory [SettingsRepository] that counts theme writes.
class FakeSettingsRepository implements SettingsRepository {
  ThemePreference stored = ThemePreference.system;
  int writes = 0;
  bool developerMode = false;
  FontPreference font = FontPreference.mixed;
  AccentPreference accent = AccentPreference.mango;
  double accentHue = defaultCustomHue;

  @override
  Future<ThemePreference> readThemePreference() async => stored;

  @override
  Future<void> writeThemePreference(ThemePreference preference) async {
    stored = preference;
    writes++;
  }

  @override
  Future<bool> readDeveloperMode() async => developerMode;

  @override
  Future<void> writeDeveloperMode(bool enabled) async =>
      developerMode = enabled;

  @override
  Future<FontPreference> readFontPreference() async => font;

  @override
  Future<void> writeFontPreference(FontPreference preference) async =>
      font = preference;

  @override
  Future<AccentPreference> readAccentPreference() async => accent;

  @override
  Future<void> writeAccentPreference(AccentPreference preference) async =>
      accent = preference;

  @override
  Future<double> readAccentHue() async => accentHue;

  @override
  Future<void> writeAccentHue(double hue) async => accentHue = hue;
}
