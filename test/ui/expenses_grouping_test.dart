import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/transactions_list_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/spending_charts.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';
import 'package:fynans/ui/widgets/transaction_summary.dart';
import 'package:mocktail/mocktail.dart';

import '../fakes/fake_transaction_repository.dart';
import '../fakes/mock_transaction_repository.dart';
import '../support/builders.dart';

/// The Expenses tab has one view. With no grouping (the default) it lists
/// the range's transactions flat; with a grouping it shows the tree. A switch
/// shows the range as charts instead.
void main() {
  setUpAll(() {
    registerFallbackValue(DateRange.month(DateTime(2026)));
    registerFallbackValue(const TransactionFilter.empty());
  });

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
    expect(find.text('Group'), findsOneWidget);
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

    // The switch at the end of the grouping row shows the range as charts.
    await tester.tap(find.byTooltip('Charts'));
    await tester.pumpAndSettle();
    expect(find.byType(SpendingCharts), findsOneWidget);
    expect(find.text('Spending over time'), findsOneWidget);
    // The grouping is Tag, so the pie splits by tag.
    expect(find.text('Spending by tag'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget, reason: 'the tag slice');
    // The grouping drives the charts, so it stays, and so does the filter.
    expect(find.text('Tag'), findsOneWidget, reason: 'the grouping button');
    expect(find.text('Filter'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('List'));
    await tester.pumpAndSettle();
    expect(find.byType(HierarchicalTransactionList), findsOneWidget);
    expect(find.text('Tag'), findsOneWidget);
  });

  testWidgets('the net slides with a swipe and changes period past the edge',
      (tester) async {
    final repository = FakeTransactionRepository()
      ..seed([aTransaction(party: 'Corner Cafe', date: DateTime.now())]);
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
    final ghost = find.byKey(const ValueKey('ghost-amount'));
    final net = find.byType(TransactionTotals).first;
    final restX = tester.getTopLeft(net).dx;
    final label = tester.getCenter(find.text('This month'));
    final width = tester.getSize(find.byType(TransactionsListScreen)).width;

    // A short, slow drag carries the net with the finger, with the
    // neighbour's ghost at the edge, then springs back.
    final gesture = await tester.startGesture(label);
    await gesture.moveBy(const Offset(20, 0)); // past the drag slop
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(tester.getTopLeft(net).dx, closeTo(restX + 40, 1));
    expect(ghost, findsOneWidget);
    final cafe = find.text('Corner Cafe');
    expect(rowOpacity(tester, cafe), inExclusiveRange(0, 1),
        reason: 'the rows fade with the drag');
    await tester.pump(const Duration(seconds: 1)); // slow: no fling
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(net).dx, closeTo(restX, 1));
    expect(ghost, findsNothing);
    expect(rowOpacity(tester, cafe), 1, reason: 'and come back with the card');

    // Toward the future, the edge resists and springs back.
    await tester.timedDrag(find.text('This month'), Offset(-width * 0.6, 0),
        const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('This month'), findsOneWidget);

    // A long drag to the right turns to the previous period. Its net is a
    // ghost until its figures arrive, and no spinner shows.
    await tester.timedDrag(find.text('This month'), Offset(width * 0.6, 0),
        const Duration(seconds: 1));
    // The period changes on release, while the card still slides, so its
    // figures load during the slide.
    await tester.pump();
    final bloc = tester
        .element(find.byType(TransactionsListScreen))
        .read<AdvancedViewBloc>();
    expect(bloc.state, isA<AdvancedViewLoadSuccess>().having((s) => s.period,
        'period', CalendarPeriod(PeriodUnit.month, DateTime.now()).shift(-1)));
    expect(tester.getTopLeft(net).dx, isNot(closeTo(restX, 1)));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(net).dx, closeTo(restX, 1));
    expect(find.text('This month'), findsNothing);
    expect(ghost, findsOneWidget);
    expect(find.byType(AppLoading), findsNothing);
    expect(rowOpacity(tester, find.text('Corner Cafe')), 0,
        reason: "the old period's rows hide under the new period's name");

    // The new rows come in: part way, then fully.
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(); // the new snapshot
    await tester.pump(); // the entrance's first frame
    await tester.pump(const Duration(milliseconds: 100));
    final empty = find.text('No transactions');
    expect(rowOpacity(tester, empty), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(rowOpacity(tester, empty), 1);
    expect(ghost, findsNothing);
    expect(find.text('Corner Cafe'), findsNothing,
        reason: "this month's spend is not in the previous month");
  });

  testWidgets("a period's rows show when they arrive in the fade's first frame",
      (tester) async {
    // A live stream per query, so the test decides when each snapshot
    // arrives. On a phone, the database can answer before the old rows'
    // fade draws a frame.
    final streams = <StreamController<List<Transaction>>>[];
    final repository = MockTransactionRepository();
    when(() => repository.listenToTransactionsInRange(
          range: any(named: 'range'),
          filter: any(named: 'filter'),
        )).thenAnswer((_) {
      final stream = StreamController<List<Transaction>>();
      streams.add(stream);
      return stream.stream;
    });
    final now = DateTime.now();
    final bloc = AdvancedViewBloc(repository,
        initialPeriod: CalendarPeriod(PeriodUnit.month, now))
      ..add(AdvancedViewDataFetched());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      RepositoryProvider<TransactionRepository>.value(
        value: repository,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: BlocProvider.value(
            value: bloc,
            child: const TransactionsListScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    streams.last.add([aTransaction(party: 'This Shop', date: now)]);
    await tester.pumpAndSettle();

    bloc.add(AdvancedViewPeriodChanged(
        CalendarPeriod(PeriodUnit.month, now).shift(-1)));
    // The switch to the new stream resumes on the real event loop. No fade
    // time passes while it runs.
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    expect(streams, hasLength(2));
    streams.last.add([
      aTransaction(party: 'Last Shop', date: DateTime(now.year, now.month - 1))
    ]);
    await tester.pump(); // the new rows arrive in the same frame

    // The old rows leave first. The new rows wait for them.
    await tester.pump(const Duration(milliseconds: 100));
    expect(
        rowOpacity(tester, find.text('This Shop')), inExclusiveRange(0, 1));
    expect(find.text('Last Shop'), findsNothing);
    await tester.pumpAndSettle();

    expect(rowOpacity(tester, find.text('Last Shop')), 1);
    expect(find.text('This Shop'), findsNothing);
  });

  testWidgets('a swipe during the rows\' arrival takes them out smoothly',
      (tester) async {
    final now = DateTime.now();
    final repository = FakeTransactionRepository()
      ..seed([
        for (var m = 0; m < 3; m++)
          aTransaction(
              party: 'Shop $m', date: DateTime(now.year, now.month - m, 5)),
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

    // A turn, then a pause: the card lands, but lower rows still arrive.
    await tester.tap(find.byTooltip('Previous period'));
    for (var i = 0; i < 13; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      if (i == 1) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      }
    }
    final shop1 = find.text('Shop 1');
    expect(rowOpacity(tester, shop1), closeTo(1, 0.01));

    // The next turn starts its exit from what is on screen: no jump.
    await tester.tap(find.byTooltip('Previous period'));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.pump(const Duration(milliseconds: 40));
    expect(rowOpacity(tester, shop1), greaterThan(0.95));
  });
}

/// The opacity of the row that holds [finder].
double rowOpacity(WidgetTester tester, Finder finder) => tester
    .widget<Opacity>(find
        .descendant(
          of: find.ancestor(
              of: finder, matching: find.byType(StaggeredEntrance)),
          matching: find.byType(Opacity),
        )
        .first)
    .opacity;
