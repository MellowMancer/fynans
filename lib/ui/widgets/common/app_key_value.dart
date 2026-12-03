import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// A labelled field: a mono uppercase label above its value, or beside it.
class AppKeyValue extends StatelessWidget {
  const AppKeyValue({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.mono = false,
    this.inline = false,
  }) : assert(
          value != null || valueWidget != null,
          'Provide either value or valueWidget',
        );

  final String label;
  final String? value;

  /// Use instead of [value] for richer content (pills, links, rows).
  final Widget? valueWidget;

  /// Render the value in the mono font (codes, IDs, amounts).
  final bool mono;

  /// Lay label and value on one line (label left, value right) instead of
  /// stacked.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final resolvedValue = valueWidget ??
        (mono
            ? MonoText(value!)
            : Text(value!, style: context.type.bodyStrong));

    final labelWidget = AppSectionLabel(label);

    return inline
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: labelWidget),
              AppSpacing.hGapSm,
              Flexible(child: resolvedValue),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [labelWidget, AppSpacing.gapXs, resolvedValue],
          );
  }
}
