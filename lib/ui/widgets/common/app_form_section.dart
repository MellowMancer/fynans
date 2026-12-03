import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// A labelled block in a form: a section label above its field, with the
/// same spacing for every field. Used by the add transaction and add card
/// screens.
class AppFormSection extends StatelessWidget {
  const AppFormSection({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSectionLabel(label),
          AppSpacing.gapSm,
          child,
        ],
      ),
    );
  }
}
