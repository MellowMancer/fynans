import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/recipients_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

void main() {
  testWidgets('frequent recipients are listed, one-offs are under Seen once',
      (tester) async {
    final transactions = FakeTransactionRepository();
    // Money both ways makes Ravi a person, so he shows under People.
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await transactions
        .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
    await transactions.saveTransaction(aTransaction(party: 'Once Only'));

    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(
            value: FakePayeeRepository()),
      ],
      child: MaterialApp(
          theme: AppTheme.light(), home: const RecipientsScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    // Search covers every type and the one-offs.
    await tester.enterText(find.byType(TextField), 'once');
    await tester.pumpAndSettle();
    expect(find.text('Seen once (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('rename dialog', () {
    Future<void> openRename(WidgetTester tester) async {
      final transactions = FakeTransactionRepository();
      await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
      await transactions
          .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
      await tester.pumpWidget(MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TransactionRepository>.value(value: transactions),
          RepositoryProvider<PayeeRepository>.value(
              value: FakePayeeRepository()),
        ],
        child: MaterialApp(
            theme: AppTheme.light(), home: const RecipientsScreen()),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ravi Kumar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Rename'));
      await tester.pumpAndSettle();
    }

    testWidgets('Cancel closes it without an error', (tester) async {
      await openRename(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('Save renames the recipient', (tester) async {
      await openRename(tester);
      await tester.enterText(find.byType(TextField), 'Ravi');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Ravi'), findsOneWidget);
    });
  });

  testWidgets('a recipient shows 5 transactions, the rest behind Show more',
      (tester) async {
    // Tall enough that the lazy list builds every card.
    tester.view.physicalSize = const Size(1200, 12000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final transactions = FakeTransactionRepository();
    for (var day = 1; day <= 7; day++) {
      await transactions.saveTransaction(
          // Money both ways keeps Ravi under People.
          aTransaction(
              party: 'Ravi Kumar',
              date: DateTime(2026, 7, day),
              isInflow: day == 1));
    }
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(value: FakePayeeRepository()),
      ],
      child:
          MaterialApp(theme: AppTheme.light(), home: const RecipientsScreen()),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ravi Kumar'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionListItem), findsNWidgets(5));
    await tester.tap(find.text('Show more (2)'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionListItem), findsNWidgets(7));
    expect(find.textContaining('Show more'), findsNothing);
  });

  testWidgets('All shows every type with its icon; tabs and filters narrow it',
      (tester) async {
    final transactions = FakeTransactionRepository();
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await transactions
        .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
    // A card payment makes the cafe a merchant.
    for (var i = 0; i < 2; i++) {
      await transactions
          .saveTransaction(aTransaction(party: 'Corner Cafe', cardLast4: '1234'));
    }
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(value: FakePayeeRepository()),
      ],
      child:
          MaterialApp(theme: AppTheme.light(), home: const RecipientsScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Corner Cafe'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.storefront_outlined), findsOneWidget);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(find.text('Corner Cafe'), findsNothing);

    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmed by you'));
    await tester.pumpAndSettle();
    expect(find.text('Ravi Kumar'), findsNothing);
    // MonoText sets its text in capitals.
    expect(find.text('NOTHING HERE'), findsOneWidget);
  });
}
