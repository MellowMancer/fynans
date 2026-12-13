import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fynans/entities/grouping_option.dart';
import 'package:fynans/entities/spending_analytics.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/analyse_spending.dart';
import 'package:fynans/use_cases/build_transaction_hierarchy.dart';

/// About this many buckets get an axis label on the bar chart.
const int _kAxisLabels = 6;
const double _kChartHeight = 190;
const double _kPieDiameter = 148;

/// The pie's ring: its thickness and the hole inside it.
const double _kPieRing = 26;
const double _kPieHole = 42;

/// How far the last part's mango blends into the card's fill, so that it
/// stays visible.
const double _kRampFade = 0.65;

/// A bar takes this share of its slot; the rest is the gap.
const double _kBarShare = 0.6;
const double _kMinBarWidth = 2;
const double _kMaxBarWidth = 14;

/// Axis with no labels — used for three of the bar chart's four sides.
const AxisTitles _hiddenAxis =
    AxisTitles(sideTitles: SideTitles(showTitles: false));

/// The Expenses tab's Charts view: spending over time, stacked by category,
/// and spending by category, in black cards with yellow as the accent. The
/// grouping sets the time unit and the category.
class SpendingCharts extends StatelessWidget {
  const SpendingCharts({super.key, required this.analytics});

  /// Null until the first snapshot arrives.
  final SpendingAnalytics? analytics;

  @override
  Widget build(BuildContext context) {
    final analytics = this.analytics;
    if (analytics == null ||
        (analytics.totalSpending == 0 && analytics.totalIncome == 0)) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xxxl),
        child: AppEmptyState(
          icon: Icons.insights_outlined,
          title: 'Nothing to chart',
          message: 'Pick another range or clear a filter.',
        ),
      );
    }

    // One colour per slice, shared by the pie and the stacked bars.
    final sliceColors =
        _ramp(context, [for (final s in analytics.slices) s.label]);

    return AppCardScope(
      tone: AppCardTone.ink,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SpendingOverTimeCard(
            analytics: analytics,
            // A split by category matches the pie; a split by time has a
            // colour for each unit, in time order.
            colors: analytics.stackLevel?.isChronological ?? false
                ? _ramp(context, analytics.stackLabels)
                : sliceColors,
          ),
          AppSpacing.gapCard,
          _SpendingByCategoryCard(analytics: analytics, colors: sliceColors),
        ],
      ),
    );
  }
}

/// The theme's colours for chart parts, in [labels] order: mango for the
/// first, then mango blended more and more into the card's fill. "Others"
/// and "Uncategorized" are grey.
Map<String, Color> _ramp(BuildContext context, List<String> labels) {
  final colors = context.colors;
  final fill = AppCard.inkFillOf(context);
  final ranked = [
    for (final l in labels)
      if (l != kOthersSliceLabel && l != kUncategorizedBucket) l,
  ];
  final steps = math.max(ranked.length - 1, 1);
  return {
    for (final l in labels)
      l: ranked.contains(l)
          ? Color.lerp(
              colors.highlight, fill, _kRampFade * ranked.indexOf(l) / steps)!
          : colors.inkMuted,
  };
}

/// [label] as the legend shows it: tags and groups are stored in lower case,
/// and party names keep their own case.
String _sliceName(SpendingAnalytics analytics, String label) =>
    analytics.categoryLevel == GroupingOption.people
        ? label
        : Fmt.capitalize(label);

class _SpendingOverTimeCard extends StatelessWidget {
  const _SpendingOverTimeCard({required this.analytics, required this.colors});

  final SpendingAnalytics analytics;
  final Map<String, Color> colors;

  /// The axis label of a bucket.
  String _axisLabel(DateTime start) => switch (analytics.timeLevel) {
        GroupingOption.month => Fmt.month(start),
        GroupingOption.week => Fmt.dayMonth(start),
        _ => '${start.day}',
      };

  /// The tooltip heading of a bucket.
  String _tooltipLabel(DateTime start) => switch (analytics.timeLevel) {
        GroupingOption.month => Fmt.monthYear(start),
        GroupingOption.week => 'Week of ${Fmt.dayMonth(start)}',
        _ => Fmt.dayMonth(start),
      };

  /// One bar: plain, or its parts stacked in [SpendingAnalytics.stackLabels]
  /// order.
  BarChartRodData _rod(
      BuildContext context, SpendingBucket bucket, double width) {
    final parts = <BarChartRodStackItem>[];
    var top = 0.0;
    for (final label in analytics.stackLabels) {
      final amount = bucket.bySlice[label] ?? 0;
      // A refund can take a part below zero in one bucket; it draws nothing.
      if (amount <= 0) continue;
      parts.add(BarChartRodStackItem(top, top + amount, colors[label]!));
      top += amount;
    }
    final split = analytics.stackLevel != null;
    return BarChartRodData(
      toY: split ? top : bucket.amount,
      rodStackItems: parts,
      // Mango, like the first part of a split bar.
      color: split ? Colors.transparent : context.colors.highlight,
      width: width,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buckets = analytics.spendingOverTime;
    final labelEvery = (buckets.length / _kAxisLabels).ceil();

    return AppCard(
      label: [
        'Outflow by ${analytics.timeLevel.displayName.toLowerCase()}',
        if (analytics.stackLevel case final stack?)
          'split by ${stack.displayName.toLowerCase()}',
      ].join(' · '),
      title: 'Spending over time',
      // A Builder, so that the chart takes the card's colours, not the page's.
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: _kChartHeight,
              child: LayoutBuilder(builder: (context, constraints) {
                final barWidth =
                    (constraints.maxWidth / buckets.length * _kBarShare)
                        .clamp(_kMinBarWidth, _kMaxBarWidth);
                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    barGroups: [
                      for (final (i, bucket) in buckets.indexed)
                        BarChartGroupData(
                            x: i, barRods: [_rod(context, bucket, barWidth)]),
                    ],
                    titlesData: FlTitlesData(
                      topTitles: _hiddenAxis,
                      rightTitles: _hiddenAxis,
                      leftTitles: _hiddenAxis,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            // Evenly spaced labels only: a label at the last
                            // bar would crowd the one before it.
                            if (i % labelEvery != 0) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              space: AppSpacing.xs,
                              // Keeps the first and the last label inside the card.
                              fitInside:
                                  SideTitleFitInsideData.fromTitleMeta(meta),
                              child:
                                  MonoText.small(_axisLabel(buckets[i].start)),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    gridData:
                        const FlGridData(show: true, drawVerticalLine: false),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) => context.colors.ink,
                        // TextSpan can't go through MonoText, so the
                        // mono-is-upper-case rule is applied to the string here.
                        getTooltipItem: (group, _, __, ___) {
                          final bucket = buckets[group.x];
                          return BarTooltipItem(
                            '${_tooltipLabel(bucket.start).toUpperCase()}\n',
                            context.type.monoSmall
                                .copyWith(color: context.colors.onAccent),
                            children: [
                              TextSpan(
                                // The bucket's spending, each transaction once.
                                text: Fmt.money(bucket.amount),
                                style: context.type.amountSmall.copyWith(
                                  color: context.colors.onAccent,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                );
              }),
            ),
            // A split by time has no pie to explain its colours.
            if (analytics.stackLevel?.isChronological ?? false) ...[
              AppSpacing.gapSm,
              Wrap(
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final label in analytics.stackLabels)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSwatch(colors[label]!),
                        AppSpacing.hGapXs,
                        MonoText.small(label),
                      ],
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpendingByCategoryCard extends StatelessWidget {
  const _SpendingByCategoryCard({
    required this.analytics,
    required this.colors,
  });

  final SpendingAnalytics analytics;
  final Map<String, Color> colors;

  /// One pie section.
  PieChartSectionData _section(BuildContext context, SpendingSlice slice) {
    final fill = colors[slice.label]!;
    return PieChartSectionData(
      color: fill,
      value: slice.amount,
      title: '${slice.percentage.toStringAsFixed(0)}%',
      radius: _kPieRing,
      titleStyle: context.type.label.copyWith(
        color: context.colors.inkOn(fill),
        fontWeight: FontWeight.w700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final slices = analytics.slices;
    final title =
        'Spending by ${analytics.categoryLevel.displayName.toLowerCase()}';

    if (slices.isEmpty) {
      return AppCard(
        label: 'Where it went',
        title: title,
        child: Text('No spending in this range.', style: context.type.small),
      );
    }

    return AppCard(
      label: 'Where it went',
      title: title,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: _kPieDiameter,
            width: _kPieDiameter,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: _kPieHole,
                sectionsSpace: AppSpacing.xxs,
                sections: [
                  for (final slice in slices) _section(context, slice),
                ],
              ),
            ),
          ),
          AppSpacing.hGapLg,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final slice in slices)
                  AppAmountRow(
                    label: _sliceName(analytics, slice.label),
                    amount: slice.amount,
                    leading: AppSwatch(colors[slice.label]!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
