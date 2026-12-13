import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ports/app_icon_switcher.dart';
import 'package:fynans/ports/settings_repository.dart';
import 'package:fynans/use_cases/icon_hue.dart';

/// Holds the accent choice and writes it through on every change.
///
/// With [icons], the launcher icon follows the choice; it is brought in step
/// with the stored choice when the cubit starts.
class AccentCubit extends Cubit<AccentChoice> {
  AccentCubit(this._settings,
      {AccentChoice initial = (
        preference: AccentPreference.mango,
        hue: defaultCustomHue,
      ),
      this.wallpaperHue,
      AppIconSwitcher? icons})
      : _icons = icons,
        super(initial) {
    unawaited(_icons?.use(_iconFor(initial)));
  }

  final SettingsRepository _settings;
  final AppIconSwitcher? _icons;

  /// The wallpaper's hue, read when the app starts, or null where the device
  /// does not give one. Without it, the wallpaper choice is not offered.
  final double? wallpaperHue;

  /// Selects [preference] and persists it. The custom hue stays as it is.
  Future<void> select(AccentPreference preference) async {
    if (preference == state.preference) return;
    emit((preference: preference, hue: state.hue));
    await _settings.writeAccentPreference(preference);
    await _icons?.use(_iconFor(state));
  }

  /// Selects a custom accent of [hue] and persists both.
  Future<void> selectHue(double hue) async {
    emit((preference: AccentPreference.custom, hue: hue));
    await _settings.writeAccentPreference(AccentPreference.custom);
    await _settings.writeAccentHue(hue);
    await _icons?.use(_iconFor(state));
  }

  /// The icon for [choice]: the nearest hue step for a custom accent, and
  /// mango for the wallpaper choice when the device gives no wallpaper
  /// colour, as in the app.
  String _iconFor(AccentChoice choice) => switch (choice.preference) {
        AccentPreference.custom => 'hue${iconHueFor(choice.hue)}',
        AccentPreference.wallpaper when wallpaperHue == null =>
          AccentPreference.mango.name,
        final preference => preference.name,
      };
}
