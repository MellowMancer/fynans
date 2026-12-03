import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';

/// Flat, date-ordered list, for the view with no grouping.
class FlatTransactionList extends StatelessWidget {
  const FlatTransactionList({
    super.key,
    required this.transactions,
    this.header,
  });

  final List<Transaction> transactions;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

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
        if (transactions.isEmpty) return _inGutter(_noTransactions);
        return TransactionSwipeRow(transaction: transactions[index - leading]);
      },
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
  });

  final List<HierarchyNode> nodes;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list(context));

  Widget _list(BuildContext context) {
    final leading = header == null ? 0 : 1;

    return ListView.builder(
      padding: AppSpacing.pageInsets,
      itemCount: leading + (nodes.isEmpty ? 1 : nodes.length),
      itemBuilder: (context, index) {
        if (header != null && index == 0) {
          return Padding(
            padding: AppSpacing.headerGapInsets,
            child: header,
          );
        }
        if (nodes.isEmpty) return _noTransactions;
        return HierarchyNodeTile(node: nodes[index - leading]);
      },
    );
  }
}

/// The size of a group's name in the advanced view.
const _groupTitleSize = 13.0;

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
                      node.name.toUpperCase(),
                      style: context.type.label.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: _groupTitleSize,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Text('${node.transactionCount}',
                      style: context.type.label),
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
                left: BorderSide(color: colors.ink, width: 2),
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
                          HierarchyNodeTile(node: child),
                      ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
