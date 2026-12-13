import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:fynans/entities/theme_preference.dart';
import 'package:fynans/ui/main_screen.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/detected_card_repository.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/settings_repository.dart';
import 'package:fynans/adapters/blocs/people/person_names_cubit.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/font/font_cubit.dart';
import 'package:fynans/entities/font_preference.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/adapters/blocs/theme/theme_cubit.dart';
import 'package:fynans/adapters/data/drift_card_repository.dart';
import 'package:fynans/adapters/data/drift_card_statement_repository.dart';
import 'package:fynans/adapters/data/drift_detected_card_repository.dart';
import 'package:fynans/adapters/data/drift_transaction_repository.dart';
import 'package:fynans/adapters/data/encrypted_database.dart';
import 'package:fynans/adapters/data/keystore_secret_key_store.dart';
import 'package:fynans/adapters/data/drift_payee_repository.dart';
import 'package:fynans/adapters/data/shared_prefs_settings_repository.dart';
import 'package:fynans/adapters/sms/sms_intake_service.dart';
import 'package:fynans/adapters/blocs/accent/accent_cubit.dart';
import 'package:fynans/adapters/platform/method_channel_app_icon_switcher.dart';
import 'package:fynans/entities/accent_preference.dart';
import 'package:fynans/ui/theme/app_accent.dart';
import 'package:fynans/ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // One database and one repository, passed everywhere. A second connection to
  // the same file would not see the first one's writes, so live queries would
  // silently stop updating.
  final database = await openEncryptedDatabase(const KeystoreSecretKeyStore());
  final TransactionRepository repository = DriftTransactionRepository(database);
  final CardRepository cardRepository = DriftCardRepository(database);
  final DetectedCardRepository detectedCardRepository =
      DriftDetectedCardRepository(database);
  final CardStatementRepository statementRepository =
      DriftCardStatementRepository(database);
  final PayeeRepository payeeRepository = DriftPayeeRepository(database);
  final settings = SharedPrefsSettingsRepository();
  // Read before the first frame, or the app paints once in the wrong theme.
  final themePreference = await settings.readThemePreference();
  final developerMode = await settings.readDeveloperMode();
  final fontPreference = await settings.readFontPreference();
  final AccentChoice accent = (
    preference: await settings.readAccentPreference(),
    hue: await settings.readAccentHue(),
  );
  // Android 12 and later give the wallpaper's colours; elsewhere this is null.
  final wallpaperHue = (await DynamicColorPlugin.getCorePalette())?.primary.hue;

  runApp(MyApp(
    repository: repository,
    cardRepository: cardRepository,
    detectedCardRepository: detectedCardRepository,
    statementRepository: statementRepository,
    payeeRepository: payeeRepository,
    settings: settings,
    themePreference: themePreference,
    developerMode: developerMode,
    fontPreference: fontPreference,
    accent: accent,
    wallpaperHue: wallpaperHue,
  ));
  // After the UI is up, sweep the inbox for new SMS.
  SmsIntakeService.catchUp(
    repository,
    cardRepository,
    detectedCardRepository,
    statementRepository,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.repository,
    required this.cardRepository,
    required this.detectedCardRepository,
    required this.statementRepository,
    required this.payeeRepository,
    required this.settings,
    this.themePreference = ThemePreference.system,
    this.developerMode = false,
    this.fontPreference = FontPreference.mixed,
    this.accent = (preference: AccentPreference.mango, hue: defaultCustomHue),
    this.wallpaperHue,
  });

  final TransactionRepository repository;
  final CardRepository cardRepository;
  final DetectedCardRepository detectedCardRepository;
  final CardStatementRepository statementRepository;
  final PayeeRepository payeeRepository;
  final SettingsRepository settings;
  final ThemePreference themePreference;

  /// Whether developer mode starts on.
  final bool developerMode;

  /// The font choice that the app starts with.
  final FontPreference fontPreference;

  /// The accent choice that the app starts with.
  final AccentChoice accent;

  /// The wallpaper's hue, or null where the device does not give one.
  final double? wallpaperHue;

  @override
  Widget build(BuildContext context) {
    // Composition root: build the one repository and expose it above the
    // Navigator so every route (including pushed screens) reads it via context.
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: repository),
        RepositoryProvider<CardRepository>.value(value: cardRepository),
        RepositoryProvider<DetectedCardRepository>.value(
            value: detectedCardRepository),
        RepositoryProvider<CardStatementRepository>.value(
            value: statementRepository),
        RepositoryProvider<PayeeRepository>.value(value: payeeRepository),
        RepositoryProvider<SettingsRepository>.value(value: settings),
      ],
      // Above MaterialApp, so selecting a theme rebuilds the app itself.
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(settings, initial: themePreference),
          ),
          BlocProvider<DeveloperModeCubit>(
            create: (_) =>
                DeveloperModeCubit(settings, initial: developerMode),
          ),
          BlocProvider<FontCubit>(
            create: (_) => FontCubit(settings, initial: fontPreference),
          ),
          BlocProvider<AccentCubit>(
            create: (_) => AccentCubit(
              settings,
              initial: accent,
              wallpaperHue: wallpaperHue,
              // Only Android has launcher icons to switch.
              icons: Platform.isAndroid
                  ? const MethodChannelAppIconSwitcher()
                  : null,
            ),
          ),
          BlocProvider<PersonNamesCubit>(
            create: (_) => PersonNamesCubit(payeeRepository),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemePreference>(
          // Watching the font and accent choices here too, so that they also
          // rebuild the app's themes.
          builder: (context, preference) {
            final fonts = AppFonts.of(context.watch<FontCubit>().state);
            final accentCubit = context.watch<AccentCubit>();
            final accent = AppAccent.of(accentCubit.state.preference,
                wallpaperHue: accentCubit.wallpaperHue,
                customHue: accentCubit.state.hue);
            return MaterialApp(
              title: 'Fynans',
              debugShowCheckedModeBanner: false,
              // en_IN gives the date pickers DD/MM/YYYY input and Indian digit
              // grouping, matching the ₹ formatting used throughout.
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: const [Locale('en', 'IN'), Locale('en')],
              locale: const Locale('en', 'IN'),
              theme: AppTheme.light(fonts, accent),
              darkTheme: AppTheme.dark(fonts, accent),
              // Both themes come from the same builder, so neither can drift;
              // AppColors.lerp animates the crossfade between them.
              themeMode: preference.themeMode,
              home: const MainScreen(),
            );
          },
        ),
      ),
    );
  }
}

/// Maps the entity onto Flutter's own enum.
extension ThemePreferenceMode on ThemePreference {
  ThemeMode get themeMode => switch (this) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      };
}
