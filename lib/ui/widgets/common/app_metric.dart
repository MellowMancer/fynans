import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// How a money figure reads: neutral, money-in, or money-out.
/// The colour an amount takes: [positive] is money in, [neutral] money out,
/// [negative] a warning, and [accent] a credit card's figures (mango).
enum MoneyTone { neutral, positive, negative, accent }

/// The colours of a [MoneyTone] in the active theme.
extension MoneyToneColor on MoneyTone {
  /// The figure's own colour in the active theme.
  Color colorIn(AppColors c) => switch (this) {
        MoneyTone.neutral => c.ink,
        MoneyTone.positive => c.success,
        MoneyTone.negative => c.danger,
        MoneyTone.accent => c.accentText,
      };

  /// The tile fill behind it. Money in and the credit card's mango share the
  /// neutral fill, so that a pair of tiles differs only in the figure's
  /// colour.
  Color fillIn(AppColors c) => switch (this) {
        MoneyTone.neutral ||
        MoneyTone.positive ||
        MoneyTone.accent =>
          c.surfaceMuted,
        MoneyTone.negative => c.dangerSoft,
      };
}

/// Renders an amount in mono with consistent formatting.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.tone = MoneyTone.neutral,
    this.style,
    this.decimals = 2,
    this.signed = false,
    this.fit = false,
  });

  final double amount;
  final MoneyTone tone;

  /// Defaults to [context.type.amount].
  final TextStyle? style;

  final int decimals;

  /// Prefix an explicit `+` for positives.
  final bool signed;

  /// Scale down to fit the available width instead of wrapping.
  final bool fit;

  @override
  Widget build(BuildContext context) {
    // Mono is upper-case throughout the theme; routed through [MonoText] so the
    // rule holds even when a currency code carries letters.
    final text = MonoText(
      Fmt.money(amount, decimals: decimals, signed: signed),
      style: style ?? context.type.amount,
      color: tone.colorIn(context.colors),
      maxLines: 1,
    );
    return fit ? FittedBox(fit: BoxFit.scaleDown, child: text) : text;
  }
}

/// A labelled figure in a soft panel — used for inflow/outflow summaries.
class AppMetricTile extends StatelessWidget {
  const AppMetricTile({
    super.key,
    required this.label,
    required this.amount,
    this.tone = MoneyTone.neutral,
    this.icon,
    this.decimals = 0,
  });

  final String label;
  final double amount;
  final MoneyTone tone;
  final IconData? icon;

  /// Whole rupees by default: a tile is a summary. A bill to pay passes 2.
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: tone.fillIn(context.colors),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The label stays grey: only the figure carries the tone.
          AppSectionLabel(label, icon: icon),
          AppSpacing.gapXs,
          MoneyText(amount, tone: tone, decimals: decimals, fit: true),
        ],
      ),
    );

    return tile;
  }
}

/// Label + amount on one line, used inside lists ("Top tags", node totals).
class AppAmountRow extends StatelessWidget {
  const AppAmountRow({
    super.key,
    required this.label,
    required this.amount,
    this.tone = MoneyTone.neutral,
    this.leading,
    this.decimals = 0,
  });

  final String label;
  final double amount;
  final MoneyTone tone;

  /// Optional widget before the label (swatch, icon, avatar).
  final Widget? leading;

  final int decimals;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 1),
      child: Row(
        children: [
          if (leading != null) ...[leading!, AppSpacing.hGapSm],
          Expanded(
            child: Text(
              label,
              style: context.type.body,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppSpacing.hGapSm,
          MoneyText(
            amount,
            tone: tone,
            decimals: decimals,
            style: context.type.amountSmall,
          ),
        ],
      ),
    );
  }
}
