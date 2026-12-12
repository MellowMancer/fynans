import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/period.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/filter_chips.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ui/widgets/period_bar.dart';
import 'package:fynans/ui/widgets/transaction_filter_sheet.dart';
import 'package:fynans/ui/theme/app_colors.dart';

/// The size of the net figure, the page's main number.
const _heroSize = 50.0;

/// The net figure's line height, as a multiple of its size.
const _heroLineHeight = 1.1;

/// How much of the row the ghost amount fills.
const _ghostWidthFactor = 0.6;

/// Net position, with the inflow/outflow split revealed on tap.
class TransactionTotals extends StatefulWidget {
  const TransactionTotals({
    super.key,
    required this.summary,
    this.initiallyExpanded = false,
    this.ghost = false,
  });

  final MonthlySummary summary;

  /// Shows a placeholder bar in place of the amount, and does not expand:
  /// for a period whose figures have not loaded.
  final bool ghost;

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
          onTap: widget.ghost
              ? null
              : () => setState(() => _expanded = !_expanded),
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
                    AnimatedSwitcher(
                      duration: AppDuration.fast,
                      // The ghost and the amount both start at the left.
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, if (current != null) current],
                      ),
                      child: widget.ghost
                          ? FractionallySizedBox(
                              widthFactor: _ghostWidthFactor,
                              alignment: Alignment.centerLeft,
                              child: Container(
                                key: const ValueKey('ghost-amount'),
                                height: _heroSize * _heroLineHeight,
                                decoration: BoxDecoration(
                                  color: context.colors.surfaceMuted,
                                  borderRadius: AppRadius.smAll,
                                ),
                              ),
                            )
                          : MoneyText(
                              net,
                              signed: true,
                              fit: true,
                              style: context.type.amount.copyWith(
                                fontSize: _heroSize,
                                fontWeight: FontWeight.w700,
                                height: _heroLineHeight,
                              ),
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
          child: _expanded && !widget.ghost
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Column(
                    children: [
                      const AppHairline(),
                      _figureRow(context, 'Income', widget.summary.totalIncome,
                          MoneyTone.positive),
                      const AppHairline(),
                      _figureRow(context, 'Spent', widget.summary.totalExpenses,
                          MoneyTone.neutral),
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

/// What the Expenses tab shows under its range card.
enum ExpensesView { list, charts }

/// The Expenses header: the period and its net (they swipe together), then
/// the grouping and the filter, then the list or the charts.
class AdvancedSummaryCard extends StatelessWidget {
  const AdvancedSummaryCard({
    super.key,
    required this.state,
    required this.onPeriodChanged,
    this.onPeriodDrag,
    required this.onEditHierarchy,
    required this.view,
    required this.onViewChanged,
  });

  final AdvancedViewLoadSuccess state;
  final ValueChanged<Period> onPeriodChanged;

  /// See [PeriodBar.onDrag].
  final ValueChanged<double>? onPeriodDrag;
  final void Function(BuildContext, AdvancedViewLoadSuccess) onEditHierarchy;
  final ExpensesView view;
  final ValueChanged<ExpensesView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        PeriodBar(
          period: state.period,
          onChanged: onPeriodChanged,
          onDrag: onPeriodDrag,
          ghost: TransactionTotals(summary: MonthlySummary.empty, ghost: true),
          // Until the new period's snapshot arrives, the figures are the old
          // period's, so the amount shows as a ghost.
          child: TransactionTotals(
            summary: state.summary,
            ghost: state.snapshotPeriod != state.period,
          ),
        ),
        AppSpacing.gapMd,
        const Divider(),
        AppSpacing.gapMd,
        AdvancedFilterControls(
          state: state,
          onEditHierarchy: onEditHierarchy,
        ),
        AppSpacing.gapMd,
        AppSegmented<ExpensesView>(
          value: view,
          onChanged: onViewChanged,
          segments: const [
            AppSegment(
              value: ExpensesView.list,
              label: 'List',
              icon: Icons.view_agenda_outlined,
            ),
            AppSegment(
              value: ExpensesView.charts,
              label: 'Charts',
              icon: Icons.donut_small_outlined,
            ),
          ],
        ),
        // The rule that closes the header.
        AppSpacing.gapMd,
        const Divider(),
      ],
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
        // The filter button sits on the grouping row, at the right.
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: state.groupingHierarchy.isEmpty
                      ? 'None'
                      : state.groupingHierarchy
                          .map((e) => e.displayName)
                          .join('  ›  '),
                  icon: Icons.account_tree_outlined,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onPressed: () => onEditHierarchy(context, state),
                ),
              ),
            ),
            AppSpacing.hGapSm,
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
        // The applied filters, as removable chips. Nothing when there are
        // none.
        if (!filter.isEmpty) ...[
          AppSpacing.gapMd,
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
