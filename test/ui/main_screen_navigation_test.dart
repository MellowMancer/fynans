import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/adapters/blocs/font/font_cubit.dart';
import 'package:fynans/adapters/blocs/theme/theme_cubit.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/detected_card_repository.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/main_screen.dart';
import 'package:fynans/ui/screens/cards_screen.dart';
import 'package:fynans/ui/screens/people_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';

import '../fakes/fake_card_repository.dart';
import '../fakes/fake_card_statement_repository.dart';
import '../fakes/fake_detected_card_repository.dart';
import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_settings_repository.dart';
import '../fakes/fake_transaction_repository.dart';

/// The four sections are bottom-bar tabs. The drawer holds settings only.
void main() {
  Future<void> pumpMain(WidgetTester tester) async {
    final settings = FakeSettingsRepository();
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(
            value: FakeTransactionRepository()),
        RepositoryProvider<CardRepository>.value(value: FakeCardRepository()),
        RepositoryProvider<DetectedCardRepository>.value(
            value: FakeDetectedCardRepository()),
        RepositoryProvider<CardStatementRepository>.value(
            value: FakeCardStatementRepository()),
        RepositoryProvider<PayeeRepository>.value(value: FakePayeeRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(settings)),
          BlocProvider(create: (_) => DeveloperModeCubit(settings)),
          BlocProvider(create: (_) => FontCubit(settings)),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const MainScreen()),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the bottom bar has the four sections', (tester) async {
    await pumpMain(tester);
    for (final label in ['Expenses', 'Cards', 'People']) {
      // In the bar only: the app bar also names the open tab.
      expect(
          find.descendant(
              of: find.byType(BottomNavigationBar), matching: find.text(label)),
          findsOneWidget);
    }
  });

  testWidgets('Cards and People load only when first opened',
      (tester) async {
    await pumpMain(tester);
    expect(find.byType(CardsScreen, skipOffstage: false), findsNothing);
    expect(find.byType(PeopleScreen, skipOffstage: false), findsNothing);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(find.byType(PeopleScreen), findsOneWidget);
    // A tab swaps the content; the bar stays.
    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.byType(CardsScreen), findsOneWidget);
  });

  testWidgets('the drawer holds settings, not sections', (tester) async {
    await pumpMain(tester);
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    final drawer = find.byType(Drawer);
    expect(find.descendant(of: drawer, matching: find.text('Cards')),
        findsNothing);
    expect(find.descendant(of: drawer, matching: find.text('People')),
        findsNothing);
    expect(find.descendant(of: drawer, matching: find.text('Developer Mode')),
        findsWidgets);
  });
}
