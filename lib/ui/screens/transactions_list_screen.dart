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

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  ExpensesView _view = ExpensesView.list;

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
      body: BlocBuilder<AdvancedViewBloc, AdvancedViewState>(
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
          final header = AdvancedSummaryCard(
            state: state,
            onEditHierarchy: _editHierarchy,
            onPeriodChanged: (period) => context
                .read<AdvancedViewBloc>()
                .add(AdvancedViewPeriodChanged(period)),
            view: _view,
            onViewChanged: (view) => setState(() => _view = view),
          );
          if (_view == ExpensesView.charts) {
            return ListView(
              padding: AppSpacing.pageInsets,
              children: [
                Padding(padding: AppSpacing.headerGapInsets, child: header),
                SpendingCharts(analytics: state.analytics),
              ],
            );
          }
          return state.groupingHierarchy.isEmpty
              ? FlatTransactionList(
                  transactions: state.transactions, header: header)
              : HierarchicalTransactionList(
                  nodes: state.hierarchicalData, header: header);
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
