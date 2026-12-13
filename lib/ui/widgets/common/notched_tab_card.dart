import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_spacing.dart';

/// A card with a tab in a notch cut from its bottom-right corner, as on a
/// transaction card, or from its top-right corner ([notchAtTop]), as on a
/// payment card. The tab names what the card is, such as its kind.
class NotchedTabCard extends StatelessWidget {
  const NotchedTabCard({
    super.key,
    required this.fill,
    required this.label,
    required this.labelStyle,
    required this.child,
    this.edge = BorderSide.none,
    this.onTapTab,
    this.open = 0,
    this.notchAtTop = false,
  });

  /// The colour of the card and of its tab.
  final Color fill;

  /// The outline of the card and of its tab.
  final BorderSide edge;

  /// The text in the tab, in [labelStyle].
  final String label;
  final TextStyle labelStyle;

  /// The card's content. It fills the card, notch included, so it must keep
  /// clear of the tab's corner itself.
  final Widget child;

  final VoidCallback? onTapTab;

  /// Whether the notch is at the top-right corner, not the bottom-right.
  final bool notchAtTop;

  /// How far a swipe row is open, from 0 to 1. As it opens, the right-hand
  /// corners straighten and the tab's gap closes, so the card meets the
  /// swipe action in one straight edge.
  final double open;

  /// The gap between the tab and the card around it.
  static const tabGap = 4.0;

  /// The icon at the card's right end, which the right edge cuts off and the
  /// tab overlaps: its size, how far it runs past the right edge, and its
  /// distance from the top edge.
  static const iconSize = 84.0;
  static const iconBleed = 14.0;
  static const iconTop = 4.0;

  /// The icon on a compact card (a closed transaction, a person row): its
  /// size, how far it runs past the right edge, and its distance from the top
  /// edge, which it rises past.
  static const compactIconSize = 64.0;
  static const compactIconBleed = AppSpacing.xs;
  static const compactIconTop = -AppSpacing.md;

  /// How far the icon turns counter-clockwise, in turns (1/24 is 15°).
  static const iconTiltTurns = 1 / 24;

  /// The width of the tab for [label] in [style]: the text and its padding.
  static double tabWidthFor(String label, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width + 2 * AppSpacing.md;
    painter.dispose();
    return width;
  }

  // The tab's corners on the card's outer edges are square, like the
  // notch's. At no gap, the notch's curved inner corner and the tab's rounded
  // corner share a centre, so the two fit with no seam.
  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(AppRadius.sm);
    final tabWidth = tabWidthFor(label, labelStyle);
    final closing = 1 - open;
    final gap = tabGap * closing;
    final edgeRadius = Radius.circular(AppRadius.sm * closing);
    return Stack(
      children: [
        Material(
          color: fill,
          // The slide sets the shape on every frame, so the shape needs no
          // animation of its own. Material's would lag behind the finger,
          // and it snaps, because a NotchedCardBorder cannot be blended.
          animationDuration: Duration.zero,
          shape: NotchedCardBorder(
            notch: Size(tabWidth + gap, AppSize.tab + gap),
            side: edge,
            topRightRadius: edgeRadius.x,
            atTop: notchAtTop,
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
        Positioned(
          right: 0,
          top: notchAtTop ? 0 : null,
          bottom: notchAtTop ? null : 0,
          child: Material(
            color: fill,
            animationDuration: Duration.zero,
            // The inner corner is rounded; the corner on the card's edge
            // follows the card.
            shape: RoundedRectangleBorder(
              borderRadius: notchAtTop
                  ? BorderRadius.only(bottomLeft: radius, topRight: edgeRadius)
                  : BorderRadius.only(topLeft: radius, bottomRight: edgeRadius),
              side: edge,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTapTab,
              child: SizedBox(
                width: tabWidth,
                height: AppSize.tab,
                child: Center(child: Text(label, style: labelStyle)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A rounded rectangle with a notch cut from its bottom-right corner. The
/// notch's inner corner curves inward, so the card flows around the tab that
/// sits in the notch. Where the notch meets the outer edges, the corners are
/// square, so the notch reads as a clean cut through the edge.
class NotchedCardBorder extends ShapeBorder {
  const NotchedCardBorder({
    required this.notch,
    this.side = BorderSide.none,
    this.topRightRadius = _radius,
    this.atTop = false,
  });

  /// The notch's width and height, measured from the card's corner.
  final Size notch;

  /// The outline. None for a filled card.
  final BorderSide side;

  /// The radius of the top-right corner. It shrinks to 0 while the row is
  /// swiped open. With [atTop], it is the bottom-right corner.
  final double topRightRadius;

  /// Whether the notch is cut from the top-right corner. The shape is the
  /// bottom-right one, mirrored top to bottom.
  final bool atTop;

  /// The radius of every corner, outer and inner.
  static const _radius = AppRadius.sm;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  Path _path(Rect rect) {
    final path = _bottomNotchPath(rect);
    if (!atTop) return path;
    final mirror = Matrix4.identity()
      ..translate(0.0, rect.top + rect.bottom)
      ..scale(1.0, -1.0);
    return path.transform(mirror.storage);
  }

  Path _bottomNotchPath(Rect rect) {
    const r = Radius.circular(_radius);
    final l = rect.left, t = rect.top, rt = rect.right, b = rect.bottom;
    final nx = rt - notch.width;
    final ny = b - notch.height;
    final tr = topRightRadius;
    return Path()
      ..moveTo(l + _radius, t)
      ..lineTo(rt - tr, t)
      ..arcToPoint(Offset(rt, t + tr), radius: Radius.circular(tr))
      // Square where the notch meets the right edge.
      ..lineTo(rt, ny)
      ..lineTo(nx + _radius, ny)
      // The inner corner turns the other way, so the curve fills the corner.
      ..arcToPoint(Offset(nx, ny + _radius), radius: r, clockwise: false)
      // Square where the notch meets the bottom edge.
      ..lineTo(nx, b)
      ..lineTo(l + _radius, b)
      ..arcToPoint(Offset(l, b - _radius), radius: r)
      ..lineTo(l, t + _radius)
      ..arcToPoint(Offset(l + _radius, t), radius: r)
      ..close();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _path(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    // The stroke sits inside the edge, as a RoundedRectangleBorder's does.
    canvas.drawPath(_path(rect.deflate(side.width / 2)), side.toPaint());
  }

  @override
  ShapeBorder scale(double t) => NotchedCardBorder(
      notch: notch * t,
      side: side.scale(t),
      topRightRadius: topRightRadius * t,
      atTop: atTop);
}
