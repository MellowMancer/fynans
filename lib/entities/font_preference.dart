/// What the user chose in the font toggle: which font each type role uses.
enum FontPreference {
  /// A monospaced font everywhere.
  mono,

  /// A proportional font for titles and body text, and a monospaced one for
  /// amounts, dates and labels.
  mixed,

  /// A proportional font everywhere.
  sans;

  /// Parses a stored value, falling back to [mixed] for anything unknown,
  /// including a value written by a future version of the app.
  static FontPreference fromStorage(String? value) {
    return FontPreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => FontPreference.mixed,
    );
  }

  /// The form written to storage.
  String get storageValue => name;
}
