import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/recipient_actions.dart';
import 'package:fynans/ui/widgets/recipient_card.dart';
import 'package:fynans/ui/widgets/recipient_edit_sheet.dart';

/// One recipient: a card with its type, name, totals and spellings, then its
/// transactions. The card's Edit tab opens one sheet for every change.
///
/// The recipient is found by one of its spellings: renaming or merging can
/// change its key, but not its spellings.
class RecipientDetailScreen extends StatefulWidget {
  const RecipientDetailScreen({super.key, required this.anchorAlias});

  final String anchorAlias;

  @override
  State<RecipientDetailScreen> createState() => _RecipientDetailScreenState();
}

class _RecipientDetailScreenState extends State<RecipientDetailScreen> {
  /// The spelling that finds the recipient. An edit can split it off.
  late String _anchor = widget.anchorAlias;

  Future<void> _edit(Recipient r) async {
    final cubit = context.read<RecipientsCubit>();
    final edit = await showModalBottomSheet<RecipientEdit>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RecipientEditSheet(recipient: r),
    );
    if (edit == null) return;
    if (edit.removed.contains(_anchor)) {
      final kept = r.aliases.difference(edit.removed);
      setState(() => _anchor =
          kept.isNotEmpty ? kept.first : normaliseParty(edit.added.first));
    }
    await cubit.edit(r, edit);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipientsCubit, RecipientsState>(
      builder: (context, state) {
        final r = state.recipients
            .where((x) => x.aliases.contains(_anchor))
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
            actions: [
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
              RecipientCard(recipient: r, onEdit: () => _edit(r)),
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
          // Already on the recipient's page: no way to open it again.
          TransactionListItem(transaction: t, canOpenRecipient: false),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _showAll = true),
            child: Text('Show more ($hidden)'),
          ),
      ],
    );
  }
}
