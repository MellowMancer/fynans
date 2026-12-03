import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/use_cases/analyse_spending.dart';
import 'package:fynans/use_cases/build_transaction_hierarchy.dart';

import '../support/builders.dart';

void main() {
  final july = DateRange.month(DateTime(2026, 7));

  group('analyseSpending', () {
    test('computes income, spending and spending by day', () {
      final analytics = analyseSpending([
        aTransaction(amount: 120, date: DateTime(2026, 7, 5), tags: ['food']),
        aTransaction(amount: 30, date: DateTime(2026, 7, 5), tags: ['food']),
        aTransaction(amount: 500, date: DateTime(2026, 7, 6), isInflow: true),
      ], july);

      expect(analytics.totalSpending, 150);
      expect(analytics.totalIncome, 500);
      expect(analytics.timeLevel, GroupingOption.day);
      // One bucket for every day of July, empty days included.
      expect(analytics.spendingOverTime, hasLength(31));
      expect(analytics.spendingOverTime[4].start, DateTime(2026, 7, 5));
      expect(analytics.spendingOverTime[4].amount, 150);
      expect(analytics.spendingOverTime[5].amount, 0);
    });

    test('a range longer than a month counts spending by month', () {
      final analytics = analyseSpending([
        aTransaction(amount: 100, date: DateTime(2026, 1, 3)),
        aTransaction(amount: 50, date: DateTime(2026, 1, 20)),
        aTransaction(amount: 70, date: DateTime(2026, 3, 9)),
      ], DateRange.spanning(DateTime(2026, 1, 1), DateTime(2026, 12, 31)));

      expect(analytics.timeLevel, GroupingOption.month);
      expect(analytics.spendingOverTime, hasLength(12));
      expect(analytics.spendingOverTime.first.start, DateTime(2026, 1));
      expect(analytics.spendingOverTime.first.amount, 150);
      expect(analytics.spendingOverTime[1].amount, 0);
      expect(analytics.spendingOverTime[2].amount, 70);
    });

    test('folds the 6th+ tags into an "Others" bucket', () {
      final analytics = analyseSpending([
        aTransaction(amount: 60, date: DateTime(2026, 7, 1), tags: ['a']),
        aTransaction(amount: 50, date: DateTime(2026, 7, 2), tags: ['b']),
        aTransaction(amount: 40, date: DateTime(2026, 7, 3), tags: ['c']),
        aTransaction(amount: 30, date: DateTime(2026, 7, 4), tags: ['d']),
        aTransaction(amount: 20, date: DateTime(2026, 7, 5), tags: ['e']),
        aTransaction(amount: 8, date: DateTime(2026, 7, 6), tags: ['f']),
        aTransaction(amount: 2, date: DateTime(2026, 7, 7), tags: ['g']),
      ], july);

      // Top 5 individual tags + one "Others" slice.
      expect(analytics.slices, hasLength(kAnalyticsTopN + 1));
      final labels = analytics.slices.map((s) => s.label).toList();
      expect(labels, ['a', 'b', 'c', 'd', 'e', kOthersSliceLabel]);
      // f (8) + g (2) folded together.
      expect(analytics.slices.last.amount, 10);
    });

    test('computes per-slice percentages of total outflow', () {
      final analytics = analyseSpending([
        aTransaction(amount: 75, date: DateTime(2026, 7, 1), tags: ['food']),
        aTransaction(amount: 25, date: DateTime(2026, 7, 2), tags: ['travel']),
      ], july);

      final food = analytics.slices.firstWhere((s) => s.label == 'food');
      final travel = analytics.slices.firstWhere((s) => s.label == 'travel');
      expect(food.percentage, 75);
      expect(travel.percentage, 25);
    });

    test('guards divide-by-zero: no NaN percentages when outflow is 0', () {
      // Only credit transactions -> zero outflow.
      final analytics = analyseSpending([
        aTransaction(amount: 500, date: DateTime(2026, 7, 6), isInflow: true),
      ], july);

      expect(analytics.totalSpending, 0);
      expect(analytics.slices, isEmpty);
    });

    test('the grouping picks the levels: party slices, week buckets', () {
      final analytics = analyseSpending(
          [
            // Wednesday 1 Jul and Friday 3 Jul share the week of Monday 29 Jun.
            aTransaction(
                amount: 100, date: DateTime(2026, 7, 1), party: 'x@upi'),
            aTransaction(amount: 40, date: DateTime(2026, 7, 3), party: 'Shop'),
            aTransaction(
                amount: 60, date: DateTime(2026, 7, 8), party: 'x@upi'),
          ],
          july,
          grouping: [
            GroupingOption.people,
            GroupingOption.tag,
            GroupingOption.week
          ],
          partyNames: {'x@upi': 'Asha'});

      expect(analytics.categoryLevel, GroupingOption.people);
      expect(analytics.timeLevel, GroupingOption.week);
      expect(analytics.slices.map((s) => s.label), ['Asha', 'Shop']);

      final first = analytics.spendingOverTime.first;
      expect(first.start, DateTime(2026, 6, 29));
      expect(first.amount, 140);
      expect(first.bySlice, {'Asha': 100, 'Shop': 40});
      expect(analytics.spendingOverTime[1].bySlice, {'Asha': 60});
    });

    test('untagged spending is its own slice, so the stacks add up', () {
      final analytics = analyseSpending(
          [
            aTransaction(
                amount: 70, date: DateTime(2026, 7, 1), tags: ['food']),
            aTransaction(amount: 30, date: DateTime(2026, 7, 1)),
          ],
          july,
          grouping: [GroupingOption.tag]);

      expect(
          analytics.slices.map((s) => s.label), ['food', kUncategorizedBucket]);
      expect(analytics.spendingOverTime.first.bySlice,
          {'food': 70, kUncategorizedBucket: 30});
    });

    test('the stacks fold the categories outside the top N into Others', () {
      final analytics = analyseSpending(
          [
            aTransaction(amount: 50, date: DateTime(2026, 7, 1), tags: ['a']),
            aTransaction(amount: 30, date: DateTime(2026, 7, 1), tags: ['b']),
            aTransaction(amount: 20, date: DateTime(2026, 7, 1), tags: ['c']),
          ],
          july,
          grouping: [GroupingOption.tag],
          topN: 1);

      expect(analytics.spendingOverTime.first.bySlice,
          {'a': 50, kOthersSliceLabel: 50});
    });

    test('month › week splits each month into its weeks', () {
      final analytics = analyseSpending(
          [
            // 1 Jul is a Wednesday: week 1 runs from Monday 29 Jun.
            aTransaction(amount: 10, date: DateTime(2026, 7, 2)),
            aTransaction(amount: 20, date: DateTime(2026, 7, 6)),
            aTransaction(amount: 40, date: DateTime(2026, 7, 31)),
          ],
          july,
          grouping: [GroupingOption.month, GroupingOption.week]);

      expect(analytics.timeLevel, GroupingOption.month);
      expect(analytics.stackLevel, GroupingOption.week);
      expect(analytics.stackLabels, ['Week 1', 'Week 2', 'Week 5']);
      expect(analytics.spendingOverTime.single.bySlice,
          {'Week 1': 10, 'Week 2': 20, 'Week 5': 40});
    });

    test('week › day splits each week into its weekdays', () {
      final analytics = analyseSpending(
          [
            aTransaction(amount: 10, date: DateTime(2026, 7, 8)), // Wednesday
            aTransaction(amount: 20, date: DateTime(2026, 7, 6)), // Monday
          ],
          july,
          grouping: [GroupingOption.week, GroupingOption.day]);

      expect(analytics.stackLabels, ['Mon', 'Wed']);
    });

    test('a time level alone does not split the bars', () {
      final analytics = analyseSpending(
          [
            aTransaction(
                amount: 10, date: DateTime(2026, 7, 8), tags: ['food']),
          ],
          july,
          grouping: [GroupingOption.week, GroupingOption.month]);

      // Month is longer than the week bars, so it cannot split them.
      expect(analytics.stackLevel, isNull);
      expect(analytics.stackLabels, isEmpty);
      expect(
          analytics.spendingOverTime.every((b) => b.bySlice.isEmpty), isTrue);
      // The pie still splits by tag.
      expect(analytics.slices.single.label, 'food');
    });

    test('a category alone splits the default time bars', () {
      final analytics = analyseSpending(
          [
            aTransaction(amount: 10, date: DateTime(2026, 7, 8), party: 'Shop'),
          ],
          july,
          grouping: [GroupingOption.people]);

      expect(analytics.timeLevel, GroupingOption.day);
      expect(analytics.stackLevel, GroupingOption.people);
      expect(analytics.categoryLevel, GroupingOption.people);
      expect(analytics.stackLabels, ['Shop']);
    });
  });
}
