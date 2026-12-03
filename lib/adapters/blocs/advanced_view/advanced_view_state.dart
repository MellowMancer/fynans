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
  final DateRange range;

  /// Which quick-span chip produced [range]; [DateRangePreset.custom] when the
  /// user picked their own dates.
  final DateRangePreset preset;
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
    required this.range,
    required this.preset,
    required this.groupingHierarchy,
    this.filter = const TransactionFilter.empty(),
    required this.hierarchicalData,
    this.transactions = const [],
    required this.summary,
    this.analytics,
  });

  AdvancedViewLoadSuccess copyWith({
    DateRange? range,
    DateRangePreset? preset,
    List<GroupingOption>? groupingHierarchy,
    TransactionFilter? filter,
    List<HierarchyNode>? hierarchicalData,
    List<Transaction>? transactions,
    MonthlySummary? summary,
    SpendingAnalytics? analytics,
  }) {
    return AdvancedViewLoadSuccess(
      range: range ?? this.range,
      preset: preset ?? this.preset,
      groupingHierarchy: groupingHierarchy ?? this.groupingHierarchy,
      filter: filter ?? this.filter,
      hierarchicalData: hierarchicalData ?? this.hierarchicalData,
      transactions: transactions ?? this.transactions,
      summary: summary ?? this.summary,
      analytics: analytics ?? this.analytics,
    );
  }
}
