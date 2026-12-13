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
import 'package:fynans/use_cases/spending_pace.dart';

/// The size of the spent figure, the page's main number: about 1.4 times a
/// transaction card's amount, so that it leads without crowding the list.
const _heroSize = 40.0;

/// The spent figure's line height, as a multiple of its size.
const _heroLineHeight = 1.1;

/// The figures under the spent amount show whole rupees, so that all of
/// them fit at one size; the spent amount keeps the paise.
const _tileDecimals = 0;

/// How much of the row the ghost amount fills.
const _ghostWidthFactor = 0.6;

/// The money spent in the period, large, then a segmented rule with the
/// money in, the net and the daily pace.
class TransactionTotals extends StatelessWidget {
  const TransactionTotals({
    super.key,
    required this.summary,
    this.pace,
    this.ghost = false,
  });

  final MonthlySummary summary;

  /// The daily pace; null for a period that has not started.
  final SpendingPace? pace;

  /// Shows a placeholder bar in place of the amount, and hides the rest:
  /// for a period whose figures have not loaded.
  final bool ghost;

  @override
  Widget build(BuildContext context) {
    final pace = this.pace;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AppSectionLabel('Spent'),
        AppSpacing.gapXs,
        AnimatedSwitcher(
          duration: AppDuration.fast,
          // The ghost and the amount both start at the left.
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.centerLeft,
            children: [...previous, if (current != null) current],
          ),
          child: ghost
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
                  summary.totalExpenses,
                  fit: true,
                  style: context.type.amount.copyWith(
                    fontSize: _heroSize,
                    fontWeight: FontWeight.w700,
                    height: _heroLineHeight,
                  ),
                ),
        ),
        AppSpacing.gapMd,
        // Invisible, not removed, while the figures load: the header keeps
        // its height, so nothing under it moves when they arrive.
        AnimatedOpacity(
          opacity: ghost ? 0 : 1,
          duration: AppDuration.fast,
          // One rule broken into a segment per figure: the place, the icon
          // and the segment's colour say what a figure is before its label.
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Stat(
                  label: 'Inflow',
                  icon: Icons.south_west_rounded,
                  amount: summary.totalIncome,
                  tone: MoneyTone.positive,
                ),
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: _Stat(
                  label: 'Net',
                  icon: Icons.balance_rounded,
                  amount: summary.total,
                  signed: true,
                  // Mango when more came in than went out, red when less.
                  tone: switch (summary.total) {
                    > 0 => MoneyTone.accent,
                    < 0 => MoneyTone.negative,
                    _ => MoneyTone.neutral,
                  },
                ),
              ),
              if (pace != null) ...[
                AppSpacing.hGapMd,
                Expanded(
                  child: _Stat(
                    label: 'Per day',
                    icon: Icons.speed_rounded,
                    amount: pace.perDay,
                    caption: switch (pace.daysLeft) {
                      final days? => _daysLeftText(days),
                      null => null,
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static String _daysLeftText(int days) => switch (days) {
        0 => 'last day',
        1 => '1 day left',
        _ => '$days days left',
      };
}

/// One figure under the spent amount: its segment of the rule, its label,
/// the figure in whole rupees and an optional caption.
class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.icon,
    required this.amount,
    this.tone = MoneyTone.neutral,
    this.signed = false,
    this.caption,
  });

  final String label;
  final IconData icon;
  final double amount;
  final MoneyTone tone;
  final bool signed;
  final String? caption;

  /// The thickness of the rule's segment.
  static const _segment = 2.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final caption = this.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: _segment,
          decoration: BoxDecoration(
            // A toned figure gives its segment its colour; the rest are plain.
            color: tone == MoneyTone.neutral
                ? colors.borderStrong
                : tone.colorIn(colors),
            borderRadius: AppRadius.pillAll,
          ),
        ),
        AppSpacing.gapSm,
        AppSectionLabel(label, icon: icon),
        AppSpacing.gapXxs,
        MoneyText(
          amount,
          tone: tone,
          signed: signed,
          decimals: _tileDecimals,
          fit: true,
        ),
        if (caption != null) Text(caption, style: context.type.label),
      ],
    );
  }
}

/// What the Expenses tab shows under its range card.
enum ExpensesView { list, charts }

/// The Expenses header: the period and its figures (they swipe together),
/// then one row with the grouping, the filter and the List / Charts switch.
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
            pace: switch (state.snapshotPeriod) {
              final shown? => spendingPace(
                  shown.range, state.summary.totalExpenses, DateTime.now()),
              null => null,
            },
            ghost: state.snapshotPeriod != state.period,
          ),
        ),
        AppSpacing.gapMd,
        const Divider(),
        AppSpacing.gapMd,
        AdvancedFilterControls(
          state: state,
          onEditHierarchy: onEditHierarchy,
          trailing: AppSegmented<ExpensesView>(
            value: view,
            onChanged: onViewChanged,
            iconsOnly: true,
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

/// Grouping control plus a single filter entry point on one row, with
/// [trailing] at its end, and whatever is applied shown as removable chips.
class AdvancedFilterControls extends StatelessWidget {
  const AdvancedFilterControls({
    super.key,
    required this.state,
    required this.onEditHierarchy,
    this.trailing,
  });

  final AdvancedViewLoadSuccess state;
  final void Function(BuildContext, AdvancedViewLoadSuccess) onEditHierarchy;

  /// A control at the row's end, after the filter.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final filter = state.filter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: state.groupingHierarchy.isEmpty
                      ? 'Group'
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
            if (trailing != null) ...[AppSpacing.hGapSm, trailing!],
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
