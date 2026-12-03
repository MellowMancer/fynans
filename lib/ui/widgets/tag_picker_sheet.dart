import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/tag_helper.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// Bottom sheet for choosing tags — pills instead of a checkbox list, so the
/// picker matches how tags render everywhere else.
class TagPickerSheet extends StatefulWidget {
  const TagPickerSheet({
    super.key,
    required this.items,
    required this.initialSelection,
  });

  final List<String> items;
  final List<String> initialSelection;

  @override
  State<TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<TagPickerSheet> {
  late final List<String> _selected = List.of(widget.initialSelection);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select tags', style: context.type.h2),
            AppSpacing.gapXs,
            Text(
              'Tap to toggle. Tags drive your analytics breakdown.',
              style: context.type.small,
            ),
            AppSpacing.gapLg,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tag in widget.items)
                  AppPill(
                    Fmt.capitalize(tag),
                    icon: TagHelper.getIconForTag(tag),
                    color:
                        _selected.contains(tag) ? context.tagColor(tag) : null,
                    tone: AppPillTone.outline,
                    onTap: () => setState(
                      () => _selected.contains(tag)
                          ? _selected.remove(tag)
                          : _selected.add(tag),
                    ),
                  ),
              ],
            ),
            AppSpacing.gapXl,
            AppButton(
              label: 'Done',
              variant: AppButtonVariant.dark,
              expand: true,
              onPressed: () => Navigator.pop(context, _selected),
            ),
          ],
        ),
      ),
    );
  }
}
