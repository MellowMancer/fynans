import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// The spellings in a rounded grey table, one per row, split by hairlines.
class SpellingsTable extends StatelessWidget {
  const SpellingsTable({
    super.key,
    required this.spellings,
    this.onRemove,
    this.ink,
    this.background,
    this.singleLine = false,
  });

  final List<String> spellings;

  /// The text and line colour, and the colour under the table. The page's
  /// ink and surface when not given.
  final Color? ink;
  final Color? background;

  /// Cuts a long spelling to one line, ending in an ellipsis.
  final bool singleLine;

  /// Takes a spelling out. Null hides the button.
  final void Function(String spelling)? onRemove;

  /// The opacity of the lines between rows, as in a transaction's details.
  static const _lineAlpha = 0.25;

  /// The opacity of the ink tint that makes the table grey. A tint, not
  /// [AppColors.quietFill], which is the dark sheet's own colour.
  static const _tintAlpha = 0.06;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = this.ink ?? colors.ink;
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(ink.withValues(alpha: _tintAlpha),
            background ?? colors.surface),
        borderRadius: AppRadius.smAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, spelling) in spellings.indexed) ...[
            if (i > 0)
              AppHairline(
                height: 1,
                color: ink.withValues(alpha: _lineAlpha),
              ),
            ListTile(
              dense: true,
              // Short rows: the spellings are a list to read, not to tap.
              visualDensity: const VisualDensity(
                  vertical: VisualDensity.minimumDensity),
              minVerticalPadding: 0,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              title: Text(spelling,
                  maxLines: singleLine ? 1 : null,
                  overflow: singleLine ? TextOverflow.ellipsis : null,
                  style: this.ink == null
                      ? context.type.body
                      : context.type.body.copyWith(color: ink)),
              trailing: onRemove == null
                  ? null
                  : IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: AppIconSize.md),
                      // The spelling becomes a recipient of its own.
                      tooltip: 'Split off',
                      onPressed: () => onRemove!(spelling),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
