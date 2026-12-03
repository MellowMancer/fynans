import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/adapters/blocs/transaction/transaction_cubit.dart';
import 'package:fynans/adapters/blocs/transaction/transaction_state.dart';
import 'package:fynans/entities/hierarchy_node.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';

/// Flat, date-ordered list for the simple view.
class SimpleTransactionListView extends StatelessWidget {
  const SimpleTransactionListView({
    super.key,
    required this.currentMonth,
    this.header,
  });

  final DateTime currentMonth;

  /// Scrolls away with the content rather than staying pinned.
  final Widget? header;

  // Opening one row closes the row that is open.
  @override
  Widget build(BuildContext context) =>
      SlidableAutoCloseBehavior(child: _list(context));

  /// Gives an item the left gutter that the list leaves out for the rows.
  static Widget _inGutter(Widget child) => Padding(
        padding: const EdgeInsets.only(left: AppSpacing.gutter),
        child: child,
      );

  Widget _list(BuildContext context) {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        final transactions =
            state is TransactionLoadSuccess ? state.transactions : null;
        final failure = state is TransactionLoadFailure ? state.error : null;
        final leading = header == null ? 0 : 1;

        // One body slot is used for the loading/empty placeholder so the header
        // stays on screen while the month reloads.
        final bodyCount =
            transactions == null || transactions.isEmpty ? 1 : transactions.length;

        return ListView.builder(
          // No left padding: a transaction row reaches the screen edge, so
          // that its card can slide off the screen. Every other item keeps
          // the gutter through _inGutter.
          padding: AppSpacing.pageInsets.copyWith(left: 0),
          itemCount: leading + bodyCount,
          itemBuilder: (context, index) {
            if (header != null && index == 0) {
              return _inGutter(Padding(
                padding: AppSpacing.headerGapInsets,
                child: header,
              ));
            }

            if (failure != null) {
              // Rendered as a body row, not in place of the whole list, so the
              // month pager above stays mounted and can retrigger a fetch.
              return _inGutter(Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxl),
                child: AppErrorView(
                  title: 'Could not load transactions',
                  message: failure,
                  onRetry: () => context
                      .read<TransactionCubit>()
                      .fetchTransactionsForMonth(currentMonth),
                ),
              ));
            }
            if (transactions == null) {
              return _inGutter(const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxxl),
                child: AppLoading(),
              ));
            }
            if (transactions.isEmpty) {
              return _inGutter(const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xxl),
                child: AppEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions this month',
                  message:
                      'Imported bank SMS and anything you add will appear here.',
                ),
              ));
            }

            return TransactionSwipeRow(
                transaction: transactions[index - leading]);
          },
        );
      },
    );
  }
}

/// Grouped tree for the advanced view.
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
        if (nodes.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: AppSpacing.xxxl),
            child: AppEmptyState(
              icon: Icons.filter_alt_outlined,
              title: 'Nothing matches these filters',
              message: 'Try clearing a filter or picking another range.',
            ),
          );
        }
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
