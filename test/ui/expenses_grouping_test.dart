import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/transactions_list_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/spending_charts.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';

import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

/// The Expenses tab has one view. With no grouping (the default) it lists
/// the range's transactions flat; with a grouping it shows the tree. A switch
/// shows the range as charts instead.
void main() {
  testWidgets('no grouping lists flat, and a grouping shows the tree',
      (tester) async {
    final repository = FakeTransactionRepository()
      ..seed([
        aTransaction(party: 'Corner Cafe', tags: ['food'], date: DateTime.now())
      ]);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      RepositoryProvider<TransactionRepository>.value(
        value: repository,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: BlocProvider(
            create: (_) =>
                AdvancedViewBloc(repository)..add(AdvancedViewDataFetched()),
            child: const TransactionsListScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FlatTransactionList), findsOneWidget);
    expect(find.text('None'), findsOneWidget);
    expect(find.text('Corner Cafe'), findsOneWidget);

    tester
        .element(find.byType(TransactionsListScreen))
        .read<AdvancedViewBloc>()
        .add(AdvancedViewHierarchyChanged([GroupingOption.tag]));
    // The fake's cancel() returns a future of the root zone, so the refetch
    // resumes on the real event loop, not in the test's fake time.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.byType(HierarchicalTransactionList), findsOneWidget);
    expect(find.text('FOOD'), findsOneWidget);

    // The switch under the grouping row shows the same range as charts.
    await tester.tap(find.text('Charts'));
    await tester.pumpAndSettle();
    expect(find.byType(SpendingCharts), findsOneWidget);
    expect(find.text('Spending over time'), findsOneWidget);
    // The grouping is Tag, so the pie splits by tag.
    expect(find.text('Spending by tag'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget, reason: 'the tag slice');
    // The grouping drives the charts, so it stays, and so does the filter.
    expect(find.text('GROUPED BY'), findsOneWidget);
    expect(find.text('Filter'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();
    expect(find.byType(HierarchicalTransactionList), findsOneWidget);
    expect(find.text('GROUPED BY'), findsOneWidget);
  });
}
