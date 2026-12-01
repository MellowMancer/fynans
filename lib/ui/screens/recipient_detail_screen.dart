import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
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
    final controller = TextEditingController(text: r.name);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) await cubit.rename(r, name);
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
              AppSegmented<RecipientType>(
                value: r.type,
                onChanged: (t) => cubit.setType(r, t),
                segments: const [
                  AppSegment(value: RecipientType.person, label: 'Person'),
                  AppSegment(value: RecipientType.merchant, label: 'Merchant'),
                  AppSegment(value: RecipientType.unsorted, label: 'Unsorted'),
                ],
              ),
              AppSpacing.gapLg,
              const AppSectionLabel('Spellings'),
              for (final alias in r.aliases)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(alias),
                  // Only a merged recipient has spellings to split off.
                  trailing: r.aliases.length > 1
                      ? TextButton(
                          onPressed: () => cubit.splitOff(alias),
                          child: const Text('Split off'),
                        )
                      : null,
                ),
              AppSpacing.gapLg,
              AppSectionLabel('Transactions (${transactions.length})'),
              AppSpacing.gapSm,
              for (final t in transactions) TransactionListItem(transaction: t),
            ],
          ),
        );
      },
    );
  }
}
