import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/app_labels.dart';

/// How an [AppCard] looks.
enum AppCardTone {
  /// Mango with near-black ink and square corners: the default.
  highlight,

  /// Rounded, and themed with the page: near-black with yellow accents on
  /// dark, a paper card on light.
  ink,
}

/// Sets the tone of the [AppCard]s below it that do not set their own, so
/// that a screen chooses its cards' look in one place.
class AppCardScope extends InheritedWidget {
  const AppCardScope({super.key, required this.tone, required super.child});

  final AppCardTone tone;

  /// The tone set by the nearest scope, or [AppCardTone.highlight].
  static AppCardTone toneOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppCardScope>()?.tone ??
      AppCardTone.highlight;

  @override
  bool updateShouldNotify(AppCardScope oldWidget) => tone != oldWidget.tone;
}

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
    this.tone,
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

  /// The card's look. The nearest [AppCardScope] decides when null.
  final AppCardTone? tone;

  final CrossAxisAlignment crossAxisAlignment;

  /// The theme inside an ink card, built once per font choice and
  /// brightness. On dark, the dark theme: light text, mango accents. On light,
  /// the light theme, so the card and the sheets that open from it match the
  /// page. Green and red would add two more colours, so money follows the
  /// transaction cards instead: money in is mango (as text on dark, as a pale
  /// tile on light), money out is the plain ink, on neutral panels.
  static final _inkThemesByBrightness = <(AppFonts, Brightness), ThemeData>{};

  static ThemeData _inkTheme(AppFonts fonts, Brightness brightness) =>
      _inkThemesByBrightness.putIfAbsent(
          (fonts, brightness), () => _buildInkTheme(fonts, brightness));

  static ThemeData _buildInkTheme(AppFonts fonts, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final c = dark ? AppColors.dark : AppColors.light;
    final theme = dark ? AppTheme.dark(fonts) : AppTheme.light(fonts);
    return theme.copyWith(
      extensions: [
        fonts,
        c.copyWith(
          // Mango is too light for text on a light card, so there money in
          // is black text on a pale mango tile.
          success: dark ? c.highlight : c.onFill,
          successSoft: dark ? c.surfaceMuted : c.surfaceAccent,
          successBorder: c.border,
          danger: c.ink,
          dangerSoft: c.surfaceMuted,
          dangerBorder: c.border,
        ),
      ],
    );
  }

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
    final rounded = (tone ?? AppCardScope.toneOf(context)) == AppCardTone.ink;
    // A card with its own background keeps the page's colours.
    if (background != null) {
      return _card(context, background!, rounded: rounded);
    }
    if (rounded) return _inkCard(context);
    // A default card is mango, and everything inside it takes the mango's
    // ink.
    final theme = Theme.of(context);
    final onCard = _onHighlight(context.colors);
    return Theme(
      // Keep the theme's other extensions, such as the fonts.
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! AppColors),
          onCard,
        ],
        dividerTheme: theme.dividerTheme.copyWith(color: onCard.border),
      ),
      child: Builder(
        builder: (context) => _card(context, context.colors.highlight),
      ),
    );
  }

  /// The fill of an ink card on this page: near-black on the dark page,
  /// paper grey on the light one.
  static Color inkFillOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? context.colors.onFill
          : context.colors.surface;

  /// A rounded card in the page's theme, with a mango edge: near-black on
  /// the dark page, paper grey on the light one.
  Widget _inkCard(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final fill = inkFillOf(context);
    return Theme(
      data: _inkTheme(context.fonts, brightness),
      child: Builder(
        builder: (context) => _card(
          context,
          fill,
          rounded: true,
          // A mango edge on both pages: the card's only outline.
          edge: colors.highlight,
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    Color fill, {
    bool rounded = false,
    Color? edge,
  }) {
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

    // A square card is framed: a thin border inset from the edge. A rounded
    // card has none, so its own edge is its only outline.
    final radius = rounded ? AppRadius.smAll : null;
    final framed = rounded
        ? content
        : Padding(
            padding: const EdgeInsets.all(_frameGap),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: context.colors.border),
              ),
              child: content,
            ),
          );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: edge == null ? null : Border.all(color: edge),
      ),
      clipBehavior: rounded ? Clip.antiAlias : Clip.hardEdge,
      child: onTap == null
          ? framed
          : InkWell(onTap: onTap, borderRadius: radius, child: framed),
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
