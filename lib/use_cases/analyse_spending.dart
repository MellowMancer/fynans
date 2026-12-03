import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/entities/spending_analytics.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/build_transaction_hierarchy.dart';
import 'package:fynans/use_cases/date_range_presets.dart';

/// Number of individual slices shown before the rest fold into "Others".
const int kAnalyticsTopN = 5;

/// Label for the aggregated remainder slice.
const String kOthersSliceLabel = 'Others';

/// The span, in whole days, from which the default time unit is the month
/// instead of the day. A calendar month spans at most 30 whole days.
const int kMonthlyBucketsFromDays = 31;

/// Folds the [range]'s [transactions] into chart-ready analytics.
///
/// The [grouping] sets the charts, in its order:
/// - The first time level (day, week or month) is the bar unit. Without one,
///   the unit is the day, or the month for a long range.
/// - The first other level that is a category, or a time unit shorter than
///   the bar unit, splits each bar. Without one, the bars are not split.
/// - The pie splits by that category; else by the first category level;
///   else by tag. The party level uses the names in [partyNames].
SpendingAnalytics analyseSpending(
  List<Transaction> transactions,
  DateRange range, {
  List<GroupingOption> grouping = const [],
  Map<String, String> partyNames = const {},
  int topN = kAnalyticsTopN,
}) {
  final timeLevel = grouping.firstWhere((o) => o.isChronological,
      orElse: () =>
          range.end.difference(range.start).inDays >= kMonthlyBucketsFromDays
              ? GroupingOption.month
              : GroupingOption.day);
  final stackLevel = grouping
      .where((o) =>
          o != timeLevel &&
          (!o.isChronological || _units.indexOf(o) < _units.indexOf(timeLevel)))
      .firstOrNull;
  final stackIsTime = stackLevel?.isChronological ?? false;
  final categoryLevel = stackLevel != null && !stackIsTime
      ? stackLevel
      : grouping.firstWhere((o) => !o.isChronological,
          orElse: () => GroupingOption.tag);

  double totalSpending = 0;
  double totalIncome = 0;
  final Map<DateTime, double> spendingByBucket = {};
  final Map<String, double> spendingByCategory = {};
  // The bar parts before the categories outside the top N fold into Others.
  final Map<DateTime, Map<String, double>> partsByBucket = {};
  // The time order of each shorter unit, for a split by time.
  final Map<String, int> unitOrder = {};

  for (final t in transactions) {
    totalIncome += t.incomeEffect;
    final spent = t.spendingEffect;
    if (spent == 0) continue;

    totalSpending += spent;
    final bucket = _bucketStart(timeLevel, t.date);
    spendingByBucket.update(bucket, (v) => v + spent, ifAbsent: () => spent);
    for (final key in categoryKeysFor(categoryLevel, t, partyNames)) {
      spendingByCategory.update(key, (v) => v + spent, ifAbsent: () => spent);
    }

    if (stackLevel == null) continue;
    final parts = partsByBucket.putIfAbsent(bucket, () => {});
    if (stackIsTime) {
      final (label, order) = _unitWithin(stackLevel, timeLevel, bucket, t.date);
      unitOrder[label] = order;
      parts.update(label, (v) => v + spent, ifAbsent: () => spent);
    } else {
      for (final key in categoryKeysFor(stackLevel, t, partyNames)) {
        parts.update(key, (v) => v + spent, ifAbsent: () => spent);
      }
    }
  }

  final slices = _buildSlices(spendingByCategory, totalSpending, topN);
  final shown = {for (final s in slices) s.label};
  // In a split by category, a category outside the top N counts in Others.
  Map<String, double> bySlice(Map<String, double>? parts) {
    if (parts == null || stackIsTime) return parts ?? const {};
    final result = <String, double>{};
    parts.forEach((key, amount) => result.update(
        shown.contains(key) ? key : kOthersSliceLabel, (v) => v + amount,
        ifAbsent: () => amount));
    return result;
  }

  return SpendingAnalytics(
    totalSpending: totalSpending,
    totalIncome: totalIncome,
    timeLevel: timeLevel,
    categoryLevel: categoryLevel,
    stackLevel: stackLevel,
    stackLabels: stackLevel == null
        ? const []
        : stackIsTime
            ? (unitOrder.keys.toList()
              ..sort((a, b) => unitOrder[a]!.compareTo(unitOrder[b]!)))
            : [for (final s in slices) s.label],
    spendingOverTime: [
      for (var b = _bucketStart(timeLevel, range.start);
          !b.isAfter(range.end);
          b = _nextBucket(timeLevel, b))
        SpendingBucket(b, spendingByBucket[b] ?? 0, bySlice(partsByBucket[b])),
    ],
    slices: slices,
  );
}

/// The time units, shortest first.
const _units = [GroupingOption.day, GroupingOption.week, GroupingOption.month];

/// The weekday names, Monday first, as [DateTime.weekday] numbers them.
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// The label and the time order of the [unit] (a day or a week) that [date]
/// falls in, inside the bar of [barUnit] that starts at [bucket].
(String, int) _unitWithin(GroupingOption unit, GroupingOption barUnit,
    DateTime bucket, DateTime date) {
  if (unit == GroupingOption.week) {
    // Week 1 is the week that holds the first day of the month.
    final first = _bucketStart(GroupingOption.week, bucket);
    final week = _bucketStart(GroupingOption.week, date);
    final n = (week.difference(first).inHours / 24).round() ~/ 7 + 1;
    return ('Week $n', n);
  }
  // A day inside a week is its weekday, and inside a month, its date.
  if (barUnit == GroupingOption.week) {
    return (
      _weekdays[date.weekday - 1],
      (date.weekday - kWeekStartsOn + 7) % 7,
    );
  }
  return ('${date.day}', date.day);
}

/// The first moment of the day, week or month that contains [date].
DateTime _bucketStart(GroupingOption level, DateTime date) => switch (level) {
      GroupingOption.month => DateTime(date.year, date.month),
      GroupingOption.week => DateTime(date.year, date.month,
          date.day - (date.weekday - kWeekStartsOn + 7) % 7),
      _ => DateTime(date.year, date.month, date.day),
    };

/// The start of the bucket after [start].
DateTime _nextBucket(GroupingOption level, DateTime start) => switch (level) {
      GroupingOption.month => DateTime(start.year, start.month + 1),
      GroupingOption.week => DateTime(start.year, start.month, start.day + 7),
      _ => DateTime(start.year, start.month, start.day + 1),
    };

List<SpendingSlice> _buildSlices(
  Map<String, double> spendingByCategory,
  double totalSpending,
  int topN,
) {
  // A pie slice must be positive. A refund can leave a category at zero or
  // below, and that category is then not shown.
  final sorted = spendingByCategory.entries.where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  final buckets = sorted.take(topN).toList();
  if (sorted.length > topN) {
    final othersValue = sorted.skip(topN).fold(0.0, (sum, e) => sum + e.value);
    buckets.add(MapEntry(kOthersSliceLabel, othersValue));
  }

  return buckets
      .map((e) => SpendingSlice(
            label: e.key,
            amount: e.value,
            percentage: totalSpending <= 0 ? 0 : e.value / totalSpending * 100,
          ))
      .toList();
}
