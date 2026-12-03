import 'package:flutter/material.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/recipient_icons.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/spellings_table.dart';

/// The recipient at a glance, in the form and colours of an outgoing
/// transaction card. The type, in block letters, and its icon sit on one
/// row over the card's top edge. The name and totals are on the left, the spellings on
/// the right, and an Edit tab hangs off the bottom edge.
class RecipientCard extends StatelessWidget {
  const RecipientCard({
    super.key,
    required this.recipient,
    required this.onEdit,
  });

  final Recipient recipient;
  final VoidCallback onEdit;

  /// The opacity of the totals, a step below the name.
  static const _mutedAlpha = 0.8;

  static const _tabHeight = AppSize.tab;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    // The outgoing transaction card's colours: paper grey and dark ink on
    // the light page, graphite and off-white on the dark one.
    final ink = colors.onOutflow;
    final fill = colors.outflowFill;
    final muted =
        type.small.copyWith(color: ink.withValues(alpha: _mutedAlpha));
    final r = recipient;

    final card = Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadius.smAll,
        // A mango edge, as on the outgoing transaction cards.
        border: Border.all(color: colors.highlight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              HeroLabel.overlap + AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg + _tabHeight / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The name has the whole first line, and is the page's
                // headline: the type label above it is texture.
                Text(r.name, style: type.display.copyWith(color: ink)),
                AppSpacing.gapSm,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(transactionCountText(r.count), style: muted),
                          Text('Spent ${Fmt.money(r.spent)}', style: muted),
                          Text('Received ${Fmt.money(r.received)}',
                              style: muted),
                        ],
                      ),
                    ),
                    AppSpacing.hGapLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppSectionLabel('Spellings', color: muted.color),
                          AppSpacing.gapSm,
                          SpellingsTable(
                            spellings: r.aliases.toList(),
                            ink: ink,
                            background: fill,
                            singleLine: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        // The tab hangs half below the card, inside the stack, so that the
        // whole tab takes taps.
        Padding(
          padding: const EdgeInsets.only(bottom: _tabHeight / 2),
          // The type and its icon over the card's top edge.
          child: HeroLabel(
            label: r.type.name,
            icon: recipientTypeIcon(r.type),
            cardColor: fill,
            child: card,
          ),
        ),
        Positioned(
          right: AppSpacing.lg,
          bottom: 0,
          child: Material(
            color: colors.highlight,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onEdit,
              child: SizedBox(
                height: _tabHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined,
                          size: AppIconSize.sm, color: colors.onFill),
                      AppSpacing.hGapXs,
                      Text('EDIT',
                          style: type.label.copyWith(
                              color: colors.onFill,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
