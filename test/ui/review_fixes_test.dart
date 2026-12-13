import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/month_year_wheel_picker.dart';
import 'package:fynans/use_cases/build_transaction_hierarchy.dart';

import '../support/builders.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_summary.dart';

void main() {
  group('time buckets are chronological, not ranked by total', () {
    const build = BuildTransactionHierarchy();

    test('days list newest first regardless of amount', () {
      final nodes = build([
        aTransaction(
            date: DateTime(2026, 7, 3), amount: 900), // biggest, oldest
        aTransaction(
            date: DateTime(2026, 7, 19), amount: 5), // smallest, newest
        aTransaction(date: DateTime(2026, 7, 8), amount: 100),
      ], [
        GroupingOption.day
      ]);

      expect(
        nodes.map((n) => n.name).toList(),
        ['19 Jul 2026', '8 Jul 2026', '3 Jul 2026'],
      );
    });

    test('weeks and months are chronological too', () {
      for (final option in [GroupingOption.week, GroupingOption.month]) {
        final nodes = build([
          aTransaction(date: DateTime(2026, 5, 4), amount: 900),
          aTransaction(date: DateTime(2026, 7, 20), amount: 5),
        ], [
          option
        ]);
        expect(nodes.first.name.contains('Jul'), isTrue,
            reason: '$option should put the newest bucket first');
      }
    });

    test('non-time groupings still rank by total', () {
      final big =
          aTransaction(date: DateTime(2026, 7, 1), amount: 500, group: ['Big']);
      final small =
          aTransaction(date: DateTime(2026, 7, 9), amount: 5, group: ['Small']);
      final nodes = build([small, big], [GroupingOption.group]);

      // total = income - expenses, so the *smallest* expense ranks highest.
      expect(nodes.first.name, 'Small');
    });

    test('only day/week/month are chronological', () {
      expect(GroupingOption.day.isChronological, isTrue);
      expect(GroupingOption.week.isChronological, isTrue);
      expect(GroupingOption.month.isChronological, isTrue);
      expect(GroupingOption.group.isChronological, isFalse);
      expect(GroupingOption.tag.isChronological, isFalse);
      expect(GroupingOption.people.isChronological, isFalse);
    });
  });

  group('month wheel clamps to the declared range', () {
    testWidgets('a month past lastDate is clamped back', (tester) async {
      final emitted = <DateTime>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: MonthYearWheelPicker(
                initialDate: DateTime(2026, 7),
                firstDate: DateTime(2021, 7),
                lastDate: DateTime(2026, 7),
                onChanged: emitted.add,
              ),
            ),
          ),
        ),
      );

      final state = tester.state<MonthYearWheelPickerState>(
        find.byType(MonthYearWheelPicker),
      );
      // Simulate scrolling the month wheel to December of the final year.
      state.debugSelect(monthIndex: 11, yearIndex: 5);
      await tester.pump();

      expect(emitted.last, DateTime(2026, 7),
          reason: 'December 2026 is past lastDate and must clamp');
    });

    testWidgets('a month before firstDate is clamped forward', (tester) async {
      final emitted = <DateTime>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              height: 200,
              child: MonthYearWheelPicker(
                initialDate: DateTime(2026, 7),
                firstDate: DateTime(2021, 7),
                lastDate: DateTime(2026, 7),
                onChanged: emitted.add,
              ),
            ),
          ),
        ),
      );

      tester
          .state<MonthYearWheelPickerState>(find.byType(MonthYearWheelPicker))
          .debugSelect(monthIndex: 0, yearIndex: 0); // Jan 2021
      await tester.pump();

      expect(emitted.last, DateTime(2021, 7));
    });
  });

  group('TransactionTotals', () {
    const summary = MonthlySummary(
      total: -1500,
      totalIncome: 5000,
      totalExpenses: 6500,
      topTags: {'food': 4000, 'travel': 2500, 'groceries': 1200},
      topGroups: {'goa trip': 2500, 'office': 900, 'home': 400},
    );

    Widget host(Widget child) => MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(width: 400, height: 360, child: child),
          ),
        );

    double splitOpacity(WidgetTester tester) => tester
        .widget<AnimatedOpacity>(find.ancestor(
            of: find.text('Net'), matching: find.byType(AnimatedOpacity)))
        .opacity;

    testWidgets('the money spent leads, with the money in and the net under it',
        (tester) async {
      await tester.pumpWidget(host(const TransactionTotals(summary: summary)));

      expect(find.text('Spent'), findsOneWidget);
      expect(find.text('Inflow'), findsOneWidget);
      expect(find.text('Net'), findsOneWidget);
      expect(find.text('Per day'), findsNothing, reason: 'no pace given');
      expect(splitOpacity(tester), 1);
      expect(tester.takeException(), isNull, reason: 'the lines fit');
    });

    testWidgets(
        'every started period shows its daily pace; a running one, its days left',
        (tester) async {
      await tester.pumpWidget(host(const TransactionTotals(
          summary: summary, pace: (perDay: 500, daysLeft: 18))));
      expect(find.text('18 days left'), findsOneWidget);

      await tester.pumpWidget(host(const TransactionTotals(
          summary: summary, pace: (perDay: 500, daysLeft: null))));

      expect(find.text('Per day'), findsOneWidget);
      expect(find.textContaining('left'), findsNothing,
          reason: 'a past period');
      expect(tester.takeException(), isNull, reason: 'three tiles fit');
    });

    testWidgets('the net is mango when positive and red when negative',
        (tester) async {
      MoneyTone netTone() => tester
          .widget<MoneyText>(find.descendant(
              of: find.ancestor(
                      of: find.text('Net'), matching: find.byType(Column))
                  .first,
              matching: find.byType(MoneyText)))
          .tone;

      await tester.pumpWidget(host(const TransactionTotals(summary: summary)));
      expect(netTone(), MoneyTone.negative, reason: 'the net is -1,500');

      await tester.pumpWidget(host(const TransactionTotals(
          summary: MonthlySummary(
              total: 500,
              totalIncome: 1000,
              totalExpenses: 500,
              topTags: {},
              topGroups: {}))));
      expect(netTone(), MoneyTone.accent);
    });

    testWidgets('while the figures load, the split keeps its place unseen',
        (tester) async {
      await tester.pumpWidget(
          host(const TransactionTotals(summary: summary, ghost: true)));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ghost-amount')), findsOneWidget);
      expect(splitOpacity(tester), 0);
    });
  });
}
