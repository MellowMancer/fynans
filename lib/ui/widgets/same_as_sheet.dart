import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/people/people_cubit.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/screens/person_detail_screen.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/utils/person_icons.dart';
import 'package:fynans/ui/widgets/common/common.dart';

/// What a transaction's [party] is: its person's name and transactions,
/// with a way to open the person, or to say that the party is the same as
/// another person. Opened by tapping the party in a transaction's details.
///
/// [canOpen] off hides "Open in People", as on the person's own page.
Future<void> showPartySheet(
  BuildContext context,
  String party, {
  bool canOpen = true,
}) {
  final transactions = context.read<TransactionRepository>();
  final payees = context.read<PayeeRepository>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxHeight: 560),
    builder: (_) => BlocProvider(
      create: (_) => PeopleCubit(transactions, payees)..load(),
      child: _PartySheet(
        party: party.trim(),
        // The page has its own cubit: the sheet's closes with the sheet.
        onOpen: !canOpen
            ? null
            : (alias) => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => PeopleCubit(transactions, payees)..load(),
              child: PersonDetailScreen(anchorAlias: alias),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The party's person and its two actions, or, once "Same as another…"
/// is chosen, the list to pick that person from.
class _PartySheet extends StatefulWidget {
  const _PartySheet({required this.party, required this.onOpen});

  final String party;

  /// Opens the person that has the spelling it is given. Null hides the
  /// action.
  final ValueChanged<String>? onOpen;

  @override
  State<_PartySheet> createState() => _PartySheetState();
}

class _PartySheetState extends State<_PartySheet> {
  bool _matching = false;

  @override
  Widget build(BuildContext context) {
    if (_matching) return _SameAsSheet(party: widget.party);
    final state = context.watch<PeopleCubit>().state;
    // Found by spelling: a stored person's own name is not an alias.
    final r = state.people
        .where((x) => x.spellings.contains(widget.party))
        .firstOrNull;
    if (r == null) {
      return const SizedBox(height: 160, child: AppLoading());
    }
    final count = transactionCountText(r.count);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.name, style: context.type.h2),
                AppSpacing.gapXs,
                Text(
                  r.name == widget.party
                      ? count
                      : '$count · here as "${widget.party}"',
                  style: context.type.small,
                ),
              ],
            ),
          ),
          AppSpacing.gapMd,
          if (widget.onOpen case final onOpen?)
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              leading: Icon(personTypeIcon(r.type)),
              title: Text('Open in People', style: context.type.bodyStrong),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                onOpen(r.aliases.first);
              },
            ),
          ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            leading: const Icon(Icons.call_merge),
            title: Text('Same as another…', style: context.type.bodyStrong),
            subtitle: Text('Merge it into a person you choose',
                style: context.type.small),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => _matching = true),
          ),
          AppSpacing.gapSm,
        ],
      ),
    );
  }
}

class _SameAsSheet extends StatefulWidget {
  const _SameAsSheet({required this.party});

  final String party;

  @override
  State<_SameAsSheet> createState() => _SameAsSheetState();
}

class _SameAsSheetState extends State<_SameAsSheet> {
  String _query = '';

  bool _matches(Person r) {
    final q = _query.toLowerCase();
    return r.name.toLowerCase().contains(q) ||
        r.spellings.any((s) => s.toLowerCase().contains(q));
  }

  Future<void> _pick(Person keep, Person current) async {
    await context.read<PeopleCubit>().merge(keep, [current]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PeopleCubit>().state;
    // Found by spelling, not alias: a stored person's own name is not
    // one of its stored aliases.
    final current = state.people
        .where((r) => r.spellings.contains(widget.party))
        .firstOrNull;
    final others = current == null
        ? const <Person>[]
        : state.people.where((r) => r != current && _matches(r)).toList();

    return AppSheet(
      title: '"${widget.party}" is the same as…',
      header: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
        child: AppSearchField(
          hint: 'Search people',
          onChanged: (q) => setState(() => _query = q),
        ),
      ),
      body: ListView(
        shrinkWrap: true,
        children: [
          for (final r in others)
            ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              title: Text(r.name, style: context.type.bodyStrong),
              subtitle: Text(transactionCountText(r.count),
                  style: context.type.small),
              onTap: () => _pick(r, current!),
            ),
        ],
      ),
    );
  }
}
