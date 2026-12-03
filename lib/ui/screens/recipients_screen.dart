import 'dart:math' as math;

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
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/utils/recipient_icons.dart';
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
        // No app bar: the main screen's bar names the section.
        return Scaffold(
          body: Column(
            children: [
              if (_selected.isNotEmpty)
                _SelectionBar(
                  count: _selected.length,
                  onMerge: _selected.length >= 2
                      ? () => _merge(context, state.recipients)
                      : null,
                  onClear: () => setState(_selected.clear),
                ),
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

/// The recipients chosen for a merge, with Merge and Clear. It sits above
/// the list while a selection is open.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onMerge,
    required this.onClear,
  });

  final int count;

  /// Null until two recipients are chosen.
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

/// A recipient in the form of a transaction card: the name and the number of
/// transactions on the left, the type's icon cut off by the right edge, and
/// the type in the tab in the bottom-right notch. A recipient chosen for a
/// merge turns mango, with a check for its icon.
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

  /// The icon is a transaction card's tag icon: the right edge cuts it off,
  /// and the tab overlaps it.
  static const _iconSize = NotchedTabCard.iconSize;
  static const _iconBleed = NotchedTabCard.iconBleed;

  /// The icon rises past the top edge too: the row is shorter than a
  /// transaction card, and this keeps the icon's body clear of the tab.
  static const _iconTop = -(AppSpacing.lg + AppSpacing.xxs);

  /// The opacity of the transaction count, a step below the name.
  static const _mutedAlpha = 0.8;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final r = recipient;
    // An outgoing transaction card's colours, as on the recipient's page.
    final fill = selected ? colors.highlight : colors.outflowFill;
    final ink = selected ? colors.onFill : colors.onOutflow;
    final count = transactionCountText(r.count);

    return Padding(
      padding: AppSpacing.rowGapInsets,
      child: NotchedTabCard(
        fill: fill,
        edge: selected ? BorderSide.none : BorderSide(color: colors.highlight),
        label: r.type.name.toUpperCase(),
        labelStyle:
            type.label.copyWith(color: ink, fontWeight: FontWeight.w700),
        onTapTab: onTap,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Stack(
            children: [
              Positioned(
                top: _iconTop,
                right: -_iconBleed,
                // The type icon tilts, as a transaction card's tag icon; the
                // check for a selected row stays upright.
                child: Transform.rotate(
                  angle: selected
                      ? 0
                      : -NotchedTabCard.iconTiltTurns * 2 * math.pi,
                  child: Icon(
                    selected ? Icons.check_circle : recipientTypeIcon(r.type),
                    size: _iconSize,
                    color: selected ? ink : colors.outflowIcon,
                  ),
                ),
              ),
              Padding(
                // Clear of the icon on the right.
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  _iconSize - _iconBleed + AppSpacing.sm,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.h3.copyWith(
                                color: ink, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (r.pinned) ...[
                          AppSpacing.hGapXs,
                          Icon(Icons.push_pin,
                              size: AppIconSize.sm, color: ink),
                        ],
                      ],
                    ),
                    AppSpacing.gapXxs,
                    Text(
                      count,
                      style: type.small.copyWith(
                          color: ink.withValues(alpha: _mutedAlpha)),
                    ),
                  ],
                ),
              ),
            ],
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
