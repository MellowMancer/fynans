import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/ui/utils/action_toast.dart';
import 'package:fynans/ui/utils/person_icons.dart';
import 'package:fynans/adapters/blocs/people/people_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/person_sort.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/person_detail_screen.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/sort_people.dart';
import 'package:fynans/use_cases/suggest_merges.dart';
import 'package:fynans/ui/widgets/person_tile.dart';

/// The people and merchants behind the transactions. A scaffold: the layout
/// is plain on purpose, to be designed later.
class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PeopleCubit(
        context.read<TransactionRepository>(),
        context.read<PayeeRepository>(),
      )..load(),
      child: const _PeopleView(),
    );
  }
}

class _PeopleView extends StatefulWidget {
  const _PeopleView();

  @override
  State<_PeopleView> createState() => _PeopleViewState();
}

/// What the filter menu can narrow the list to.
enum _Filter {
  confirmed('Confirmed by you'),
  pinned('Pinned');

  const _Filter(this.label);

  final String label;
}

class _PeopleViewState extends State<_PeopleView> {
  /// The type tab. Null is All.
  PersonType? _type;
  PersonSort _sort = PersonSort.recent;
  final _filters = <_Filter>{};
  String _query = '';

  /// People chosen with a long press, for a merge.
  final _selected = <String>{};

  bool _matches(Person r) {
    if (_filters.contains(_Filter.confirmed) && !r.isStored) return false;
    if (_filters.contains(_Filter.pinned) && !r.pinned) return false;
    if (_query.isEmpty) return _type == null || r.type == _type;
    // A search looks through every type, and every spelling.
    final q = _query.toLowerCase();
    return r.name.toLowerCase().contains(q) ||
        r.spellings.any((s) => s.toLowerCase().contains(q));
  }

  void _toggle(Person r) => setState(() {
        if (!_selected.remove(r.key)) _selected.add(r.key);
      });

  void _open(BuildContext context, Person r) {
    final cubit = context.read<PeopleCubit>();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: PersonDetailScreen(anchorAlias: r.aliases.first),
        ),
      ),
    );
  }

  Future<void> _merge(BuildContext context, List<Person> all) async {
    final chosen = all.where((r) => _selected.contains(r.key)).toList();
    final cubit = context.read<PeopleCubit>();
    final keep = await showDialog<Person>(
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
    if (keep == null || !context.mounted) return;
    final merged = await runWithToast(
      ScaffoldMessenger.of(context),
      () => cubit.merge(keep, chosen.where((r) => r != keep).toList()),
      done: 'Merged into ${keep.name}',
      failed: PeopleCubit.mergeFailedMessage,
    );
    if (merged && mounted) setState(_selected.clear);
  }

  /// The sort and filter menus, as pills that show what is chosen.
  Widget _menus() {
    return Row(
      children: [
        PopupMenuButton<PersonSort>(
          tooltip: 'Sort',
          onSelected: (sort) => setState(() => _sort = sort),
          itemBuilder: (_) => [
            for (final sort in PersonSort.values)
              CheckedPopupMenuItem(
                value: sort,
                checked: sort == _sort,
                child: Text(sort.label),
              ),
          ],
          child: AppPill(_sort.label,
              icon: Icons.sort, tone: AppPillTone.muted),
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
          // The accent and the count show that a filter hides people.
          child: AppPill(
            _filters.isEmpty ? 'Filter' : 'Filter (${_filters.length})',
            icon: Icons.filter_list,
            tone: _filters.isEmpty ? AppPillTone.muted : AppPillTone.accent,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PeopleCubit, PeopleState>(
      builder: (context, state) {
        final shown =
            sortPeople(state.people.where(_matches).toList(), _sort);
        final frequent = shown.where((r) => r.isFrequent).toList();
        final seenOnce = shown.where((r) => !r.isFrequent).toList();
        // No app bar: the main screen's bar names the section.
        return Scaffold(
          body: Column(
            children: [
              if (_selected.isNotEmpty)
                _SelectionBar(
                  count: _selected.length,
                  onMerge: _selected.length >= 2
                      ? () => _merge(context, state.people)
                      : null,
                  onClear: () => setState(_selected.clear),
                ),
              Expanded(
                child: state.failed
                    ? AppErrorView(
                        title: 'Could not load people',
                        message: PeopleCubit.loadFailedMessage,
                        onRetry: context.read<PeopleCubit>().load,
                      )
                    : state.loading
                    ? const AppLoading()
                    : ListView(
                        padding: AppSpacing.pageInsets,
                        children: [
                          // Sized to its labels, not stretched by the list.
                          Align(
                            alignment: Alignment.centerLeft,
                            child: AppSegmented<PersonType?>(
                              value: _type,
                              onChanged: (t) => setState(() => _type = t),
                              segments: [
                                const AppSegment(value: null, label: 'All'),
                                for (final type in PersonType.values)
                                  AppSegment(
                                      value: type, label: personTypeLabel(type)),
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
                            PersonTile(
                              person: r,
                              selected: _selected.contains(r.key),
                              onTap: () => _selected.isEmpty
                                  ? _open(context, r)
                                  : _toggle(r),
                              onLongPress: () => _toggle(r),
                            ),
                          // Only when both parts are empty: people seen once
                          // still show under their own heading.
                          if (frequent.isEmpty && seenOnce.isEmpty)
                            const MonoText.small('Nothing here'),
                          if (seenOnce.isNotEmpty)
                            ExpansionTile(
                              // Open when it is the only section, so the page
                              // is never just one closed heading. The key
                              // builds it again when that changes.
                              key: ValueKey(frequent.isEmpty),
                              initiallyExpanded: frequent.isEmpty,
                              tilePadding: EdgeInsets.zero,
                              title: Text('Seen once (${seenOnce.length})'),
                              children: [
                                for (final r in seenOnce)
                                  PersonTile(
                                    person: r,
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
                  onChanged: (q) => setState(() => _query = q)),
            ],
          ),
        );
      },
    );
  }
}

/// The people chosen for a merge, with Merge and Clear. It sits above
/// the list while a selection is open.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onMerge,
    required this.onClear,
  });

  final int count;

  /// Null until two people are chosen.
  final VoidCallback? onMerge;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
        child: Row(
          children: [
            Expanded(
              child: Text('$count selected', style: context.type.bodyStrong),
            ),
            if (onMerge != null)
              TextButton(onPressed: onMerge, child: const Text('Merge')),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Clear selection',
              onPressed: onClear,
            ),
          ],
        ),
      ),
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
          child: AppSearchField(
            hint: 'Search everyone',
            onChanged: onChanged,
          ),
        ),
      ),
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
    final cubit = context.read<PeopleCubit>();
    final messenger = ScaffoldMessenger.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: AppPromptCard(
        label: 'Possible match',
        question: 'Are "${s.a.name}" and "${s.b.name}" the same?',
        detail: s.reason,
        noLabel: 'Not the same',
        onNo: () => runWithToast(messenger, () => cubit.dismissSuggestion(s),
            failed: 'The match could not be dismissed. Try again.'),
        yesLabel: 'Same',
        onYes: () => runWithToast(messenger, () => cubit.merge(s.a, [s.b]),
            done: 'Merged into ${s.a.name}', failed: PeopleCubit.mergeFailedMessage),
      ),
    );
  }
}
