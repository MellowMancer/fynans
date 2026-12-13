import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/add_transaction_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/ui/theme/app_typography.dart';

/// The group of rows that close each other: when one row opens, the open row
/// closes. Needs a [SlidableAutoCloseBehavior] above the list.
const transactionSwipeGroup = 'transactions';

/// A transaction row whose card slides left, over three buttons: Edit,
/// Delete and Cancel. Delete asks for confirmation before it deletes the row.
///
/// The card slides past the page gutter and off the screen. The buttons lie
/// under the card, and join its rounded right edge without a gap.
class TransactionSwipeRow extends StatefulWidget {
  const TransactionSwipeRow({
    super.key,
    required this.transaction,
    this.overhang = AppSpacing.gutter,
    this.margin = AppSpacing.rowGapInsets,
    this.canOpenPerson = true,
    this.underDayHeader = false,
  });

  final Transaction transaction;

  /// How far the slide area reaches left of the card. The card slides into
  /// this space: in the simple list it is the page gutter, so the card slides
  /// off the screen edge.
  final double overhang;

  /// The space around the slide area. It is outside the slide, so that the
  /// buttons are as tall as the card.
  final EdgeInsets margin;

  /// See [TransactionListItem.canOpenPerson].
  final bool canOpenPerson;

  /// See [TransactionListItem.underDayHeader].
  final bool underDayHeader;

  /// Shown if the repository cannot delete the row.
  static const deleteFailedMessage =
      'The transaction could not be deleted. Try again.';

  /// The toast after a delete; its Undo action saves the row again.
  static const deletedMessage = 'Transaction deleted';

  /// Shown if Undo cannot save the row again.
  static const restoreFailedMessage = 'The transaction could not be restored.';

  @override
  State<TransactionSwipeRow> createState() => _TransactionSwipeRowState();
}

class _TransactionSwipeRowState extends State<TransactionSwipeRow>
    with SingleTickerProviderStateMixin {
  /// The row's actions for a screen reader, the same as its buttons.
  static const _editAction = CustomSemanticsAction(label: 'Edit');
  static const _deleteAction = CustomSemanticsAction(label: 'Delete');

  /// The part of the slide area that the buttons cover when the row is open.
  static const _openExtent = 0.5;

  late final SlidableController _controller = SlidableController(this);

  Transaction get _transaction => widget.transaction;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The edit action follows the theme. On light, it is dark grey beside a
    // money-out card and yellow beside the others. On dark, the money-out
    // card is near-black, so the two swap: yellow beside it, dark grey beside
    // the others.
    final besideOutflow =
        transactionCardFill(context, _transaction.kind) == colors.outflowFill;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final yellowEdit = besideOutflow == dark;
    final editFill = yellowEdit ? colors.highlight : colors.onFillMuted;
    final editIcon = yellowEdit ? colors.onFill : colors.highlight;
    return Padding(
      padding: widget.margin,
      // A screen reader cannot swipe, and the slide package adds no
      // semantics, so the row offers the same actions in TalkBack's menu.
      child: Semantics(
        customSemanticsActions: {
          _editAction: () => _edit(context),
          _deleteAction: () => _confirmAndDelete(context),
        },
        child: Slidable(
          key: ValueKey(_transaction.id),
          controller: _controller,
          groupTag: transactionSwipeGroup,
          endActionPane: ActionPane(
            motion: const BehindMotion(),
            extentRatio: _openExtent,
            children: [
              SlidableAction(
                onPressed: (_) => _edit(context),
                icon: Icons.edit_outlined,
                backgroundColor: editFill,
                foregroundColor: editIcon,
              ),
              SlidableAction(
                onPressed: (_) => _confirmAndDelete(context),
                icon: Icons.delete_outline_rounded,
                // Red stays reserved for danger, and deleting is one.
                backgroundColor: colors.danger,
                foregroundColor: colors.canvas,
              ),
              SlidableAction(
                // The action closes the row after any tap, so Cancel needs no
                // work of its own.
                onPressed: (_) {},
                icon: Icons.close_rounded,
                // The quiet grey of a "money moved" card.
                backgroundColor: colors.quietFill,
                foregroundColor: colors.inkSecondary,
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(left: widget.overhang),
            child: TransactionListItem(
              transaction: _transaction,
              margin: EdgeInsets.zero,
              canOpenPerson: widget.canOpenPerson,
              underDayHeader: widget.underDayHeader,
            ),
          ),
        ),
      ),
    );
  }

  void _edit(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddTransactionScreen(editing: _transaction),
        ),
      );

  Future<void> _confirmAndDelete(BuildContext context) async {
    final repository = context.read<TransactionRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDeleteDialog(transaction: _transaction),
    );
    if (confirmed != true) return;
    // The row leaves the list, so the toast keeps its own copy.
    final deleted = _transaction;
    try {
      // The live list re-emits on the delete, so no refetch is needed.
      await repository.deleteTransaction(deleted);
    } catch (_) {
      // Keep the message plain: the error text can contain SQL and the row.
      messenger.showSnackBar(
        const SnackBar(content: Text(TransactionSwipeRow.deleteFailedMessage)),
      );
      return;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text(TransactionSwipeRow.deletedMessage),
        // With an action, a toast stays until closed unless told otherwise.
        persist: false,
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => _restore(repository, messenger, deleted),
        ),
      ));
  }

  /// Saves [deleted] again. It gets a new id; nothing refers to the old one.
  static Future<void> _restore(
    TransactionRepository repository,
    ScaffoldMessengerState messenger,
    Transaction deleted,
  ) async {
    try {
      await repository.saveTransaction(deleted);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(TransactionSwipeRow.restoreFailedMessage)),
      );
    }
  }
}

/// Asks the user to confirm the delete. Returns true to delete.
class _ConfirmDeleteDialog extends StatelessWidget {
  const _ConfirmDeleteDialog({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    return AlertDialog(
      title: const Text('Delete this transaction?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The details in a card like the row that the user slid.
          AppCard(
            background: context.colors.surfaceMuted,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Green in, plain ink out, with the row's sign.
                MoneyText(
                  t.isInflow ? t.amount : -t.amount,
                  tone: t.isInflow ? MoneyTone.positive : MoneyTone.neutral,
                  signed: t.isInflow,
                ),
                AppSpacing.gapMd,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (t.party.trim().isNotEmpty)
                      Text(
                        t.party,
                        style: context.type.bodyStrong,
                        overflow: TextOverflow.ellipsis,
                      ),
                    AppSpacing.gapXxs,
                    MonoText.small(Fmt.fullDate(t.date)),
                  ],
                ),
              ],
            ),
          ),
          AppSpacing.gapLg,
          const Text('You cannot undo this.'),
        ],
      ),
      // Cancel, then the action on the right, as in every dialog.
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: context.colors.danger),
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
