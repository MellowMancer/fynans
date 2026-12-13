import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/adapters/blocs/people/person_names_cubit.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/tag_helper.dart';
import 'package:fynans/ui/widgets/same_as_sheet.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// The size of the amount on the card.
const _figureSize = 28.0;

/// The open card's tag icon, wholly inside the card. Its glyph's top lines up
/// with the top of the header text, and its gap to the right edge matches the
/// text's gap to the left edge.
const _openIconTop = AppSpacing.lg - AppSpacing.xxs;
const _openIconInset = AppSpacing.md - AppSpacing.xxs;

/// How far the closed card's tag icon turns counter-clockwise.
const _iconTiltTurns = NotchedTabCard.iconTiltTurns;

/// The height of the kind tab in the card's bottom-right notch.
const _tabHeight = AppSize.tab;

/// The gap between the kind tab and the card around it.
const _tabGap = NotchedTabCard.tabGap;

/// How far a row slides, as a fraction of its width, before the card's right
/// edge is fully straight and the tab's gap is closed: the swipe row's full
/// open extent, so the shape eases closed in step with the row opening.
const _shapeSettlesAt = 0.5;

/// The extra right padding that keeps the top line clear of the closed
/// card's tag icon.
const _iconSpace =
    _rowIconSize - _rowIconBleed - AppSpacing.lg + AppSpacing.sm;

/// The same, while the card is open and the icon sits wholly inside it.
const _iconSpaceOpen =
    _openIconInset + _rowIconSize - AppSpacing.lg + AppSpacing.sm;

/// The width of the outline on a card for money that moved.
const _outlineWidth = 2.0;

/// The opacity of the hairlines between detail rows.
const _hairlineAlpha = 0.25;

/// The mark before the last digits of an account or card number.
const _masked = '••';

/// The width of the label column in the details.
const _labelWidth = 96.0;

/// The tag's icon, the same size closed and open. Closed, it is cut off by the
/// right edge and rises past the top edge.
const _rowIconSize = NotchedTabCard.compactIconSize;
const _rowIconBleed = NotchedTabCard.compactIconBleed;
const _rowIconTop = NotchedTabCard.compactIconTop;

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

/// A single transaction, as a card with the kind in a tab in a notch at the
/// bottom-right corner. Closed, it is compact: the tag's icon, tilted and cut
/// off by the right edge, the party and the time, and the amount under them.
/// A tap opens it: the amount as a large figure, the tag's icon, and the
/// details. Both forms show the direction of the money: mango for
/// money in, outlined for money out.
class TransactionListItem extends StatefulWidget {
  const TransactionListItem({
    super.key,
    required this.transaction,
    this.margin,
    this.canOpenPerson = true,
    this.underDayHeader = false,
  });

  final Transaction transaction;
  final EdgeInsetsGeometry? margin;

  /// Whether the row sits under a heading that names its day, so that the
  /// closed row shows the time alone.
  final bool underDayHeader;

  /// Whether the party's sheet offers to open its person. Off on the
  /// person's own page.
  final bool canOpenPerson;

  @override
  State<TransactionListItem> createState() => _TransactionListItemState();
}

class _TransactionListItemState extends State<TransactionListItem> {
  bool _isExpanded = false;

  Transaction get _txn => widget.transaction;

  /// The person's name, or the party text when the user has not named or
  /// merged that spelling. The details keep the party text.
  String _title(BuildContext context) {
    final party = _txn.party;
    if (party.trim().isNotEmpty) {
      // Nullable, so that a card without the cubit above it shows the text.
      return context.select<PersonNamesCubit?, String>(
          (names) => names?.nameFor(party) ?? party);
    }
    if (_txn.tags.isNotEmpty) return Fmt.capitalizeAll(_txn.tags);
    return 'Untagged';
  }

  void _toggle() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: widget.margin ?? AppSpacing.rowGapInsets,
      child: _card(context),
    );
  }

  /// The card, closed or open. Each part animates between the two.
  Widget _card(BuildContext context) {
    final type = context.type;
    final flow = _Flow.of(_txn.kind);
    final look = _lookOf(context, flow);
    final ink = look.ink;
    final tag = _txn.tags.isEmpty ? null : _txn.tags.first;
    final kindLabel = Fmt.capitalize(_txn.kind.name);
    final kindStyle =
        type.label.copyWith(color: ink, fontWeight: FontWeight.w700);
    final figure = '${flow.sign}'
        '${Fmt.money(_txn.amount, decimals: _isExpanded ? 2 : 0)}';
    // Under a day heading, the time alone. The details give the full date.
    final when = widget.underDayHeader
        ? Fmt.time(_txn.date)
        : Fmt.dayMonthTime(_txn.date);
    final tabWidth = NotchedTabCard.tabWidthFor(kindLabel, kindStyle);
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
            right: _isExpanded ? _iconSpaceOpen : _iconSpace,
          ),
          child: Row(
            children: [
              Flexible(
                child: Text(
                  _title(context),
                  style: type.bodyStrong.copyWith(color: ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Both texts can shrink, so that a narrow card never overflows.
              Flexible(
                child: Text(
                  ' - $when',
                  // A value, so mono, like the amount under it.
                  style: type.monoSmall.copyWith(color: look.muted),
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
                // Closed: the list size, in whole rupees. Open: the large
                // figure, with the paise.
                child: AnimatedDefaultTextStyle(
                  duration: AppDuration.normal,
                  curve: Curves.fastOutSlowIn,
                  style: type.amount.copyWith(
                    color: ink,
                    fontSize: _isExpanded ? _figureSize : null,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                  child: Text(figure, maxLines: 1),
                ),
              ),
            ),
            SizedBox(width: notchReach),
          ],
        ),
      ],
    );

    final cardContent = InkWell(
          onTap: _toggle,
          child: Stack(
            children: [
              // Closed: tilted, and cut off by the top and right edges. Open:
              // upright, and wholly inside the top-right corner.
              AnimatedPositioned(
                duration: AppDuration.normal,
                curve: Curves.fastOutSlowIn,
                top: _isExpanded ? _openIconTop : _rowIconTop,
                right: _isExpanded ? _openIconInset : -_rowIconBleed,
                child: AnimatedRotation(
                  duration: AppDuration.normal,
                  curve: Curves.fastOutSlowIn,
                  turns: _isExpanded ? 0 : -_iconTiltTurns,
                  child: Icon(
                      tag == null
                          ? Icons.sell_outlined
                          : TagHelper.getIconForTag(tag),
                      size: _rowIconSize,
                      color: look.icon),
                ),
              ),
              AnimatedPadding(
                duration: AppDuration.normal,
                curve: Curves.fastOutSlowIn,
                padding: _isExpanded
                    ? const EdgeInsets.all(AppSpacing.lg)
                    : const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg, vertical: AppSpacing.md),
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
                              child: _Details(
                                transaction: _txn,
                                look: look,
                                canOpenPerson: widget.canOpenPerson,
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    // The card, with the kind in the notch's tab. [open] follows the swipe
    // row, from 0 to 1.
    Widget shell({required double open}) => NotchedTabCard(
          fill: look.fill,
          edge: look.edge,
          label: kindLabel,
          labelStyle: kindStyle,
          onTapTab: _toggle,
          open: open,
          child: cardContent,
        );

    // Outside a swipe row (for example on the card detail screen) there is
    // no slide to follow.
    final slide = Slidable.of(context)?.animation;
    return slide == null
        ? shell(open: 0)
        : AnimatedBuilder(
            animation: slide,
            builder: (context, _) => shell(
              open: (slide.value / _shapeSettlesAt).clamp(0.0, 1.0),
            ),
          );
  }
}

/// A "DETAILS" label, then label and value rows split by hairlines, then the
/// original SMS.
class _Details extends StatelessWidget {
  const _Details({
    required this.transaction,
    required this.look,
    required this.canOpenPerson,
  });

  final Transaction transaction;
  final _Look look;
  final bool canOpenPerson;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final type = context.type;
    final party = t.party.trim();
    final note = t.note?.trim() ?? '';
    final sms = t.smsBody?.trim() ?? '';
    final showSms = context.watch<DeveloperModeCubit>().state;
    final partyLabel = Fmt.partyLabel(isInflow: t.isInflow);
    // Only where the people can be read: the app, not every test. A party
    // of symbols only, such as "-", is never a person, so it has no link.
    final canMatch = normaliseParty(party).isNotEmpty &&
        context.read<PayeeRepository?>() != null;
    final rows = <(String, String)>[
      ('Date', Fmt.fullDateTime(t.date)),
      if (party.isNotEmpty) (partyLabel, party),
      if (t.tags.isNotEmpty) ('Tags', Fmt.capitalizeAll(t.tags)),
      if (t.group.isNotEmpty) ('Group', Fmt.capitalizeAll(t.group)),
      ('Source', t.isAutoImported ? 'From SMS' : 'Added manually'),
      // The values parsed from the SMS; manual entries have none.
      if (t.bank != null) ('Bank', t.bank!),
      if (t.accountLast4 != null) ('Account', '$_masked${t.accountLast4}'),
      if (t.cardLast4 != null) ('Card', '$_masked${t.cardLast4}'),
      if (t.balanceAfter != null) ('Balance after', Fmt.money(t.balanceAfter!)),
      // Not "Sender": on an inflow, that labels the party row.
      if (showSms && t.sender != null) ('SMS sender', t.sender!),
      if (note.isNotEmpty) ('Note', note),
    ];
    final label = type.label.copyWith(color: look.muted);
    Text valueText(String value) => Text(
          value,
          textAlign: TextAlign.right,
          style:
              type.body.copyWith(color: look.ink, fontWeight: FontWeight.w600),
        );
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
          Text('Details', style: label),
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
                  // The party is a link to its person.
                  child: canMatch && name == partyLabel
                      ? InkWell(
                          onTap: () => showPartySheet(context, party,
                              canOpen: canOpenPerson),
                          borderRadius: AppRadius.smAll,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(child: valueText(value)),
                              Icon(Icons.chevron_right,
                                  size: AppIconSize.md, color: look.muted),
                            ],
                          ),
                        )
                      : valueText(value),
                ),
              ],
            ),
            hairline,
          ],
          // Only auto-imported records carry the SMS they were parsed from,
          // and only developer mode shows it.
          if (showSms && t.isAutoImported && sms.isNotEmpty) ...[
            AppSpacing.gapSm,
            Text('Original SMS', style: label),
            AppSpacing.gapXs,
            Text(sms, style: type.small.copyWith(color: look.ink)),
          ],
        ],
      ),
    );
  }
}
