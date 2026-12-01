import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';

/// Lists the recipients. Picking one merges the recipient of [party] into it,
/// so every transaction with that spelling moves with it.
Future<void> showSameAsSheet(BuildContext context, String party) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      constraints: const BoxConstraints(maxHeight: 560),
      builder: (_) => BlocProvider(
        create: (_) => RecipientsCubit(
          context.read<TransactionRepository>(),
          context.read<PayeeRepository>(),
        )..load(),
        child: _SameAsSheet(party: party.trim()),
      ),
    );

class _SameAsSheet extends StatefulWidget {
  const _SameAsSheet({required this.party});

  final String party;

  @override
  State<_SameAsSheet> createState() => _SameAsSheetState();
}

class _SameAsSheetState extends State<_SameAsSheet> {
  String _query = '';

  bool _matches(Recipient r) {
    final q = _query.toLowerCase();
    return r.name.toLowerCase().contains(q) ||
        r.spellings.any((s) => s.toLowerCase().contains(q));
  }

  Future<void> _pick(Recipient keep, Recipient current) async {
    await context.read<RecipientsCubit>().merge(keep, [current]);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RecipientsCubit>().state;
    // Found by spelling, not alias: a stored recipient's own name is not
    // one of its stored aliases.
    final current = state.recipients
        .where((r) => r.spellings.contains(widget.party))
        .firstOrNull;
    final others = current == null
        ? const <Recipient>[]
        : state.recipients.where((r) => r != current && _matches(r)).toList();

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
                Text('"${widget.party}" is the same as…',
                    style: context.type.h2),
                AppSpacing.gapMd,
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search recipients',
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                  ),
                  onChanged: (q) => setState(() => _query = q.trim()),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final r in others)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl),
                    title: Text(r.name, style: context.type.bodyStrong),
                    subtitle: Text('${r.count} transactions',
                        style: context.type.small),
                    onTap: () => _pick(r, current!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
