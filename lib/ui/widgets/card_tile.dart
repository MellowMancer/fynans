import 'package:flutter/material.dart';
import 'package:fynans/entities/card_summary.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// One card's spend/limit summary — the list-screen tile and the header of
/// the detail screen share this. A debit card has no limit, so it shows its
/// spending this month instead of the limit figures.
class CardTile extends StatelessWidget {
  const CardTile({
    super.key,
    required this.summary,
    this.onTap,
    this.topInset = 0,
    this.showType = true,
  });

  final CardSummary summary;
  final VoidCallback? onTap;

  /// Extra space above the content, for a [HeroLabel] over the top edge.
  final double topInset;

  /// Whether the Credit or Debit tab shows, in a notch at the top-right
  /// corner. Off when a [HeroLabel] already names the type.
  final bool showType;

  /// The share of the limit in use from which the bar turns to danger.
  static const _highUtilization = 0.8;

  /// The credit card's mango accent, then danger from 80% use.
  Color _utilizationColor(AppColors c) =>
      summary.utilization < _highUtilization ? c.accent : c.danger;

  @override
  Widget build(BuildContext context) {
    final card = summary.card;
    final isCredit = card.type == CardType.credit;

    final typeLabel = isCredit ? 'Credit' : 'Debit';
    final typeStyle = context.type.label
        .copyWith(color: context.colors.ink, fontWeight: FontWeight.w700);
    final tile = AppCard(
      onTap: onTap,
      // With the tab, the notched card around this one draws the fill and
      // the edge.
      background: showType ? Colors.transparent : null,
      padding: AppSpacing.cardInsets
          .copyWith(top: AppSpacing.cardInsets.top + topInset),
      label: card.issuer,
      title: card.nickname == null
          ? '•••• ${card.last4}'
          : '${card.nickname} · •••• ${card.last4}',
      // Keeps the title clear of the tab.
      trailing: showType
          ? SizedBox(
              width: NotchedTabCard.tabWidthFor(typeLabel, typeStyle))
          : null,
      // A Builder, so that the figures take the card's colours.
      child: Builder(
        builder: (context) =>
            isCredit ? _creditFigures(context) : _debitFigures(card),
      ),
    );
    if (!showType) return tile;
    return NotchedTabCard(
      fill: AppCard.inkFillOf(context),
      edge: BorderSide(color: context.colors.highlight),
      label: typeLabel,
      labelStyle: typeStyle,
      notchAtTop: true,
      onTapTab: onTap,
      child: tile,
    );
  }

  Widget _debitFigures(PaymentCard card) {
    final account = card.accountLast4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppMetricTile(
                label: 'Income this month',
                amount: summary.income,
                tone: MoneyTone.positive,
              ),
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: AppMetricTile(
                label: 'Spent this month',
                amount: summary.spent,
                tone: MoneyTone.neutral,
              ),
            ),
          ],
        ),
        if (account != null) ...[
          AppSpacing.gapXs,
          MonoText.small('From A/c •••• $account'),
        ],
      ],
    );
  }

  Widget _creditFigures(BuildContext context) {
    final colors = context.colors;
    final barColor = _utilizationColor(colors);
    final utilizationPct = (summary.utilization.clamp(0.0, 1.0) * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppMetricTile(
                label: 'Available',
                amount: summary.available,
                // A credit card keeps mango; green is a debit card's money in.
                tone: MoneyTone.accent,
              ),
            ),
            AppSpacing.hGapSm,
            Expanded(
              child: AppMetricTile(
                // What is owed now, whatever the period.
                label: 'Owed',
                amount: summary.spent,
                tone: MoneyTone.neutral,
              ),
            ),
          ],
        ),
        AppSpacing.gapMd,
        AppProgressBar(value: summary.utilization, color: barColor),
        AppSpacing.gapXs,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MonoText.small('$utilizationPct% used'),
            if (summary.asOf != null)
              MonoText.small('as of ${Fmt.dayMonth(summary.asOf!)}'),
          ],
        ),
      ],
    );
  }
}
