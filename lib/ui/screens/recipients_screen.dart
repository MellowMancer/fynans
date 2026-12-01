import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/recipient_sort.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/recipient_detail_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/sort_recipients.dart';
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

/// What the filter menu can narrow the list to.
enum _Filter {
  confirmed('Confirmed by you'),
  pinned('Pinned');

  const _Filter(this.label);

  final String label;
}

class _RecipientsViewState extends State<_RecipientsView> {
  /// The type tab. Null is All.
  RecipientType? _type;
  RecipientSort _sort = RecipientSort.recent;
  final _filters = <_Filter>{};
  String _query = '';

  /// Recipients chosen with a long press, for a merge.
  final _selected = <String>{};

  bool _matches(Recipient r) {
    if (_filters.contains(_Filter.confirmed) && !r.isStored) return false;
    if (_filters.contains(_Filter.pinned) && !r.pinned) return false;
    if (_query.isEmpty) return _type == null || r.type == _type;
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

  /// The sort and filter menus, as pills that show what is chosen.
  Widget _menus() {
    return Row(
      children: [
        PopupMenuButton<RecipientSort>(
          tooltip: 'Sort',
          onSelected: (sort) => setState(() => _sort = sort),
          itemBuilder: (_) => [
            for (final sort in RecipientSort.values)
              CheckedPopupMenuItem(
                value: sort,
                checked: sort == _sort,
                child: Text(sort.label),
              ),
          ],
          child: AppPill(_sort.label,
              icon: Icons.sort, tone: AppPillTone.outline),
        ),
        AppSpacing.hGapSm,
        PopupMenuButton<_Filter>(
          tooltip: 'Filter',
          onSelected: (filter) => setState(() {
            if (!_filters.remove(filter)) _filters.add(filter);
          }),
          itemBuilder: (_) => [
            for (final filter in _Filter.values)
              CheckedPopupMenuItem(
                value: filter,
                checked: _filters.contains(filter),
                child: Text(filter.label),
              ),
          ],
          // The accent and the count show that a filter hides recipients.
          child: AppPill(
            _filters.isEmpty ? 'Filter' : 'Filter (${_filters.length})',
            icon: Icons.filter_list,
            tone: _filters.isEmpty ? AppPillTone.outline : AppPillTone.accent,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecipientsCubit, RecipientsState>(
      builder: (context, state) {
        final shown =
            sortRecipients(state.recipients.where(_matches).toList(), _sort);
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
          body: Column(
            children: [
              Expanded(
                child: state.loading
                    ? const AppLoading()
                    : ListView(
                        padding: AppSpacing.pageInsets,
                        children: [
                          // Sized to its labels, not stretched by the list.
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppSegmented<RecipientType?>(
                              value: _type,
                              onChanged: (t) => setState(() => _type = t),
                              segments: const [
                                AppSegment(value: null, label: 'All'),
                                AppSegment(
                                    value: RecipientType.person, label: 'People'),
                                AppSegment(
                                    value: RecipientType.merchant, label: 'Merchants'),
                                AppSegment(
                                    value: RecipientType.unsorted, label: 'Unsorted'),
                              ],
                            ),
                          ),
                          AppSpacing.gapSm,
                          _menus(),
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
              ),
              _SearchBar(
                  onChanged: (q) => setState(() => _query = q.trim())),
            ],
          ),
        );
      },
    );
  }
}

/// The search field, pinned below the list. It stays above the keyboard,
/// because the scaffold lifts its body.
class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.canvas,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutter,
            vertical: AppSpacing.sm,
          ),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search every recipient',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}

class _RecipientTile extends StatelessWidget {
  static IconData _iconOf(RecipientType type) => switch (type) {
        RecipientType.person => Icons.person_outline,
        RecipientType.merchant => Icons.storefront_outlined,
        RecipientType.unsorted => Icons.help_outline,
      };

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
      leading: Icon(selected ? Icons.check_circle : _iconOf(r.type)),
      trailing: r.pinned
          ? Icon(Icons.push_pin, size: 16, color: context.colors.inkMuted)
          : null,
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

/// "Are these the same?", styled like the Cards screen's detected-card
/// prompt.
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
        background: context.colors.accentSoft,
        // Rounded, as the Cards screen's ink scope makes its prompt.
        tone: AppCardTone.ink,
        label: 'Possible match',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are "${s.a.name}" and "${s.b.name}" the same?',
                style: context.type.body),
            AppSpacing.gapXs,
            MonoText.small(s.reason),
            AppSpacing.gapMd,
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Not the same',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.sm,
                    onPressed: () => cubit.dismissSuggestion(s),
                  ),
                ),
                AppSpacing.hGapSm,
                Expanded(
                  child: AppButton(
                    label: 'Same',
                    variant: AppButtonVariant.dark,
                    size: AppButtonSize.sm,
                    onPressed: () => cubit.merge(s.a, [s.b]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
