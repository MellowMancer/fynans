import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/accent/accent_cubit.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ports/app_icon_switcher.dart';
import 'package:fynans/use_cases/icon_hue.dart';

import '../../fakes/fake_settings_repository.dart';

/// Records each icon that the cubit asks for.
class _RecordingIcons implements AppIconSwitcher {
  final used = <String>[];

  @override
  Future<void> use(String icon) async => used.add(icon);
}

void main() {
  test('the icon follows the stored choice at start, then each pick', () async {
    final icons = _RecordingIcons();
    final cubit = AccentCubit(FakeSettingsRepository(),
        initial: (preference: AccentPreference.lilac, hue: defaultCustomHue),
        icons: icons);

    await cubit.select(AccentPreference.sky);

    expect(icons.used, ['lilac', 'sky']);
  });

  test('without a wallpaper colour, the wallpaper choice uses the mango icon',
      () async {
    final icons = _RecordingIcons();
    final cubit = AccentCubit(FakeSettingsRepository(), icons: icons);

    await cubit.select(AccentPreference.wallpaper);

    expect(icons.used.last, 'mango');
  });

  test('with a wallpaper colour, the wallpaper choice uses its own icon',
      () async {
    final icons = _RecordingIcons();
    final cubit =
        AccentCubit(FakeSettingsRepository(), wallpaperHue: 250, icons: icons);

    await cubit.select(AccentPreference.wallpaper);

    expect(icons.used.last, 'wallpaper');
  });

  test('a custom hue persists and uses the nearest hue step icon', () async {
    final settings = FakeSettingsRepository();
    final icons = _RecordingIcons();
    final cubit = AccentCubit(settings, icons: icons);

    await cubit.selectHue(247);

    expect(cubit.state, (preference: AccentPreference.custom, hue: 247.0));
    expect(settings.accent, AccentPreference.custom);
    expect(settings.accentHue, 247);
    expect(icons.used.last, 'hue240');
  });

  test('the icon steps wrap round the hue circle', () {
    expect(iconHueFor(0), 0);
    expect(iconHueFor(7.4), 0);
    expect(iconHueFor(7.6), 15);
    expect(iconHueFor(353), 0);
  });
}
