import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/accent/accent_cubit.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/font/font_cubit.dart';
import 'package:fynans/adapters/blocs/theme/theme_cubit.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/entities/theme_preference.dart';
import 'package:fynans/ports/settings_repository.dart';
import 'package:fynans/ui/screens/settings_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/app_drawer.dart';
import 'package:fynans/ui/widgets/common/common.dart';

import '../fakes/fake_settings_repository.dart';

void main() {
  group('ThemePreference storage round-trip', () {
    test('every value survives a write/read cycle', () {
      for (final preference in ThemePreference.values) {
        expect(
          ThemePreference.fromStorage(preference.storageValue),
          preference,
        );
      }
    });

    test('unknown and missing values fall back to system', () {
      // A value written by a future version must not crash the app.
      expect(ThemePreference.fromStorage(null), ThemePreference.system);
      expect(ThemePreference.fromStorage('sepia'), ThemePreference.system);
    });
  });

  group('ThemeCubit', () {
    test('re-selecting the current value writes nothing', () async {
      final settings = FakeSettingsRepository();
      final cubit = ThemeCubit(settings, initial: ThemePreference.light);

      await cubit.select(ThemePreference.light);

      expect(settings.writes, 0);
    });
  });

  group('the drawer and settings toggles', () {
    Future<ThemeCubit> pumpDrawer(
      WidgetTester tester, {
      ThemePreference initial = ThemePreference.system,
      SettingsRepository? settings,
    }) async {
      final store = settings ?? FakeSettingsRepository();
      final cubit = ThemeCubit(store, initial: initial);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeCubit>.value(value: cubit),
            BlocProvider(create: (_) => DeveloperModeCubit(store)),
            BlocProvider(create: (_) => FontCubit(store)),
            BlocProvider(create: (_) => AccentCubit(store)),
          ],
          // themeMode is wired exactly as main.dart wires it, so selecting a
          // mode rebuilds the app the same way it does on device.
          child: BlocBuilder<ThemeCubit, ThemePreference>(
            builder: (context, preference) => MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: switch (preference) {
                ThemePreference.system => ThemeMode.system,
                ThemePreference.light => ThemeMode.light,
                ThemePreference.dark => ThemeMode.dark,
              },
              home: const Scaffold(drawer: AppDrawer(), body: SizedBox()),
            ),
          ),
        ),
      );
      tester.state<ScaffoldState>(find.byType(Scaffold)).openDrawer();
      await tester.pumpAndSettle();
      return cubit;
    }

    /// Opens Settings from the open drawer: the theme and font live there.
    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
    }

    testWidgets('the developer mode switch turns it on and persists it',
        (tester) async {
      final settings = FakeSettingsRepository();
      await pumpDrawer(tester, settings: settings);

      await tester.tap(find.text('Developer Mode'));
      await tester.pumpAndSettle();

      expect(settings.developerMode, isTrue);
    });

    testWidgets('picking a font selects and persists it', (tester) async {
      final settings = FakeSettingsRepository();
      await pumpDrawer(tester, settings: settings);
      await openSettings(tester);

      await tester.tap(find.text('Sans'));
      await tester.pumpAndSettle();

      expect(settings.font, FontPreference.sans);
    });

    testWidgets('tapping a mode selects and persists it', (tester) async {
      final settings = FakeSettingsRepository();
      final cubit = await pumpDrawer(tester, settings: settings);
      await openSettings(tester);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(cubit.state, ThemePreference.dark);
      expect(settings.stored, ThemePreference.dark);
    });

    testWidgets('the theme actually changes when a mode is picked',
        (tester) async {
      await pumpDrawer(tester);
      await openSettings(tester);
      expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
          Brightness.light);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(
        Theme.of(tester.element(find.byType(Scaffold).first)).brightness,
        Brightness.dark,
        reason: 'picking Dark must override the platform brightness',
      );
    });

    testWidgets('the highlight follows the selection', (tester) async {
      await pumpDrawer(tester, initial: ThemePreference.system);
      await openSettings(tester);

      String accentedLabel() => tester
          .widgetList<AppPill>(find.byType(AppPill))
          .firstWhere((pill) => pill.tone == AppPillTone.accent)
          .label;

      expect(accentedLabel(), 'Auto');

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(accentedLabel(), 'Light');
    });
  });
}
