import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// The layout of a bottom sheet: an optional [eyebrow] and the [title], an
/// optional [header] under them (such as a search field), a divider, the
/// [body], then a divider and the [actions]. The sheet's colour and drag
/// handle come from the theme.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    this.eyebrow,
    required this.title,
    this.header,
    required this.body,
    this.actions,
  });

  final String? eyebrow;
  final String title;

  /// Fixed above the divider. It sets its own padding.
  final Widget? header;

  /// The part that scrolls: it fills the space the sheet allows.
  final Widget body;

  /// Fixed below the body, usually [AppSheetActions].
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final eyebrow = this.eyebrow;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (eyebrow != null) ...[
                  AppSectionLabel(eyebrow),
                  AppSpacing.gapXs,
                ],
                Text(title, style: context.type.h2),
              ],
            ),
          ),
          if (header case final header?) header,
          const Divider(),
          Flexible(child: body),
          if (actions case final actions?) ...[const Divider(), actions],
        ],
      ),
    );
  }
}
