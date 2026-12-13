import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';

/// How many rows start later than the one above them. Rows below this one
/// come in with it, so a long list does not keep the user waiting.
const _kStaggeredRows = 8;

/// How much later each staggered row starts, as a share of the arrival.
const _kStaggerStep = 0.06;

/// How long one row takes to come in, as a share of the arrival.
const _kRowShare = 0.5;

/// How far a row rises as it comes in.
const _kRowRise = AppSpacing.lg;

/// How the rows of a list come and go. [arrival] runs from 0 to 1 to bring
/// them in, one after another. [exit] runs from 1 to 0 to take them out, all
/// together. Each one starts from what the other left on screen.
typedef RowMotion = ({Animation<double> arrival, Animation<double> exit});

/// Moves [child] with [motion]: it fades in and rises into place, a little
/// after the row before it, so the rows of a list arrive top to bottom. On
/// the exit, it fades and sinks.
class StaggeredEntrance extends StatelessWidget {
  const StaggeredEntrance({
    super.key,
    required this.motion,
    required this.index,
    required this.child,
  });

  final RowMotion motion;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = index.clamp(0, _kStaggeredRows) * _kStaggerStep;
    final arrival =
        Interval(start, start + _kRowShare, curve: Curves.easeOutCubic);
    return AnimatedBuilder(
      animation: Listenable.merge([motion.arrival, motion.exit]),
      child: child,
      builder: (context, child) {
        // The exit is linear here, so that it can follow a finger.
        final shown =
            arrival.transform(motion.arrival.value) * motion.exit.value;
        return Opacity(
          opacity: shown,
          child: Transform.translate(
            offset: Offset(0, (1 - shown) * _kRowRise),
            child: child,
          ),
        );
      },
    );
  }
}

/// [child] through [StaggeredEntrance], or as it is without [motion].
Widget _enter(RowMotion? motion, int index, Widget child) => motion == null
    ? child
    : StaggeredEntrance(motion: motion, index: index, child: child);

/// Flat, date-ordered list, for the view with no grouping.
class FlatTransactionList extends StatelessWidget {
  const FlatTransactionList({
    super.key,
    required this.transactions,
    this.header,
    this.motion,
  });

  final List<Transaction> transactions;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  /// Brings the rows in and takes them out. The header does not move.
  final RowMotion? motion;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list());

  /// Gives an item the left gutter that the list leaves out for the rows.
  static Widget _inGutter(Widget child) => Padding(
        padding: const EdgeInsets.only(left: AppSpacing.gutter),
        child: child,
      );

  Widget _list() {
    final leading = header == null ? 0 : 1;

    return ListView.builder(
      // No left padding: a transaction row reaches the screen edge, so that
      // its card can slide off the screen. Every other item keeps the gutter
      // through _inGutter.
      padding: AppSpacing.pageInsets.copyWith(left: 0),
      itemCount: leading + (transactions.isEmpty ? 1 : transactions.length),
      itemBuilder: (context, index) {
        if (header != null && index == 0) {
          return _inGutter(Padding(
            padding: AppSpacing.headerGapInsets,
            child: header,
          ));
        }
        final row = index - leading;
        if (transactions.isEmpty) {
          return _enter(motion, row, _inGutter(_noTransactions));
        }
        final swipeRow = TransactionSwipeRow(
            transaction: transactions[row], underDayHeader: true);
        return _enter(
          motion,
          row,
          startsDay(transactions, row)
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _inGutter(DayHeader(transactions[row].date)),
                    swipeRow,
                  ],
                )
              : swipeRow,
        );
      },
    );
  }
}

/// Whether [transactions] (newest first) starts a new day at [index].
bool startsDay(List<Transaction> transactions, int index) {
  if (index == 0) return true;
  final a = transactions[index].date;
  final b = transactions[index - 1].date;
  return a.year != b.year || a.month != b.month || a.day != b.day;
}

/// [transactions] built by [row], with a [DayHeader] before each new day.
List<Widget> withDayHeaders(
  List<Transaction> transactions,
  Widget Function(Transaction transaction) row,
) =>
    [
      for (var i = 0; i < transactions.length; i++) ...[
        if (startsDay(transactions, i)) DayHeader(transactions[i].date),
        row(transactions[i]),
      ],
    ];

/// The heading over one day's transactions: Today, Yesterday, or the date.
class DayHeader extends StatelessWidget {
  const DayHeader(this.date, {super.key});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Text(Fmt.dayHeading(date, DateTime.now()),
          style: context.type.bodyStrong),
    );
  }
}

/// The empty state of both lists.
const _noTransactions = Padding(
  padding: EdgeInsets.only(top: AppSpacing.xxxl),
  child: AppEmptyState(
    icon: Icons.receipt_long_outlined,
    title: 'No transactions',
    message: 'Pick another range or clear a filter.',
  ),
);

/// Grouped tree, for the view with a grouping.
class HierarchicalTransactionList extends StatelessWidget {
  const HierarchicalTransactionList({
    super.key,
    required this.nodes,
    this.header,
    this.motion,
  });

  final List<HierarchyNode> nodes;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  /// Brings the groups in and takes them out. The header does not move.
  final RowMotion? motion;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list(context));

  Widget _list(BuildContext context) {
    final leading = header == null ? 0 : 1;

    return ListView.builder(
      padding: AppSpacing.pageInsets,
      itemCount: leading + (nodes.isEmpty ? 1 : nodes.length),
      // A group keeps its open or closed state when it moves to another
      // place, for example in the next month, where the totals differ.
      findChildIndexCallback: (key) {
        if (key is! ValueKey<String>) return null;
        final i = nodes.indexWhere((n) => n.name == key.value);
        return i < 0 ? null : leading + i;
      },
      itemBuilder: (context, index) {
        if (header != null && index == 0) {
          return Padding(
            padding: AppSpacing.headerGapInsets,
            child: header,
          );
        }
        final row = index - leading;
        if (nodes.isEmpty) return _enter(motion, row, _noTransactions);
        final node = nodes[row];
        return KeyedSubtree(
          key: ValueKey(node.name),
          child: _enter(motion, row, HierarchyNodeTile(node: node)),
        );
      },
    );
  }
}

/// The size of a group's name in the advanced view.
const _groupTitleSize = 13.0;

/// The width of the guide line down the left of an open group.
const _guideWidth = 2.0;

/// One node of the grouping tree; recurses for its children.
class HierarchyNodeTile extends StatefulWidget {
  const HierarchyNodeTile({super.key, required this.node});

  final HierarchyNode node;

  @override
  State<HierarchyNodeTile> createState() => _HierarchyNodeTileState();
}

class _HierarchyNodeTileState extends State<HierarchyNodeTile> {
  /// Drives the [-] / [+] marker. A group with one child starts open.
  late bool _expanded = widget.node.children.length == 1;

  @override
  Widget build(BuildContext context) {
    final node = widget.node;
    final isLeaf = node.children.isEmpty;
    final total = node.summary.total;
    final colors = context.colors;
    // A closed group ends in a hairline, like a row of figures. An open group
    // has its guide line instead.
    final rule = Border(
      bottom: BorderSide(color: colors.border, width: AppHairline.thickness),
    );

    return Theme(
      // Strip the default expansion divider lines.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: _expanded,
        onExpansionChanged: (open) => setState(() => _expanded = open),
        // A text marker for now, in place of the chevron.
        leading: Text(
          _expanded ? '[-]' : '[+]',
          style: context.type.label
              .copyWith(color: colors.ink, fontWeight: FontWeight.w700),
        ),
        showTrailingIcon: false,
        tilePadding: EdgeInsets.zero,
        collapsedShape: rule,
        shape: const Border(),
        // A section label, like the reference's "QUESTIONS": the name in
        // bold spaced capitals, the count beside it, the total at the right.
        title: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      Fmt.capitalize(node.name),
                      style: context.type.label.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: _groupTitleSize,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Text('${node.transactionCount}', style: context.type.label),
                ],
              ),
            ),
            AppSpacing.hGapSm,
            MoneyText(
              total,
              tone: total > 0 ? MoneyTone.positive : MoneyTone.neutral,
              style: context.type.amountSmall
                  .copyWith(fontWeight: FontWeight.w700),
              signed: true,
            ),
          ],
        ),
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                // Ink, like the cards' text, so the line reads as structure.
                left: BorderSide(color: colors.ink, width: _guideWidth),
              ),
            ),
            child: Padding(
              // Each card keeps a row gap below it, so the guide line runs
              // past the last card. The same gap above keeps it even.
              padding: EdgeInsets.only(
                left: AppSpacing.sm,
                top: isLeaf ? AppSpacing.rowGap : 0,
              ),
              child: Column(
                children: isLeaf
                    ? [
                        for (final t in node.transactions)
                          // No overhang: the card is cut off at the guide
                          // line when it slides.
                          TransactionSwipeRow(transaction: t, overhang: 0),
                      ]
                    : [
                        for (final child in node.children)
                          HierarchyNodeTile(
                              key: ValueKey(child.name), node: child),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
