import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/utils/recipient_icons.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// A recipient in the form of a transaction card: the name and the number of
/// transactions on the left, the type's icon cut off by the right edge, and
/// the type in the tab in the bottom-right notch. A recipient chosen for a
/// merge turns mango, with a check for its icon.
class RecipientTile extends StatelessWidget {
  const RecipientTile({
    super.key,
    required this.recipient,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Recipient recipient;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// The icon is a transaction card's tag icon: the right edge cuts it off,
  /// and the tab overlaps it.
  static const _iconSize = NotchedTabCard.iconSize;
  static const _iconBleed = NotchedTabCard.iconBleed;

  /// The icon rises past the top edge too: the row is shorter than a
  /// transaction card, and this keeps the icon's body clear of the tab.
  static const _iconTop = -(AppSpacing.lg + AppSpacing.xxs);

  /// The opacity of the transaction count, a step below the name.
  static const _mutedAlpha = 0.8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final r = recipient;
    // An outgoing transaction card's colours, as on the recipient's page.
    final fill = selected ? colors.highlight : colors.outflowFill;
    final ink = selected ? colors.onFill : colors.onOutflow;
    final count = transactionCountText(r.count);

    return Padding(
      padding: AppSpacing.rowGapInsets,
      child: NotchedTabCard(
        fill: fill,
        edge: selected ? BorderSide.none : BorderSide(color: colors.highlight),
        label: r.type.name.toUpperCase(),
        labelStyle:
            type.label.copyWith(color: ink, fontWeight: FontWeight.w700),
        onTapTab: onTap,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Stack(
            children: [
              Positioned(
                top: _iconTop,
                right: -_iconBleed,
                // The type icon tilts, as a transaction card's tag icon; the
                // check for a selected row stays upright.
                child: Transform.rotate(
                  angle: selected
                      ? 0
                      : -NotchedTabCard.iconTiltTurns * 2 * math.pi,
                  child: Icon(
                    selected ? Icons.check_circle : recipientTypeIcon(r.type),
                    size: _iconSize,
                    color: selected ? ink : colors.outflowIcon,
                  ),
                ),
              ),
              Padding(
                // Clear of the icon on the right.
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  _iconSize - _iconBleed + AppSpacing.sm,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.h3.copyWith(
                                color: ink, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (r.pinned) ...[
                          AppSpacing.hGapXs,
                          Icon(Icons.push_pin,
                              size: AppIconSize.sm, color: ink),
                        ],
                      ],
                    ),
                    AppSpacing.gapXxs,
                    Text(
                      count,
                      style: type.small.copyWith(
                          color: ink.withValues(alpha: _mutedAlpha)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
