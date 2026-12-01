import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

/// One recipient: name, type, pin, spellings and transactions. A scaffold,
/// to be designed later.
///
/// The recipient is found by [anchorAlias], one of its spellings: renaming
/// or merging can change its key, but not its spellings.
class RecipientDetailScreen extends StatelessWidget {
  const RecipientDetailScreen({super.key, required this.anchorAlias});

  final String anchorAlias;

  Future<void> _rename(BuildContext context, Recipient r) async {
    final cubit = context.read<RecipientsCubit>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _TextDialog(title: 'Rename', initial: r.name),
    );
    if (name != null) await cubit.rename(r, name);
  }

  Future<void> _addSpelling(BuildContext context, Recipient r) async {
    final cubit = context.read<RecipientsCubit>();
    final spelling = await showDialog<String>(
      context: context,
      builder: (_) => const _TextDialog(title: 'Add spelling'),
    );
    if (spelling != null) await cubit.addSpelling(r, spelling);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipientsCubit, RecipientsState>(
      builder: (context, state) {
        final r = state.recipients
            .where((x) => x.aliases.contains(anchorAlias))
            .firstOrNull;
        if (r == null) {
          // Its spelling was split off into another recipient.
          return Scaffold(
            appBar: AppBar(),
            body: const AppEmptyState(
              icon: Icons.person_off_outlined,
              title: 'This recipient changed',
              message: 'Go back to see the updated list.',
            ),
          );
        }
        final cubit = context.read<RecipientsCubit>();
        final transactions = state.transactionsByKey[r.key] ?? const [];
        return Scaffold(
          appBar: AppBar(
            title: Text(r.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Rename',
                onPressed: () => _rename(context, r),
              ),
              IconButton(
                icon: Icon(r.pinned ? Icons.push_pin : Icons.push_pin_outlined),
                tooltip: r.pinned ? 'Unpin' : 'Pin',
                onPressed: () => cubit.setPinned(r, !r.pinned),
              ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              Text(
                'Spent ${Fmt.money(r.spent)} · received '
                '${Fmt.money(r.received)}',
                style: context.type.body,
              ),
              AppSpacing.gapMd,
              const AppSectionLabel('Type'),
              AppSpacing.gapSm,
              // Sized to its labels, not stretched by the list.
              Align(
                alignment: Alignment.centerLeft,
                child: AppSegmented<RecipientType>(
                  value: r.type,
                  onChanged: (t) => cubit.setType(r, t),
                  segments: const [
                    AppSegment(value: RecipientType.person, label: 'Person'),
                    AppSegment(value: RecipientType.merchant, label: 'Merchant'),
                    AppSegment(value: RecipientType.unsorted, label: 'Unsorted'),
                  ],
                ),
              ),
              AppSpacing.gapLg,
              const AppSectionLabel('Spellings'),
              AppSpacing.gapSm,
              _SpellingsTable(
                aliases: r.aliases,
                // Only a merged recipient has spellings to split off.
                onSplitOff: r.aliases.length > 1 ? cubit.splitOff : null,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add spelling'),
                  onPressed: () => _addSpelling(context, r),
                ),
              ),
              AppSpacing.gapLg,
              AppSectionLabel('Transactions (${transactions.length})'),
              AppSpacing.gapSm,
              _Transactions(transactions: transactions),
            ],
          ),
        );
      },
    );
  }
}

/// A one-field dialog that returns the text on Save. It owns its text
/// controller, so that the controller lives until the dialog has finished
/// closing: the field still builds during that animation.
class _TextDialog extends StatefulWidget {
  const _TextDialog({required this.title, this.initial = ''});

  final String title;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(controller: _controller, autofocus: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

/// The recipient's transactions: the first [_shown], then the rest behind
/// "Show more".
class _Transactions extends StatefulWidget {
  const _Transactions({required this.transactions});

  final List<Transaction> transactions;

  @override
  State<_Transactions> createState() => _TransactionsState();
}

class _TransactionsState extends State<_Transactions> {
  static const _shown = 5;

  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final all = widget.transactions;
    final hidden = _showAll ? 0 : all.length - _shown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final t in hidden > 0 ? all.take(_shown) : all)
          TransactionListItem(transaction: t),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _showAll = true),
            child: Text('Show more ($hidden)'),
          ),
      ],
    );
  }
}

/// The spellings in a rounded grey table, one per row, split by hairlines.
class _SpellingsTable extends StatelessWidget {
  const _SpellingsTable({required this.aliases, this.onSplitOff});

  final Set<String> aliases;

  /// Splits a spelling off. Null hides the button.
  final void Function(String alias)? onSplitOff;

  /// The opacity of the lines between rows, as in a transaction's details.
  static const _lineAlpha = 0.25;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.quietFill,
        borderRadius: AppRadius.smAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, alias) in aliases.indexed) ...[
            if (i > 0)
              AppHairline(
                height: 1,
                color: colors.ink.withValues(alpha: _lineAlpha),
              ),
            ListTile(
              dense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              title: Text(alias, style: context.type.body),
              trailing: onSplitOff == null
                  ? null
                  : TextButton(
                      onPressed: () => onSplitOff!(alias),
                      child: const Text('Split off'),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
