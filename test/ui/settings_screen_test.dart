import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/accent/accent_cubit.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/font/font_cubit.dart';
import 'package:fynans/adapters/blocs/theme/theme_cubit.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ui/screens/settings_screen.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/app_drawer.dart';
import 'package:fynans/ui/widgets/hue_wheel_sheet.dart';

import '../fakes/fake_settings_repository.dart';

void main() {
  test('an unknown stored accent falls back to mango', () {
    expect(AccentPreference.fromStorage('plaid'), AccentPreference.mango);
    expect(AccentPreference.fromStorage(null), AccentPreference.mango);
  });

  test('the wallpaper accent falls back to mango without a wallpaper hue', () {
    expect(AppAccent.of(AccentPreference.wallpaper), AppAccent.mango);
    expect(AppAccent.of(AccentPreference.wallpaper, wallpaperHue: 250).base,
        AppAccent.fromHue(250).base);
  });

  for (final hue in [null, 250.0]) {
    testWidgets('the wallpaper swatch shows only with a hue ($hue)',
        (tester) async {
      final settings = FakeSettingsRepository();
      await tester.pumpWidget(MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(settings)),
          BlocProvider(create: (_) => FontCubit(settings)),
          BlocProvider(create: (_) => AccentCubit(settings, wallpaperHue: hue)),
        ],
        child:
            MaterialApp(theme: AppTheme.light(), home: const SettingsScreen()),
      ));
      final swatch = find.bySemanticsLabel('wallpaper');
      if (hue == null) {
        expect(swatch, findsNothing);
        return;
      }
      await tester.tap(swatch);
      await tester.pumpAndSettle();
      expect(settings.accent, AccentPreference.wallpaper);
    });
  }

  testWidgets('the drawer opens Settings, and a swatch sets the accent',
      (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(settings)),
        BlocProvider(create: (_) => FontCubit(settings)),
        BlocProvider(create: (_) => AccentCubit(settings)),
        BlocProvider(create: (_) => DeveloperModeCubit(settings)),
      ],
      // Built like the app: the accent choice rebuilds the theme.
      child: Builder(
        builder: (context) => MaterialApp(
          theme: AppTheme.light(AppFonts.standard,
              AppAccent.of(context.watch<AccentCubit>().state.preference)),
          home: const Scaffold(drawer: AppDrawer(), body: SizedBox()),
        ),
      ),
    ));
    final scaffold = tester.firstState<ScaffoldState>(find.byType(Scaffold));
    scaffold.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('APPEARANCE'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('lilac'));
    await tester.pumpAndSettle();

    expect(settings.accent, AccentPreference.lilac);
    final context = tester.element(find.text('Settings'));
    expect(context.colors.highlight, AppAccent.lilac.base);
  });

  testWidgets('the custom swatch opens the wheel, and a pick applies it',
      (tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit(settings)),
        BlocProvider(create: (_) => FontCubit(settings)),
        BlocProvider(create: (_) => AccentCubit(settings)),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: const SettingsScreen()),
    ));
    await tester.tap(find.bySemanticsLabel('custom'));
    await tester.pumpAndSettle();

    // A tap on the ring's left edge picks a hue of about 180 degrees.
    final wheel = tester.getRect(find.byType(HueWheel));
    await tester.tapAt(Offset(wheel.left + 4, wheel.center.dy));
    await tester.pump();
    await tester.tap(find.text('Use this colour'));
    await tester.pumpAndSettle();

    expect(settings.accent, AccentPreference.custom);
    expect(settings.accentHue, closeTo(180, 2));
  });
}
