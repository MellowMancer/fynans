import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/entities/theme_preference.dart';
import 'package:fynans/ports/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [SettingsRepository] backed by `SharedPreferences`.
class SharedPrefsSettingsRepository implements SettingsRepository {
  static const String _themeKey = 'theme_preference';
  static const String _developerModeKey = 'developer_mode';
  static const String _fontKey = 'font_preference';

  @override
  Future<ThemePreference> readThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemePreference.fromStorage(prefs.getString(_themeKey));
  }

  @override
  Future<void> writeThemePreference(ThemePreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, preference.storageValue);
  }

  @override
  Future<bool> readDeveloperMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_developerModeKey) ?? false;
  }

  @override
  Future<void> writeDeveloperMode(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_developerModeKey, enabled);
  }

  @override
  Future<FontPreference> readFontPreference() async {
    final prefs = await SharedPreferences.getInstance();
    return FontPreference.fromStorage(prefs.getString(_fontKey));
  }

  @override
  Future<void> writeFontPreference(FontPreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontKey, preference.storageValue);
  }
}
