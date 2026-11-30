import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/ports/settings_repository.dart';

/// Holds the font choice and writes it through on every change.
class FontCubit extends Cubit<FontPreference> {
  FontCubit(this._settings, {FontPreference initial = FontPreference.mixed})
      : super(initial);

  final SettingsRepository _settings;

  /// Selects [preference] and persists it.
  Future<void> select(FontPreference preference) async {
    if (preference == state) return;
    emit(preference);
    await _settings.writeFontPreference(preference);
  }
}
