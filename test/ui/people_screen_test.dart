import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/people_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

/// Fails the first query, like a database that is not ready yet.
class _FailsOnce extends FakeTransactionRepository {
  bool _failed = false;

  @override
  Stream<List<Transaction>> listenToTransactionsInRange({
    required DateRange range,
    TransactionFilter? filter,
  }) {
    if (_failed) {
      return super.listenToTransactionsInRange(range: range, filter: filter);
    }
    _failed = true;
    return Stream.error(StateError('SQL error: SELECT party'));
  }
}

void main() {
  testWidgets('people seen only once show without "Nothing here"',
      (tester) async {
    final transactions = FakeTransactionRepository();
    await transactions.saveTransaction(aTransaction(party: 'Once Only'));
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(
            value: FakePayeeRepository()),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: const PeopleScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Seen once (1)'), findsOneWidget);
    expect(find.text('NOTHING HERE'), findsNothing);
    expect(find.text('Nothing here'), findsNothing);
  });

  testWidgets('a failed load shows an error, and Retry loads the people',
      (tester) async {
    final transactions = _FailsOnce();
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(
            value: FakePayeeRepository()),
      ],
      child: MaterialApp(theme: AppTheme.light(), home: const PeopleScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Could not load people'), findsOneWidget);
    expect(find.textContaining('SQL'), findsNothing, reason: 'no raw error');

    await tester.tap(find.text('Retry'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
  });

  testWidgets('frequent people are listed, one-offs are under Seen once',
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
          theme: AppTheme.light(), home: const PeopleScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    // Search covers every type and the one-offs.
    await tester.enterText(find.byType(TextField), 'once');
    await tester.pumpAndSettle();
    expect(find.text('Seen once (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Seen once is open when it is the only section, closed beside '
      'frequent people', (tester) async {
    final transactions = FakeTransactionRepository();
    await transactions.saveTransaction(aTransaction(party: 'Once Only'));
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(
            value: FakePayeeRepository()),
      ],
      child: MaterialApp(
          theme: AppTheme.light(), home: const PeopleScreen()),
    ));
    await tester.pumpAndSettle();

    // The only section: open, so the person shows without a tap.
    expect(find.text('Once Only'), findsOneWidget);

    // Money both ways makes Ravi frequent: the one-offs fold away again.
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await transactions
        .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Once Only'), findsNothing);
  });

  group('edit sheet', () {
    late FakePayeeRepository payees;

    Future<void> openEdit(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 4000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      payees = FakePayeeRepository();
      final transactions = FakeTransactionRepository();
      await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
      await transactions
          .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
      await tester.pumpWidget(MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TransactionRepository>.value(value: transactions),
          RepositoryProvider<PayeeRepository>.value(value: payees),
        ],
        child: MaterialApp(
            theme: AppTheme.light(), home: const PeopleScreen()),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ravi Kumar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
    }

    testWidgets('the card shows the type, name and spellings',
        (tester) async {
      await openEdit(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Three texts: the label's halo, fill and outline.
      expect(find.text('PERSON'), findsNWidgets(3));
      // The card's name, and the party on each transaction below it.
      expect(find.text('Ravi Kumar'), findsNWidgets(3));
      expect(find.text('ravi kumar'), findsOneWidget);
    });

    testWidgets('card spellings end in an ellipsis; the sheet shows them whole',
        (tester) async {
      await openEdit(tester);
      // The sheet's row, the last one built.
      final inSheet = tester.widget<Text>(find.text('ravi kumar').last);
      expect(inSheet.maxLines, isNull);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      final onCard = tester.widget<Text>(find.text('ravi kumar'));
      expect(onCard.maxLines, 1);
      expect(onCard.overflow, TextOverflow.ellipsis);
    });

    testWidgets('Cancel closes it without an error or a change',
        (tester) async {
      await openEdit(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Edit person'), findsNothing);
      expect(payees.directory.payees, isEmpty);
    });

    testWidgets('Save is off until something changes', (tester) async {
      await openEdit(tester);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit person'), findsOneWidget,
          reason: 'nothing changed, so Save takes no taps');

      // The same name again is not a change.
      await tester.enterText(find.byType(TextField).first, 'Ravi Kumar');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit person'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Ravi');
      // A frame, so that Save rebuilds as on.
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Edit person'), findsNothing);
      expect(payees.directory.payees.single.name, 'Ravi');
    });

    testWidgets('Save applies the name and the type together',
        (tester) async {
      await openEdit(tester);
      await tester.enterText(find.byType(TextField).first, 'Ravi');
      await tester.tap(find.text('Merchant'));
      // A frame, so that Save rebuilds as on.
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final payee = payees.directory.payees.single;
      expect(payee.name, 'Ravi');
      expect(payee.type, PersonType.merchant);
      // Three texts: the label's halo, fill and outline.
      expect(find.text('MERCHANT'), findsNWidgets(3));
    });
  });

  testWidgets('a person shows 5 transactions, the rest behind Show more',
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
          MaterialApp(theme: AppTheme.light(), home: const PeopleScreen()),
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
          MaterialApp(theme: AppTheme.light(), home: const PeopleScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    expect(find.text('Corner Cafe'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.storefront), findsOneWidget);

    // The tab bar is above the rows, whose tabs also say Person.
    await tester.tap(find.text('Person').first);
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
