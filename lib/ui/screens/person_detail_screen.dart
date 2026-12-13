import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/ui/utils/action_toast.dart';
import 'package:fynans/adapters/blocs/people/people_cubit.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_widgets.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/person_actions.dart';
import 'package:fynans/ui/widgets/person_card.dart';
import 'package:fynans/ui/widgets/person_edit_sheet.dart';

/// One person: a card with its type, name, totals and spellings, then its
/// transactions. The card's Edit tab opens one sheet for every change.
///
/// The person is found by one of its spellings: renaming or merging can
/// change its key, but not its spellings.
class PersonDetailScreen extends StatefulWidget {
  const PersonDetailScreen({super.key, required this.anchorAlias});

  final String anchorAlias;

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  /// The spelling that finds the person. An edit can split it off.
  late String _anchor = widget.anchorAlias;

  Future<void> _edit(Person r) async {
    final cubit = context.read<PeopleCubit>();
    final edit = await showModalBottomSheet<PersonEdit>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PersonEditSheet(person: r),
    );
    if (edit == null) return;
    if (edit.removed.contains(_anchor)) {
      final kept = r.aliases.difference(edit.removed);
      setState(() => _anchor =
          kept.isNotEmpty ? kept.first : normaliseParty(edit.added.first));
    }
    if (!mounted) return;
    await runWithToast(ScaffoldMessenger.of(context), () => cubit.edit(r, edit),
        failed: 'The changes could not be saved. Try again.');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeopleCubit, PeopleState>(
      builder: (context, state) {
        final r =
            state.people.where((x) => x.aliases.contains(_anchor)).firstOrNull;
        if (r == null) {
          // Its spelling was split off into another person.
          return Scaffold(
            appBar: AppBar(),
            body: const AppEmptyState(
              icon: Icons.person_off_outlined,
              title: 'This person changed',
              message: 'Go back to see the updated list.',
            ),
          );
        }
        final cubit = context.read<PeopleCubit>();
        final transactions = state.transactionsByKey[r.key] ?? const [];
        return Scaffold(
          appBar: AppBar(
            actions: [
              IconButton(
                icon: Icon(r.pinned ? Icons.push_pin : Icons.push_pin_outlined),
                tooltip: r.pinned ? 'Unpin' : 'Pin',
                // The icon shows the result; a toast only if it fails.
                onPressed: () => runWithToast(ScaffoldMessenger.of(context),
                    () => cubit.setPinned(r, !r.pinned),
                    failed: 'The pin could not be changed. Try again.'),
              ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.pageInsets,
            children: [
              PersonCard(person: r, onEdit: () => _edit(r)),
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

/// The person's transactions: the first [_shown], then the rest behind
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
    // Opening one row closes the row that is open.
    return SlidableAutoCloseBehavior(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...withDayHeaders(
          hidden > 0 ? all.take(_shown).toList() : all,
          // Slides to Edit, Delete and Cancel. Already on the person's page:
          // no way to open it again.
          (t) => TransactionSwipeRow(
            key: ValueKey(t.id),
            transaction: t,
            overhang: 0,
            canOpenPerson: false,
            underDayHeader: true,
          ),
        ),
        if (hidden > 0)
          TextButton(
            onPressed: () => setState(() => _showAll = true),
            child: Text('Show more ($hidden)'),
          ),
      ],
    ));
  }
}
