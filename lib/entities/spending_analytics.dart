import 'package:fynans/entities/grouping_option.dart';

/// A single chart-ready spending slice: a category (or the aggregated
/// "Others" bucket) with its absolute amount and its share of total
/// spending (0-100).
class SpendingSlice {
  final String label;
  final double amount;
  final double percentage;

  const SpendingSlice({
    required this.label,
    required this.amount,
    required this.percentage,
  });
}

/// The spending in one day, week or month of a range.
class SpendingBucket {
  /// The first moment of the day, week or month.
  final DateTime start;

  /// The spending, counted once for each transaction.
  final double amount;

  /// The spending for each part label of the bar, for the stacked bars.
  /// Empty when the bars are not split. A transaction in two categories (two
  /// tags) counts in both.
  final Map<String, double> bySlice;

  const SpendingBucket(this.start, this.amount, this.bySlice);
}

/// Aggregated spending analytics for a date range, ready for the charts.
class SpendingAnalytics {
  /// Expense + debt - refund, as `Transaction.spendingEffect` defines it.
  final double totalSpending;

  /// The range's income, as `Transaction.incomeEffect` defines it.
  final double totalIncome;

  /// The time unit of [spendingOverTime]: day, week or month.
  final GroupingOption timeLevel;

  /// What [slices] split the spending by: tag, group or party.
  final GroupingOption categoryLevel;

  /// What splits each bar: a category level, or a time level shorter than
  /// [timeLevel] (a week in a month). Null when the bars are not split.
  final GroupingOption? stackLevel;

  /// The labels of the bar parts, in stacking order (bottom first): the
  /// slice labels for a category, or the shorter units in time order.
  final List<String> stackLabels;

  /// One bucket for each [timeLevel] unit of the range, in order. A bucket
  /// with no spending has an amount of zero.
  final List<SpendingBucket> spendingOverTime;

  /// The top-N categories plus an "Others" slice, largest first.
  final List<SpendingSlice> slices;

  const SpendingAnalytics({
    required this.totalSpending,
    required this.totalIncome,
    required this.timeLevel,
    required this.categoryLevel,
    required this.stackLevel,
    required this.stackLabels,
    required this.spendingOverTime,
    required this.slices,
  });
}
