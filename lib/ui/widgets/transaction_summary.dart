import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/advanced_view/advanced_view_bloc.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/monthly_summary.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/filter_chips.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/tag_helper.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ui/widgets/date_range_selector.dart';
import 'package:fynans/ui/widgets/transaction_filter_sheet.dart';
import 'package:fynans/use_cases/date_range_presets.dart';
import 'package:fynans/ui/theme/app_colors.dart';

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
