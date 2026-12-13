/// What the user chose in the accent picker: the colour that the app pairs
/// with near-black.
enum AccentPreference {
  mango,
  sky,
  lilac,
  teal,

  /// The main colour of the device's wallpaper (Android 12 and later).
  wallpaper,

  /// A hue that the user picks on a colour wheel.
  custom;

  /// Parses a stored value, falling back to [mango] for anything unknown,
  /// including a value written by a future version of the app.
  static AccentPreference fromStorage(String? value) {
    return AccentPreference.values.firstWhere(
      (preference) => preference.name == value,
      orElse: () => AccentPreference.mango,
    );
  }

  /// The form written to storage.
  String get storageValue => name;
}

/// The accent choice: a [AccentPreference], and the hue that
/// [AccentPreference.custom] uses (kept when another choice is picked).
typedef AccentChoice = ({AccentPreference preference, double hue});

/// The custom hue before the user picks one: a blue, far from the presets.
const double defaultCustomHue = 220;
