import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/recipient_detail_screen.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

/// The people and merchants behind the transactions. A scaffold: the layout
/// is plain on purpose, to be designed later.
class RecipientsScreen extends StatelessWidget {
  const RecipientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecipientsCubit(
        context.read<TransactionRepository>(),
        context.read<PayeeRepository>(),
      )..load(),
      child: const _RecipientsView(),
    );
  }
}

class _RecipientsView extends StatefulWidget {
  const _RecipientsView();

  @override
  State<_RecipientsView> createState() => _RecipientsViewState();
}

class _RecipientsViewState extends State<_RecipientsView> {
  RecipientType _type = RecipientType.person;
  String _query = '';

  /// Recipients chosen with a long press, for a merge.
  final _selected = <String>{};

  bool _matches(Recipient r) {
    if (_query.isEmpty) return r.type == _type;
    // A search looks through every type, and every spelling.
    final q = _query.toLowerCase();
    return r.name.toLowerCase().contains(q) ||
        r.spellings.any((s) => s.toLowerCase().contains(q));
  }

  void _toggle(Recipient r) => setState(() {
        if (!_selected.remove(r.key)) _selected.add(r.key);
      });

  void _open(BuildContext context, Recipient r) {
    final cubit = context.read<RecipientsCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: RecipientDetailScreen(anchorAlias: r.aliases.first),
        ),
      ),
    );
  }

  Future<void> _merge(BuildContext context, List<Recipient> all) async {
    final chosen = all.where((r) => _selected.contains(r.key)).toList();
    final cubit = context.read<RecipientsCubit>();
    final keep = await showDialog<Recipient>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Keep which name?'),
        children: [
          for (final r in chosen)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, r),
              child: Text(r.name),
            ),
        ],
      ),
    );
    if (keep == null) return;
    await cubit.merge(keep, chosen.where((r) => r != keep).toList());
    setState(_selected.clear);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipientsCubit, RecipientsState>(
      builder: (context, state) {
        final shown = state.recipients.where(_matches).toList();
        final frequent = shown.where((r) => r.isFrequent).toList();
        final seenOnce = shown.where((r) => !r.isFrequent).toList();
        return Scaffold(
          appBar: AppBar(
            title: Text(_selected.isEmpty
                ? 'Recipients'
                : '${_selected.length} selected'),
            actions: [
              if (_selected.length >= 2)
                TextButton(
                  onPressed: () => _merge(context, state.recipients),
                  child: const Text('Merge'),
                ),
              if (_selected.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Clear selection',
                  onPressed: () => setState(_selected.clear),
                ),
            ],
          ),
          body: state.loading
              ? const AppLoading()
              : ListView(
                  padding: AppSpacing.pageInsets,
                  children: [
                    AppSegmented<RecipientType>(
                      value: _type,
                      onChanged: (t) => setState(() => _type = t),
                      segments: const [
                        AppSegment(
                            value: RecipientType.person, label: 'People'),
                        AppSegment(
                            value: RecipientType.merchant, label: 'Merchants'),
                        AppSegment(
                            value: RecipientType.unsorted, label: 'Unsorted'),
                      ],
                    ),
                    AppSpacing.gapMd,
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search every recipient',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (q) => setState(() => _query = q.trim()),
                    ),
                    if (_query.isEmpty)
                      for (final s in state.suggestions)
                        _SuggestionTile(suggestion: s),
                    AppSpacing.gapMd,
                    for (final r in frequent)
                      _RecipientTile(
                        recipient: r,
                        selected: _selected.contains(r.key),
                        onTap: () => _selected.isEmpty
                            ? _open(context, r)
                            : _toggle(r),
                        onLongPress: () => _toggle(r),
                      ),
                    if (frequent.isEmpty) const MonoText.small('Nothing here'),
                    if (seenOnce.isNotEmpty)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text('Seen once (${seenOnce.length})'),
                        children: [
                          for (final r in seenOnce)
                            _RecipientTile(
                              recipient: r,
                              selected: _selected.contains(r.key),
                              onTap: () => _selected.isEmpty
                                  ? _open(context, r)
                                  : _toggle(r),
                              onLongPress: () => _toggle(r),
                            ),
                        ],
                      ),
                  ],
                ),
        );
      },
    );
  }
}

class _RecipientTile extends StatelessWidget {
  const _RecipientTile({
    required this.recipient,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Recipient recipient;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final r = recipient;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      selected: selected,
      leading: Icon(selected
          ? Icons.check_circle
          : (r.pinned ? Icons.push_pin : Icons.person_outline)),
      title: Text(r.name, style: context.type.bodyStrong),
      subtitle: Text(
        '${r.count} transactions · spent ${Fmt.money(r.spent)}'
        ' · received ${Fmt.money(r.received)}',
        style: context.type.small,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.suggestion});

  final MergeSuggestion suggestion;

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final cubit = context.read<RecipientsCubit>();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: AppCard(
        label: s.reason,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are "${s.a.name}" and "${s.b.name}" the same?'),
            AppSpacing.gapSm,
            Row(
              children: [
                AppButton(
                  label: 'Same',
                  size: AppButtonSize.sm,
                  onPressed: () => cubit.merge(s.a, [s.b]),
                ),
                AppSpacing.hGapSm,
                AppButton(
                  label: 'Not the same',
                  size: AppButtonSize.sm,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => cubit.dismissSuggestion(s),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
