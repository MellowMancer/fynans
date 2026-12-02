import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/adapters/blocs/transaction/transaction_cubit.dart';
import 'package:fynans/adapters/blocs/transaction/transaction_state.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/filter_chips.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/tag_helper.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ui/widgets/date_range_selector.dart';
import 'package:fynans/ui/widgets/transaction_filter_sheet.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';
import 'package:fynans/use_cases/date_range_presets.dart';


/// The size of the net figure, the page's main number.
const _heroSize = 50.0;

/// Net position, with the inflow/outflow split revealed on tap.
class TransactionTotals extends StatefulWidget {
  const TransactionTotals({
    super.key,
    required this.summary,
    this.initiallyExpanded = false,
  });

  final MonthlySummary summary;

  /// Start with the split already showing.
  final bool initiallyExpanded;

  @override
  State<TransactionTotals> createState() => _TransactionTotalsState();
}

class _TransactionTotalsState extends State<TransactionTotals> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final net = widget.summary.total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: AppRadius.smAll,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppSectionLabel('Net for this period'),
                    AppSpacing.gapXs,
                    MoneyText(
                      net,
                      signed: true,
                      fit: true,
                      style: context.type.amount.copyWith(
                        fontSize: _heroSize,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: AppDuration.fast,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: AppIconSize.lg,
                  color: context.colors.inkFaint,
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: AppDuration.normal,
          curve: Curves.fastOutSlowIn,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Column(
                    children: [
                      const AppHairline(),
                      _figureRow(context, 'Income', widget.summary.totalIncome,
                          MoneyTone.positive),
                      const AppHairline(),
                      _figureRow(context, 'Spent',
                          widget.summary.totalExpenses, MoneyTone.neutral),
                      const AppHairline(),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }

  /// A label at the left and its amount at the right.
  Widget _figureRow(
          BuildContext context, String label, double amount, MoneyTone tone) =>
      Row(
        children: [
          Expanded(child: AppSectionLabel(label)),
          MoneyText(amount, tone: tone, style: context.type.amountSmall),
        ],
      );
}

/// Advanced header: pick a span with preset chips, then group and filter it.
class AdvancedSummaryCard extends StatelessWidget {
  const AdvancedSummaryCard({
    super.key,
    required this.state,
    required this.onRangeChanged,
    required this.onEditHierarchy,
  });

  final AdvancedViewLoadSuccess state;
  final void Function(DateRange range, DateRangePreset preset) onRangeChanged;
  final void Function(BuildContext, AdvancedViewLoadSuccess) onEditHierarchy;

  @override
  Widget build(BuildContext context) {
    return AppScreenHeader(
      label: 'Statement Period',
      title: Fmt.range(state.range),
      // The quick spans live behind this button, on the same row as the range
      // they set, instead of taking a whole chip row in the card.
      trailing: AppIconButton(
        icon: Icons.calendar_today_outlined,
        tooltip: 'Change date range',
        selected: state.preset.isCustom,
        onPressed: () => showDateRangeSheet(
          context: context,
          selected: state.preset,
          currentRange: state.range,
          onChanged: onRangeChanged,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TransactionTotals(summary: state.summary),
          AppSpacing.gapMd,
          const Divider(),
          AppSpacing.gapMd,
          AdvancedFilterControls(
            state: state,
            onEditHierarchy: onEditHierarchy,
          ),
        ],
      ),
    );
  }
}

/// The statement-period row: the month and its picker.
class StatementPeriodRow extends StatelessWidget {
  const StatementPeriodRow({
    super.key,
    required this.month,
    required this.onSelectMonth,
  });

  final DateTime month;
  final VoidCallback onSelectMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppSectionLabel('Statement period'),
              AppSpacing.gapXxs,
              Text(Fmt.monthYear(month), style: context.type.h2),
            ],
          ),
        ),
        AppSpacing.hGapSm,
        AppIconButton(
          icon: Icons.calendar_today_outlined,
          tooltip: 'Change month',
          onPressed: onSelectMonth,
        ),
      ],
    );
  }
}

/// The selected month's figures: net (with the tap-revealed split) and top
/// spending.
class SummaryBody extends StatelessWidget {
  const SummaryBody({super.key, required this.summary});

  /// Null while the month's figures are still loading.
  final MonthlySummary? summary;

  @override
  Widget build(BuildContext context) {
    final summary = this.summary;
    if (summary == null) {
      return const SizedBox(height: 120, child: AppLoading());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TransactionTotals(summary: summary),
        AppSpacing.gapMd,
        const Divider(),
        AppSpacing.gapMd,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TopSpendingList(
                label: 'Top tags',
                spending: summary.topTags,
              ),
            ),
            AppSpacing.hGapLg,
            Expanded(
              child: TopSpendingList(
                label: 'Top groups',
                spending: summary.topGroups,
                showSwatch: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Grouping control plus a single filter entry point, with whatever is
/// currently applied shown as removable chips.
class AdvancedFilterControls extends StatelessWidget {
  const AdvancedFilterControls({
    super.key,
    required this.state,
    required this.onEditHierarchy,
  });

  final AdvancedViewLoadSuccess state;
  final void Function(BuildContext, AdvancedViewLoadSuccess) onEditHierarchy;

  @override
  Widget build(BuildContext context) {
    final filter = state.filter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppSectionLabel('Grouped by'),
        AppSpacing.gapSm,
        AppButton(
          label: state.groupingHierarchy.map((e) => e.displayName).join('  ›  '),
          icon: Icons.account_tree_outlined,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.sm,
          onPressed: () => onEditHierarchy(context, state),
        ),
        AppSpacing.gapMd,
        Row(
          children: [
            Expanded(
              child: AppSectionLabel(
                filter.isEmpty
                    ? 'Filters'
                    : 'Filters · ${filter.activeCount} active',
              ),
            ),
            AppButton(
              label: 'Filter',
              icon: Icons.tune_rounded,
              variant: filter.isEmpty
                  ? AppButtonVariant.secondary
                  : AppButtonVariant.accent,
              size: AppButtonSize.sm,
              onPressed: () => _openFilterSheet(context),
            ),
          ],
        ),
        AppSpacing.gapSm,
        if (filter.isEmpty)
          MonoText.small('No filters applied')
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final chip in describeFilter(filter))
                AppPill(
                  chip.label,
                  icon: chip.icon,
                  tone: AppPillTone.accent,
                  onRemove: () => _apply(context, chip.clear(filter)),
                ),
            ],
          ),
      ],
    );
  }

  void _apply(BuildContext context, TransactionFilter filter) =>
      context.read<AdvancedViewBloc>().add(AdvancedViewFilterChanged(filter));

  Future<void> _openFilterSheet(BuildContext context) async {
    final repository = context.read<TransactionRepository>();
    final bloc = context.read<AdvancedViewBloc>();

    // Three independent scans of the box; run them together rather than
    // paying for each in turn before the sheet can open.
    final (groups, tags, parties) = await (
      repository.getAllGroups(),
      repository.getAllUniqueTags(),
      repository.getAllParties(),
    ).wait;

    final options = FilterOptions(
      groups: groups..sort(),
      tags: tags..sort(),
      parties: parties..sort(),
    );
    if (!context.mounted) return;

    final updated = await TransactionFilterSheet.show(
      context: context,
      filter: state.filter,
      options: options,
    );
    if (updated == null) return;
    bloc.add(AdvancedViewFilterChanged(updated));
  }
}

/// "Top tags" / "Top groups" breakdown.
class TopSpendingList extends StatelessWidget {
  const TopSpendingList({
    super.key,
    required this.label,
    required this.spending,
    this.showSwatch = true,
  });

  final String label;
  final Map<String, double> spending;

  /// Draw a per-tag colour dot before each row.
  final bool showSwatch;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionLabel(label),
        AppSpacing.gapXs,
        if (spending.isEmpty)
          const MonoText.small('Nothing yet')
        else
          for (final entry in spending.entries) ...[
            const AppHairline(),
            AppAmountRow(
              label: Fmt.capitalize(entry.key),
              amount: entry.value,
              leading:
                  showSwatch ? AppSwatch(context.tagColor(entry.key)) : null,
            ),
          ],
      ],
    );
  }
}

/// Flat, date-ordered list for the simple view.
class SimpleTransactionListView extends StatelessWidget {
  const SimpleTransactionListView({
    super.key,
    required this.currentMonth,
    this.header,
  });

  final DateTime currentMonth;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list(context));

  /// Gives an item the left gutter that the list leaves out for the rows.
  static Widget _inGutter(Widget child) => Padding(
        padding: const EdgeInsets.only(left: AppSpacing.gutter),
        child: child,
      );

  Widget _list(BuildContext context) {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        final transactions =
            state is TransactionLoadSuccess ? state.transactions : null;
        final failure = state is TransactionLoadFailure ? state.error : null;
        final leading = header == null ? 0 : 1;

        // One body slot is used for the loading/empty placeholder so the header
        // stays on screen while the month reloads.
        final bodyCount =
            transactions == null || transactions.isEmpty ? 1 : transactions.length;

        return ListView.builder(
          // No left padding: a transaction row reaches the screen edge, so
          // that its card can slide off the screen. Every other item keeps
          // the gutter through _inGutter.
          padding: AppSpacing.pageInsets.copyWith(left: 0),
          itemCount: leading + bodyCount,
          itemBuilder: (context, index) {
            if (header != null && index == 0) {
              return _inGutter(Padding(
                padding: AppSpacing.headerGapInsets,
                child: header,
              ));
            }

            if (failure != null) {
              // Rendered as a body row, not in place of the whole list, so the
              // month pager above stays mounted and can retrigger a fetch.
              return _inGutter(Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxl),
                child: AppErrorView(
                  title: 'Could not load transactions',
                  message: failure,
                  onRetry: () => context
                      .read<TransactionCubit>()
                      .fetchTransactionsForMonth(currentMonth),
                ),
              ));
            }
            if (transactions == null) {
              return _inGutter(const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxxl),
                child: AppLoading(),
              ));
            }
            if (transactions.isEmpty) {
              return _inGutter(const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxl),
                child: AppEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions this month',
                  message:
                      'Imported bank SMS and anything you add will appear here.',
                ),
              ));
            }

            return TransactionSwipeRow(
                transaction: transactions[index - leading]);
          },
        );
      },
    );
  }
}

/// Grouped tree for the advanced view.
class HierarchicalTransactionList extends StatelessWidget {
  const HierarchicalTransactionList({
    super.key,
    required this.nodes,
    required this.summary,
    this.header,
  });

  final List<HierarchyNode> nodes;
  final MonthlySummary summary;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list(context));

  Widget _list(BuildContext context) {
    final leading = header == null ? 0 : 1;

    return ListView.builder(
      padding: AppSpacing.pageInsets,
      itemCount: leading + (nodes.isEmpty ? 1 : nodes.length),
      itemBuilder: (context, index) {
        if (header != null && index == 0) {
          return Padding(
            padding: AppSpacing.headerGapInsets,
            child: header,
          );
        }
        if (nodes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxxl),
            child: AppEmptyState(
              icon: Icons.filter_alt_outlined,
              title: 'Nothing matches these filters',
              message: 'Try clearing a filter or picking another range.',
            ),
          );
        }
        return HierarchyNodeTile(node: nodes[index - leading]);
      },
    );
  }
}

/// The size of a group's name in the advanced view.
const _groupTitleSize = 13.0;

/// One node of the grouping tree; recurses for its children.
class HierarchyNodeTile extends StatefulWidget {
  const HierarchyNodeTile({super.key, required this.node});

  final HierarchyNode node;

  @override
  State<HierarchyNodeTile> createState() => _HierarchyNodeTileState();
}

class _HierarchyNodeTileState extends State<HierarchyNodeTile> {
  /// Drives the [-] / [+] marker. A group with one child starts open.
  late bool _expanded = widget.node.children.length == 1;

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final isLeaf = node.children.isEmpty;
    final total = node.summary.total;
    final colors = context.colors;
    // A closed group ends in a hairline, like a row of figures. An open group
    // has its guide line instead.
    final rule = Border(
      bottom: BorderSide(color: colors.border, width: AppHairline.thickness),
    );

    return Theme(
      // Strip the default expansion divider lines.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: _expanded,
        onExpansionChanged: (open) => setState(() => _expanded = open),
        // A text marker for now, in place of the chevron.
        leading: Text(
          _expanded ? '[-]' : '[+]',
          style: context.type.label
              .copyWith(color: colors.ink, fontWeight: FontWeight.w700),
        ),
        showTrailingIcon: false,
        tilePadding: EdgeInsets.zero,
        collapsedShape: rule,
        shape: const Border(),
        // A section label, like the reference's "QUESTIONS": the name in
        // bold spaced capitals, the count beside it, the total at the right.
        title: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      node.name.toUpperCase(),
                      style: context.type.label.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: _groupTitleSize,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Text('${node.transactionCount}',
                      style: context.type.label),
                ],
              ),
            ),
            AppSpacing.hGapSm,
            MoneyText(
              total,
              tone: total > 0 ? MoneyTone.positive : MoneyTone.neutral,
              style: context.type.amountSmall
                  .copyWith(fontWeight: FontWeight.w700),
              signed: true,
            ),
          ],
        ),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                // Ink, like the cards' text, so the line reads as structure.
                left: BorderSide(color: colors.ink, width: 2),
              ),
            ),
            child: Padding(
              // Each card keeps a row gap below it, so the guide line runs
              // past the last card. The same gap above keeps it even.
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                top: isLeaf ? AppSpacing.rowGap : 0,
              ),
              child: Column(
                children: isLeaf
                    ? [
                        for (final t in node.transactions)
                          // No overhang: the card is cut off at the guide
                          // line when it slides.
                          TransactionSwipeRow(transaction: t, overhang: 0),
                      ]
                    : [
                        for (final child in node.children)
                          HierarchyNodeTile(node: child),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
