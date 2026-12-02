import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/adapters/blocs/recipients/recipient_names_cubit.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/tag_helper.dart';
import 'package:fynans/ui/widgets/same_as_sheet.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// The size of the amount on the card.
const _figureSize = 28.0;

/// The size of the tag icon at the card's right end.
const _iconSize = 84.0;

/// How far the tag icon runs past the card's right edge.
const _iconBleed = 14.0;

/// The tag icon's distance from the card's top edge.
const _iconTop = 4.0;

/// How far the closed card's tag icon turns counter-clockwise, in turns
/// (1/24 of a turn is 15°).
const _iconTiltTurns = 1 / 24;

/// The height of the kind tab in the card's bottom-right notch.
const _tabHeight = 24.0;

/// The gap between the kind tab and the card around it.
const _tabGap = 4.0;

/// How far a row slides, as a fraction of its width, before the card's right
/// edge is fully straight and the tab's gap is closed: the swipe row's full
/// open extent, so the shape eases closed in step with the row opening.
const _shapeSettlesAt = 0.5;

/// The extra right padding that keeps the top line clear of the tag icon.
const _iconSpace = _iconSize - _iconBleed - AppSpacing.lg + AppSpacing.sm;

/// The same, while the card is open and the icon sits wholly inside it.
const _iconSpaceOpen =
    AppSpacing.sm + _iconSize - AppSpacing.lg + AppSpacing.sm;

/// The width of the outline on a card for money that moved.
const _outlineWidth = 2.0;

/// The opacity of the hairlines between detail rows.
const _hairlineAlpha = 0.25;

/// The mark before the last digits of an account or card number.
const _masked = '••';

/// The width of the label column in the details.
const _labelWidth = 96.0;

/// Which way the money went. It decides the card's form, so the direction
/// shows at a glance in two colours only.
enum _Flow {
  /// Money in: a yellow card with black ink.
  incoming('+'),

  /// Money out: a paper card on light, a dark one with yellow ink on dark;
  /// a thin mango outline on both.
  outgoing('−'),

  /// Money moved between the user's own accounts: an outline, no fill.
  moved('↔ '),

  /// A card bill paid: as [moved], in greyer ink and outline.
  repaid('↔ ');

  const _Flow(this.sign);

  /// The mark before the amount.
  final String sign;

  static _Flow of(TransactionKind kind) => switch (kind) {
        TransactionKind.income || TransactionKind.refund => incoming,
        TransactionKind.expense || TransactionKind.debt => outgoing,
        TransactionKind.transfer => moved,
        TransactionKind.repayment => repaid,
      };
}

/// The colours of one card form.
typedef _Look = ({
  Color fill,
  Color ink,
  Color muted,
  Color icon,
  BorderSide edge,
});

_Look _lookOf(BuildContext context, _Flow flow) {
  final colors = context.colors;
  return switch (flow) {
    _Flow.incoming => (
        fill: colors.highlight,
        ink: colors.onFill,
        muted: colors.onFillMuted,
        icon: colors.onFill,
        edge: BorderSide.none,
      ),
    // Paper grey on light, near-black on dark, with a thin mango outline,
    // which also marks its edge on the dark page.
    _Flow.outgoing => (
        fill: colors.outflowFill,
        ink: colors.onOutflow,
        muted: colors.onOutflow,
        icon: colors.outflowIcon,
        edge: BorderSide(color: colors.highlight),
      ),
    // A repayment is a step greyer than a transfer.
    _Flow.moved => _moved(colors, colors.ink),
    _Flow.repaid => _moved(colors, colors.inkSecondary),
  };
}

/// A money-moved card in [ink]: its text, icon and outline. The fill is
/// slightly grey and opaque, so that the swipe actions do not show through.
_Look _moved(AppColors colors, Color ink) => (
      fill: colors.quietFill,
      ink: ink,
      muted: colors.inkSecondary,
      icon: ink,
      edge: BorderSide(color: ink, width: _outlineWidth),
    );

/// The fill of the transaction card for [kind], so that a neighbour, such as
/// the swipe row's edit action, can stand out from it.
Color transactionCardFill(BuildContext context, TransactionKind kind) =>
    _lookOf(context, _Flow.of(kind)).fill;

/// A single transaction: the party and date, the amount as a large figure,
/// and the tag's icon cut off by the right edge. The card's form shows the
/// direction of the money, and a tab in a notch at the bottom-right corner
/// names the kind. A tap opens the details.
class TransactionListItem extends StatefulWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.margin,
  });

  final Transaction transaction;
  final EdgeInsetsGeometry? margin;

  @override
  State<TransactionListItem> createState() => _TransactionListItemState();
}

class _TransactionListItemState extends State<TransactionListItem> {
  bool _isExpanded = false;

  Transaction get _txn => widget.transaction;

  /// The recipient's name, or the party text when the user has not named or
  /// merged that spelling. The details keep the party text.
  String _title(BuildContext context) {
    final party = _txn.party;
    if (party.trim().isNotEmpty) {
      // Nullable, so that a card without the cubit above it shows the text.
      return context.select<RecipientNamesCubit?, String>(
          (names) => names?.nameFor(party) ?? party);
    }
    if (_txn.tags.isNotEmpty) return Fmt.capitalizeAll(_txn.tags);
    return 'Untagged';
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final flow = _Flow.of(_txn.kind);
    final look = _lookOf(context, flow);
    final ink = look.ink;
    final tag = _txn.tags.isEmpty ? null : _txn.tags.first;
    final kindLabel = _txn.kind.name.toUpperCase();
    final kindStyle =
        type.label.copyWith(color: ink, fontWeight: FontWeight.w700);
    final tabWidth = _textWidth(kindLabel, kindStyle) + 2 * AppSpacing.md;
    // The width that the notch takes from the card's padded content.
    final notchReach = tabWidth + _tabGap - AppSpacing.lg + AppSpacing.sm;

    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Two texts, not one span, so that the party stays a text of its own.
        // Only this line keeps clear of the icon. The amount line runs the
        // full width, so that the chip sits over the icon.
        AnimatedPadding(
          duration: AppDuration.normal,
          curve: Curves.fastOutSlowIn,
          padding: EdgeInsets.only(
            right: tag == null
                ? 0
                : (_isExpanded ? _iconSpaceOpen : _iconSpace),
          ),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  _title(context),
                  style: type.small
                      .copyWith(color: ink, fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Both texts can shrink, so that a narrow card never overflows.
              Flexible(
                child: Text(
                  ' - ${Fmt.dayMonthTime(_txn.date)}',
                  style: type.small.copyWith(color: ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            // The amount shrinks to fit beside the notch; it is never cut off.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${flow.sign}${Fmt.money(_txn.amount)}',
                  style: type.amount.copyWith(
                    color: ink,
                    fontSize: _figureSize,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                  maxLines: 1,
                ),
              ),
            ),
            SizedBox(width: notchReach),
          ],
        ),
      ],
    );

    void toggle() => setState(() => _isExpanded = !_isExpanded);

    final cardContent = InkWell(
          onTap: toggle,
          child: Stack(
            children: [
              if (tag != null)
                // Closed: tilted and cut off by the right edge. Open: upright
                // and wholly inside the top-right corner.
                AnimatedPositioned(
                  duration: AppDuration.normal,
                  curve: Curves.fastOutSlowIn,
                  top: _iconTop,
                  right: _isExpanded ? AppSpacing.sm : -_iconBleed,
                  child: AnimatedRotation(
                    duration: AppDuration.normal,
                    curve: Curves.fastOutSlowIn,
                    turns: _isExpanded ? 0 : -_iconTiltTurns,
                    child: Icon(TagHelper.getIconForTag(tag),
                        size: _iconSize, color: look.icon),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    summary,
                    AnimatedSize(
                      duration: AppDuration.normal,
                      curve: Curves.fastOutSlowIn,
                      alignment: Alignment.topCenter,
                      child: _isExpanded
                          // The open card's details end above the notch.
                          ? Padding(
                              padding: const EdgeInsets.only(
                                  bottom: _tabHeight + _tabGap),
                              child: _Details(transaction: _txn, look: look),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    final tabContent = InkWell(
      onTap: toggle,
      child: SizedBox(
        width: tabWidth,
        height: _tabHeight,
        child: Center(child: Text(kindLabel, style: kindStyle)),
      ),
    );

    // The card and, in its notch, the tab, in the card's colours. The tab's
    // corners on the card's outer edges are square, like the notch's. As the
    // row is swiped open ([open] goes from 0 to 1), the right-hand corners
    // straighten and the tab's gap closes, so the card meets the edit action
    // in one straight edge. At no gap, the notch's curved inner corner and the
    // tab's rounded corner share a centre, so the two fit with no seam.
    Widget shell({required double open}) {
      const radius = Radius.circular(AppRadius.sm);
      final closing = 1 - open;
      final gap = _tabGap * closing;
      final edgeRadius = Radius.circular(AppRadius.sm * closing);
      return Stack(
        children: [
          Material(
            color: look.fill,
            shape: _NotchedCard(
              notch: Size(tabWidth + gap, _tabHeight + gap),
              side: look.edge,
              topRightRadius: edgeRadius.x,
            ),
            clipBehavior: Clip.antiAlias,
            child: cardContent,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Material(
              color: look.fill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.only(
                  topLeft: radius,
                  bottomRight: edgeRadius,
                ),
                side: look.edge,
              ),
              clipBehavior: Clip.antiAlias,
              child: tabContent,
            ),
          ),
        ],
      );
    }

    // Outside a swipe row (for example on the card detail screen) there is
    // no slide to follow.
    final slide = Slidable.of(context)?.animation;
    return Padding(
      padding: widget.margin ?? AppSpacing.rowGapInsets,
      child: slide == null
          ? shell(open: 0)
          : AnimatedBuilder(
              animation: slide,
              builder: (context, _) => shell(
                open: (slide.value / _shapeSettlesAt).clamp(0.0, 1.0),
              ),
            ),
    );
  }

  /// The width of [text] in [style] on one line.
  static double _textWidth(String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

/// A rounded rectangle with a notch cut from its bottom-right corner. The
/// notch's inner corner curves inward, so the card flows around the tab that
/// sits in the notch. Where the notch meets the outer edges, the corners are
/// square, so the notch reads as a clean cut through the edge.
class _NotchedCard extends ShapeBorder {
  const _NotchedCard({
    required this.notch,
    this.side = BorderSide.none,
    this.topRightRadius = _radius,
  });

  /// The notch's width and height, measured from the card's corner.
  final Size notch;

  /// The outline. None for a filled card.
  final BorderSide side;

  /// The radius of the top-right corner. It shrinks to 0 while the row is
  /// swiped open.
  final double topRightRadius;

  /// The radius of every corner, outer and inner.
  static const _radius = AppRadius.sm;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  Path _path(Rect rect) {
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
  ShapeBorder scale(double t) => _NotchedCard(
      notch: notch * t,
      side: side.scale(t),
      topRightRadius: topRightRadius * t);
}

/// A "DETAILS" label, then label and value rows split by hairlines, then the
/// original SMS.
class _Details extends StatelessWidget {
  const _Details({required this.transaction, required this.look});

  final Transaction transaction;
  final _Look look;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final type = context.type;
    final party = t.party.trim();
    final note = t.note?.trim() ?? '';
    final sms = t.smsBody?.trim() ?? '';
    final showSms = context.watch<DeveloperModeCubit>().state;
    final rows = <(String, String)>[
      ('Date', Fmt.fullDateTime(t.date)),
      if (party.isNotEmpty) (Fmt.partyLabel(isInflow: t.isInflow), party),
      if (t.tags.isNotEmpty) ('Tags', Fmt.capitalizeAll(t.tags)),
      if (t.group.isNotEmpty) ('Group', Fmt.capitalizeAll(t.group)),
      ('Source', t.isAutoImported ? 'From SMS' : 'Added manually'),
      // The values parsed from the SMS; manual entries have none.
      if (t.bank != null) ('Bank', t.bank!),
      if (t.accountLast4 != null) ('Account', '$_masked${t.accountLast4}'),
      if (t.cardLast4 != null) ('Card', '$_masked${t.cardLast4}'),
      if (t.balanceAfter != null) ('Balance after', Fmt.money(t.balanceAfter!)),
      if (showSms && t.sender != null) ('Sender', t.sender!),
      if (note.isNotEmpty) ('Note', note),
    ];
    final label = type.label.copyWith(color: look.muted);
    final hairline = AppHairline(
      height: AppSpacing.md,
      color: look.ink.withValues(alpha: _hairlineAlpha),
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('DETAILS', style: label),
          hairline,
          for (final (name, value) in rows) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(name,
                      style: type.small.copyWith(color: look.muted)),
                ),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: type.body.copyWith(
                        color: look.ink, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            hairline,
          ],
          // Only where the recipients can be read: the app, not every test.
          if (party.isNotEmpty && context.read<PayeeRepository?>() != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: look.ink),
                onPressed: () => showSameAsSheet(context, party),
                child: const Text('Same as…'),
              ),
            ),
          // Only auto-imported records carry the SMS they were parsed from,
          // and only developer mode shows it.
          if (showSms && t.isAutoImported && sms.isNotEmpty) ...[
            AppSpacing.gapSm,
            Text('ORIGINAL SMS', style: label),
            AppSpacing.gapXs,
            Text(sms, style: type.small.copyWith(color: look.ink)),
          ],
        ],
      ),
    );
  }
}
