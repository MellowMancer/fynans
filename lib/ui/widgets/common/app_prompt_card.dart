import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/app_button.dart';
import 'package:fynans/ui/widgets/common/app_card.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// A yes-or-no question on a pale mango card: a [label], the [question], an
/// optional small [detail], then two equal buttons, the answer that acts on
/// the right. For example, "Is this your card?" or "Are these the same?".
class AppPromptCard extends StatelessWidget {
  const AppPromptCard({
    super.key,
    required this.label,
    required this.question,
    this.detail,
    required this.noLabel,
    required this.onNo,
    required this.yesLabel,
    required this.onYes,
  });

  final String label;
  final String question;
  final String? detail;
  final String noLabel;
  final VoidCallback onNo;
  final String yesLabel;
  final VoidCallback onYes;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return AppCard(
      background: context.colors.accentSoft,
      tone: AppCardTone.ink,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(question, style: context.type.body),
          if (detail != null) ...[
            AppSpacing.gapXs,
            MonoText.small(detail),
          ],
          AppSpacing.gapMd,
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: noLabel,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.sm,
                  onPressed: onNo,
                ),
              ),
              AppSpacing.hGapSm,
              Expanded(
                child: AppButton(
                  label: yesLabel,
                  variant: AppButtonVariant.dark,
                  size: AppButtonSize.sm,
                  onPressed: onYes,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
