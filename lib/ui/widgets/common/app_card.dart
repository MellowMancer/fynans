import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// The one container primitive.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.child,
    this.label,
    this.title,
    this.trailing,
    this.padding,
    this.margin,
    this.background,
    this.onTap,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  /// Body content, below the optional header.
  final Widget? child;

  /// Mono uppercase eyebrow, e.g.
  final String? label;

  /// Heading.
  final String? title;

  /// Widget pinned to the right of the header row.
  final Widget? trailing;

  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? background;

  final VoidCallback? onTap;
  final CrossAxisAlignment crossAxisAlignment;

  /// The gap between the card's edge and the inset border.
  static const _frameGap = 3.0;

  bool get _hasHeader =>
      label != null || title != null || trailing != null;

  /// The opacity of the lines on a mango card.
  static const _lineAlpha = 0.25;

  /// The opacity of the soft panels on a mango card, such as metric tiles.
  static const _tintAlpha = 0.08;

  /// The colours inside a mango card: the mango's near-black ink for all text
  /// and lines. Green and red do not reach AA on mango, so they become ink.
  static AppColors _onHighlight(AppColors c) {
    final ink = c.onFill;
    final muted = c.onFillMuted;
    final tint =
        Color.alphaBlend(ink.withValues(alpha: _tintAlpha), c.highlight);
    final line = ink.withValues(alpha: _lineAlpha);
    return c.copyWith(
      surface: c.highlight,
      // Soft panels are a faint ink tint over the mango, never a theme tint
      // that can be dark under the near-black text.
      surfaceMuted: tint,
      surfaceAccent: tint,
      accentSoft: tint,
      primarySoft: tint,
      successSoft: tint,
      dangerSoft: tint,
      successBorder: line,
      dangerBorder: line,
      border: line,
      borderStrong: ink,
      ink: ink,
      inkSecondary: ink,
      inkMuted: muted,
      inkFaint: muted,
      accent: ink,
      accentStrong: ink,
      onAccent: c.highlight,
      primary: ink,
      success: ink,
      danger: ink,
    );
  }

  @override
  Widget build(BuildContext context) {
    // A card with its own background keeps the page's colours. A default
    // card is mango, and everything inside it takes the mango's ink.
    if (background != null) return _card(context, background!);
    final theme = Theme.of(context);
    final onCard = _onHighlight(context.colors);
    return Theme(
      data: theme.copyWith(
        extensions: [onCard],
        dividerTheme: theme.dividerTheme.copyWith(color: onCard.border),
      ),
      child: Builder(
        builder: (context) => _card(context, context.colors.highlight),
      ),
    );
  }

  Widget _card(BuildContext context, Color fill) {
    Widget content = Padding(
      padding: padding ?? AppSpacing.cardInsets,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_hasHeader)
            _Header(label: label, title: title, trailing: trailing),
          if (_hasHeader && child != null) AppSpacing.gapMd,
          if (child != null) child!,
        ],
      ),
    );

    // A framed card: square corners and a thin border inset from the edge.
    final border = Border.all(color: context.colors.border);
    final framed = Padding(
      padding: const EdgeInsets.all(_frameGap),
      child: DecoratedBox(
        decoration: BoxDecoration(border: border),
        child: content,
      ),
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(color: fill),
      clipBehavior: Clip.hardEdge,
      child: onTap == null ? framed : InkWell(onTap: onTap, child: framed),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.label, this.title, this.trailing});

  final String? label;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final texts = <Widget>[
      if (label != null) AppSectionLabel(label!),
      if (label != null && title != null) AppSpacing.gapXs,
      if (title != null) Text(title!, style: context.type.h2),
    ];

    if (trailing == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: texts,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: texts,
          ),
        ),
        AppSpacing.hGapSm,
        trailing!,
      ],
    );
  }
}
