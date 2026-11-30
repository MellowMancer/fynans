import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/ports/settings_repository.dart';

/// Holds whether developer mode is on, and writes it through on every change.
/// Developer mode shows the tools for checking the SMS parser, such as the
/// original SMS in a transaction's details.
class DeveloperModeCubit extends Cubit<bool> {
  DeveloperModeCubit(this._settings, {bool initial = false}) : super(initial);

  final SettingsRepository _settings;

  /// Turns developer mode on or off, and persists the choice.
  Future<void> set(bool enabled) async {
    if (enabled == state) return;
    emit(enabled);
    await _settings.writeDeveloperMode(enabled);
  }
}
