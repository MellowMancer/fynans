import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

/// Sliding a row shows Edit, Delete and Cancel, and Delete asks first.
void main() {
  late FakeTransactionRepository repository;
  late Transaction row;

  setUp(() async {
    repository = FakeTransactionRepository();
    row = aTransaction(
      amount: 410,
      date: DateTime.now(),
      tags: ['food'],
      party: 'Cafe',
    );
    await repository.saveTransaction(row);
  });
  tearDown(() => repository.dispose());

  Future<void> pumpRow(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TransactionRepository>.value(value: repository),
          RepositoryProvider<PayeeRepository>.value(
              value: FakePayeeRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SlidableAutoCloseBehavior(
              // The real list's padding: no left gutter for the rows.
              child: ListView(
                padding: AppSpacing.pageInsets.copyWith(left: 0),
                children: [TransactionSwipeRow(transaction: row)],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> slideOpen(WidgetTester tester) async {
    await tester.drag(find.byType(TransactionListItem), const Offset(-500, 0));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<List<Transaction>> stored() => repository.fetchTransactionsInRange(
      range: DateRange.month(DateTime.now()));

  testWidgets('a slide stops open with three buttons, not a delete',
      (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);

    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(find.byType(TransactionListItem), findsOneWidget);
    expect(await stored(), hasLength(1));
  });
  testWidgets('Cancel closes the row', (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);

    await tap(tester, find.byIcon(Icons.close_rounded));

    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    expect(await stored(), hasLength(1));
  });

  testWidgets('Delete asks first; Cancel in the dialog keeps the row',
      (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);

    await tap(tester, find.byIcon(Icons.delete_outline_rounded));
    expect(find.text('Delete this transaction?'), findsOneWidget);

    await tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Cancel')));

    expect(find.byType(AlertDialog), findsNothing);
    expect(await stored(), hasLength(1));
  });

  testWidgets('Delete in the dialog deletes the row', (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);
    await tap(tester, find.byIcon(Icons.delete_outline_rounded));

    await tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Delete')));

    expect(await stored(), isEmpty);
  });

  testWidgets('Undo on the toast brings a deleted row back', (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);
    await tap(tester, find.byIcon(Icons.delete_outline_rounded));
    await tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Delete')));
    expect(await stored(), isEmpty);
    expect(find.text(TransactionSwipeRow.deletedMessage), findsOneWidget);

    await tap(tester, find.text('Undo'));

    expect((await stored()).single.party, 'Cafe');
  });

  Future<void> deleteRow(WidgetTester tester) async {
    await pumpRow(tester);
    await slideOpen(tester);
    await tap(tester, find.byIcon(Icons.delete_outline_rounded));
    await tap(
        tester,
        find.descendant(
            of: find.byType(AlertDialog), matching: find.text('Delete')));
  }

  testWidgets('the toast closes by itself after a few seconds',
      (tester) async {
    await deleteRow(tester);
    expect(find.text(TransactionSwipeRow.deletedMessage), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(TransactionSwipeRow.deletedMessage), findsNothing);
  });

  testWidgets('a sideways swipe closes the toast early', (tester) async {
    await deleteRow(tester);

    await tester.fling(find.text(TransactionSwipeRow.deletedMessage),
        const Offset(400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(TransactionSwipeRow.deletedMessage), findsNothing);
  });

  testWidgets('a screen reader gets Edit and Delete as row actions',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpRow(tester);

    final node = tester.getSemantics(find.byType(TransactionListItem));
    // The row's own node, or one that merges it, holds the actions.
    final labels = [
      for (SemanticsNode? n = node; n != null; n = n.parent)
        for (final id in n.getSemanticsData().customSemanticsActionIds ?? [])
          CustomSemanticsAction.getAction(id)?.label,
    ];
    expect(labels, containsAll(['Edit', 'Delete']));

    // Delete from the menu asks first, as the button does.
    tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id, SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
            const CustomSemanticsAction(label: 'Delete')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Edit opens the form in edit mode', (tester) async {
    await pumpRow(tester);
    await slideOpen(tester);

    await tap(tester, find.byIcon(Icons.edit_outlined));

    expect(find.text('Edit transaction'), findsOneWidget);
  });

  testWidgets('the advanced view\'s rows slide too, inside their group card',
      (tester) async {
    const summary = MonthlySummary(
        total: -410,
        totalIncome: 0,
        totalExpenses: 410,
        topTags: {},
        topGroups: {});
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TransactionRepository>.value(value: repository),
          RepositoryProvider<PayeeRepository>.value(
              value: FakePayeeRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: HierarchicalTransactionList(
              nodes: [
                HierarchyNode(
                  name: 'food',
                  summary: summary,
                  transactionCount: 1,
                  transactions: [row],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Food'));

    await slideOpen(tester);

    expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });
}
