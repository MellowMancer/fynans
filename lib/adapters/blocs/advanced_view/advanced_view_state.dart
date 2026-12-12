part of 'advanced_view_bloc.dart';

@immutable
sealed class AdvancedViewState {
  const AdvancedViewState();
}

final class AdvancedViewLoading extends AdvancedViewState {
  const AdvancedViewLoading();
}

final class AdvancedViewFailure extends AdvancedViewState {
  final String error;
  const AdvancedViewFailure(this.error);
}

final class AdvancedViewLoadSuccess extends AdvancedViewState {
  /// The span shown, and the rule that steps it.
  final Period period;

  /// The dates of [period].
  DateRange get range => period.range;

  /// The period that [transactions], [summary] and [analytics] belong to.
  /// It lags [period] from a period change until the new period's first
  /// snapshot, and it is null before the first snapshot.
  final Period? snapshotPeriod;

  /// Empty for no grouping: the view then lists [transactions] flat.
  final List<GroupingOption> groupingHierarchy;
  final TransactionFilter filter;
  final List<HierarchyNode> hierarchicalData;

  /// The range's transactions, newest first.
  final List<Transaction> transactions;
  final MonthlySummary summary;

  /// The charts' figures. Null until the first snapshot arrives.
  final SpendingAnalytics? analytics;

  const AdvancedViewLoadSuccess({
    required this.period,
    this.snapshotPeriod,
    required this.groupingHierarchy,
    this.filter = const TransactionFilter.empty(),
    required this.hierarchicalData,
    this.transactions = const [],
    required this.summary,
    this.analytics,
  });

  AdvancedViewLoadSuccess copyWith({
    Period? period,
    Period? snapshotPeriod,
    List<GroupingOption>? groupingHierarchy,
    TransactionFilter? filter,
    List<HierarchyNode>? hierarchicalData,
    List<Transaction>? transactions,
    MonthlySummary? summary,
    SpendingAnalytics? analytics,
  }) {
    return AdvancedViewLoadSuccess(
      period: period ?? this.period,
      snapshotPeriod: snapshotPeriod ?? this.snapshotPeriod,
      groupingHierarchy: groupingHierarchy ?? this.groupingHierarchy,
      filter: filter ?? this.filter,
      hierarchicalData: hierarchicalData ?? this.hierarchicalData,
      transactions: transactions ?? this.transactions,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
    );
  }
}
