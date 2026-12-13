import 'package:flutter/widgets.dart';

/// Spacing scale (4pt base).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Standard page gutter.
  static const double gutter = 16;

  static const EdgeInsets cardInsets = EdgeInsets.all(lg);

  /// Every page's main scroll view uses the same vertical rhythm — symmetric,
  /// so the list is inset equally at both ends.
  static const double _scrollTop = sm;
  static const double _scrollBottom = _scrollTop;

  /// The one padding every page's scroll view uses.
  static const EdgeInsets pageInsets =
      EdgeInsets.fromLTRB(gutter, _scrollTop, gutter, _scrollBottom);

  /// Vertical space between stacked cards.
  static const double cardGap = md;

  /// Applied as a card's bottom margin inside a list.
  static const EdgeInsets cardGapInsets = EdgeInsets.only(bottom: cardGap);

  /// Space between a page's header card and the content below it — wider than
  /// [cardGap] so the header reads as its own block.
  static const EdgeInsets headerGapInsets = EdgeInsets.only(bottom: xl);

  /// Dense list rows (transaction items) sit tighter than standalone cards.
  static const double rowGap = sm;
  static const EdgeInsets rowGapInsets = EdgeInsets.only(bottom: rowGap);

  /// Widget form, for cards laid out in a Column/ListView children list.
  static const Widget gapCard = SizedBox(height: cardGap);

  /// Vertical gaps, as widgets, to avoid `SizedBox(height: …)` noise.
  static const Widget gapXxs = SizedBox(height: xxs);
  static const Widget gapXs = SizedBox(height: xs);
  static const Widget gapSm = SizedBox(height: sm);
  static const Widget gapMd = SizedBox(height: md);
  static const Widget gapLg = SizedBox(height: lg);
  static const Widget gapXl = SizedBox(height: xl);

  /// Horizontal gaps.
  static const Widget hGapXs = SizedBox(width: xs);
  static const Widget hGapSm = SizedBox(width: sm);
  static const Widget hGapMd = SizedBox(width: md);
  static const Widget hGapLg = SizedBox(width: lg);
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Icon sizes. Icons that sit beside text take the step nearest the text.
abstract final class AppIconSize {
  /// Beside a mono label or a chip.
  static const double xs = 12;

  /// Beside small text, and in compact buttons.
  static const double sm = 14;

  /// The default: beside body text, in fields and icon buttons.
  static const double md = 18;

  /// Leading icons in lists and empty states.
  static const double lg = 22;

  /// The app's frame: the app bar, the bottom bar and the add buttons.
  static const double xl = 24;
}

/// Fixed sizes of shared parts.
abstract final class AppSize {
  /// The height of a tab that hangs on a card's edge: the transaction card's
  /// kind tab and the person card's Edit tab.
  static const double tab = 24;

  /// The height of a form screen's app bar (Add transaction, Add card): room
  /// for a title over a one-line hint.
  static const double formBar = 68;
}

/// Animation durations.
abstract final class AppDuration {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
}
