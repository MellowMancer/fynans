import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/ui/screens/add_transaction_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/spending_charts.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';
import 'package:fynans/ui/widgets/transaction_summary.dart';

/// The Expenses tab: a range card, then the range's transactions (flat or
/// grouped) or its charts.
class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

/// How far a drag on the period moves the card, as a share of a page, when
/// the old rows have faded out.
const double _kDragFadeShare = 0.5;

/// How long a new period's rows take to come in, the stagger included.
const Duration _kRowsEntrance = Duration(milliseconds: 450);

class _TransactionsListScreenState extends State<TransactionsListScreen>
    with TickerProviderStateMixin {
  ExpensesView _view = ExpensesView.list;

  /// Brings a new period's rows in: it runs from 0 to 1 when they arrive.
  late final AnimationController _arrival =
      AnimationController(vsync: this, duration: _kRowsEntrance, value: 1);

  /// Takes the old period's rows out: it runs from 1 to 0 after a period
  /// change.
  late final AnimationController _exit = AnimationController(
      vsync: this, duration: AppDuration.normal, value: 1)
    ..addStatusListener(_onExitStatus);

  late final RowMotion _motion = (arrival: _arrival, exit: _exit);

  /// The snapshot whose rows the list shows. While the old rows leave, it is
  /// still the old period's, though the header shows the new one.
  AdvancedViewLoadSuccess? _shown;

  /// A new period's snapshot that waits for the old rows to leave.
  AdvancedViewLoadSuccess? _waiting;

  @override
  void dispose() {
    _arrival.dispose();
    _exit.dispose();
    super.dispose();
  }

  /// After a period change, the old period's rows leave. The new period's
  /// rows come in when they arrive, but not before the old ones are gone.
  /// Other updates (a filter, a grouping, a new transaction) change the rows
  /// in place.
  void _onState(BuildContext context, AdvancedViewState state) {
    if (state is! AdvancedViewLoadSuccess) return;
    if (state.snapshotPeriod != state.period) {
      _waiting = null;
      // From rest (the ‹ › buttons), the rows start to leave gently. After a
      // drag, they keep the finger's pace and slow to a stop.
      _exit.animateBack(0,
          curve: _exit.isCompleted ? Curves.easeInCubic : Curves.easeOutCubic);
    } else if (_exit.isAnimating) {
      _waiting = state;
    } else if (_exit.isDismissed) {
      _bringIn(state);
    } else {
      _shown = state;
    }
  }

  /// Fades the rows with a drag on the period, so they follow the finger:
  /// out as the card leaves, back in if it springs back. Only the current
  /// period's rows follow it; after a turn, they leave on their own.
  void _onPeriodDrag(double share) {
    final state = context.read<AdvancedViewBloc>().state;
    if (state is! AdvancedViewLoadSuccess ||
        state.snapshotPeriod != state.period ||
        _waiting != null ||
        _exit.isAnimating) {
      return;
    }
    _exit.value = 1 - (share / _kDragFadeShare).clamp(0.0, 1.0);
  }

  /// Once the old rows are gone, brings in the rows that waited for them.
  void _onExitStatus(AnimationStatus status) {
    final waiting = _waiting;
    if (!status.isDismissed || waiting == null) return;
    _waiting = null;
    setState(() => _bringIn(waiting));
  }

  /// Shows [state]'s rows, and runs them in from the top.
  void _bringIn(AdvancedViewLoadSuccess state) {
    _shown = state;
    _exit.value = 1;
    _arrival.forward(from: 0);
  }

  Future<void> _editHierarchy(
    BuildContext context,
    AdvancedViewLoadSuccess state,
  ) async {
    final newHierarchy = await showDialog<List<GroupingOption>>(
      context: context,
      builder: (_) => _HierarchyEditorDialog(
        initialHierarchy: state.groupingHierarchy,
      ),
    );

    // An empty hierarchy is valid: it means no grouping.
    if (!context.mounted || newHierarchy == null) return;
    context.read<AdvancedViewBloc>().add(
          AdvancedViewHierarchyChanged(newHierarchy),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        // No hero: MainScreen keeps every tab alive, so a shared tag clashes.
        heroTag: null,
        // No refresh on return: the bloc holds a live repository
        // subscription, so the save already pushes a new snapshot.
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
        ),
        tooltip: 'Add transaction',
        child: const Icon(Icons.add_rounded),
      ),
      body: BlocConsumer<AdvancedViewBloc, AdvancedViewState>(
        listener: _onState,
        // Once a snapshot is on screen, a refetch keeps the page up until
        // the new one arrives, instead of a spinner. The analytics are null
        // only before the first snapshot.
        buildWhen: (previous, current) => !(current is AdvancedViewLoading &&
            previous is AdvancedViewLoadSuccess &&
            previous.analytics != null),
        builder: (context, state) {
          if (state is AdvancedViewFailure) {
            return AppErrorView(
              title: 'Could not load transactions',
              message: state.error,
              onRetry: () => context
                  .read<AdvancedViewBloc>()
                  .add(AdvancedViewDataFetched()),
            );
          }
          if (state is! AdvancedViewLoadSuccess) return const AppLoading();

          // The header rides inside the list so it scrolls away with the
          // content instead of being pinned to the top.
          final rows = _shown ?? state;
          final header = AdvancedSummaryCard(
            state: state,
            onEditHierarchy: _editHierarchy,
            onPeriodChanged: (period) => context
                .read<AdvancedViewBloc>()
                .add(AdvancedViewPeriodChanged(period)),
            onPeriodDrag: _onPeriodDrag,
            view: _view,
            onViewChanged: (view) => setState(() => _view = view),
          );
          return _view == ExpensesView.charts
              ? ListView(
                  padding: AppSpacing.pageInsets,
                  children: [
                    Padding(padding: AppSpacing.headerGapInsets, child: header),
                    StaggeredEntrance(
                      motion: _motion,
                      index: 0,
                      child: SpendingCharts(analytics: rows.analytics),
                    ),
                  ],
                )
              : rows.groupingHierarchy.isEmpty
                  ? FlatTransactionList(
                      transactions: rows.transactions,
                      header: header,
                      motion: _motion,
                    )
                  : HierarchicalTransactionList(
                      nodes: rows.hierarchicalData,
                      header: header,
                      motion: _motion,
                    );
        },
      ),
    );
  }
}

/// Reorderable editor for the grouping hierarchy.
class _HierarchyEditorDialog extends StatefulWidget {
  const _HierarchyEditorDialog({required this.initialHierarchy});

  final List<GroupingOption> initialHierarchy;

  @override
  State<_HierarchyEditorDialog> createState() => _HierarchyEditorDialogState();
}

class _HierarchyEditorDialogState extends State<_HierarchyEditorDialog> {
  late final List<GroupingOption> _hierarchy = List.of(
    widget.initialHierarchy,
  );

  List<GroupingOption> get _unused =>
      GroupingOption.values.where((o) => !_hierarchy.contains(o)).toList();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Group transactions by'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionLabel(
                _hierarchy.isEmpty ? 'No grouping' : 'Drag to reorder'),
            AppSpacing.gapSm,
            Flexible(
              child: ReorderableListView(
                shrinkWrap: true,
                buildDefaultDragHandles: false,
                // onReorderItem hands back an index already adjusted for the
                // removed item, so no manual off-by-one fixup is needed.
                onReorderItem: (oldIndex, newIndex) {
                  setState(() {
                    _hierarchy.insert(newIndex, _hierarchy.removeAt(oldIndex));
                  });
                },
                children: [
                  for (var i = 0; i < _hierarchy.length; i++)
                    Padding(
                      key: ValueKey(_hierarchy[i]),
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Row(
                        children: [
                          ReorderableDragStartListener(
                            index: i,
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              size: AppIconSize.md,
                              color: context.colors.inkFaint,
                            ),
                          ),
                          AppSpacing.hGapSm,
                          MonoText.small('${i + 1}'),
                          AppSpacing.hGapSm,
                          Expanded(
                            child: Text(
                              _hierarchy[i].displayName,
                              style: context.type.bodyStrong,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                size: AppIconSize.sm),
                            onPressed: () =>
                                setState(() => _hierarchy.removeAt(i)),
                            tooltip: 'Remove level',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_unused.isNotEmpty) ...[
              AppSpacing.gapMd,
              const AppSectionLabel('Add a level'),
              AppSpacing.gapSm,
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final option in _unused)
                    AppPill(
                      option.displayName,
                      icon: Icons.add_rounded,
                      tone: AppPillTone.outline,
                      onTap: () => setState(() => _hierarchy.add(option)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.sm,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          label: 'Apply',
          variant: AppButtonVariant.dark,
          size: AppButtonSize.sm,
          onPressed: () => Navigator.pop(context, _hierarchy),
        ),
      ],
    );
  }
}
