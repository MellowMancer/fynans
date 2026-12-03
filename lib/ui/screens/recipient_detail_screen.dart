import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';
import 'package:fynans/ui/utils/card_status_text.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/utils/recipient_icons.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/recipient_actions.dart';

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
      showDragHandle: true,
      backgroundColor: context.colors.surface,
      builder: (_) => _EditSheet(recipient: r),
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
              _RecipientCard(recipient: r, onEdit: () => _edit(r)),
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

/// The recipient at a glance, in the form and colours of an outgoing
/// transaction card. The type, in block letters, and its icon sit on one
/// row over the card's top edge. The name and totals are on the left, the spellings on
/// the right, and an Edit tab hangs off the bottom edge.
class _RecipientCard extends StatelessWidget {
  const _RecipientCard({required this.recipient, required this.onEdit});

  final Recipient recipient;
  final VoidCallback onEdit;

  /// The opacity of the totals, a step below the name.
  static const _mutedAlpha = 0.8;

  static const _tabHeight = AppSize.tab;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    // The outgoing transaction card's colours: paper grey and dark ink on
    // the light page, graphite and off-white on the dark one.
    final ink = colors.onOutflow;
    final fill = colors.outflowFill;
    final muted =
        type.small.copyWith(color: ink.withValues(alpha: _mutedAlpha));
    final r = recipient;

    final card = Container(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadius.smAll,
        // A mango edge, as on the outgoing transaction cards.
        border: Border.all(color: colors.highlight),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              HeroLabel.overlap + AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg + _tabHeight / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The name has the whole first line, and is the page's
                // headline: the type label above it is texture.
                Text(r.name, style: type.display.copyWith(color: ink)),
                AppSpacing.gapSm,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(transactionCountText(r.count), style: muted),
                          Text('Spent ${Fmt.money(r.spent)}', style: muted),
                          Text('Received ${Fmt.money(r.received)}',
                              style: muted),
                        ],
                      ),
                    ),
                    AppSpacing.hGapLg,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppSectionLabel('Spellings', color: muted.color),
                          AppSpacing.gapSm,
                          _SpellingsTable(
                            spellings: r.aliases.toList(),
                            ink: ink,
                            background: fill,
                            singleLine: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        // The tab hangs half below the card, inside the stack, so that the
        // whole tab takes taps.
        Padding(
          padding: const EdgeInsets.only(bottom: _tabHeight / 2),
          // The type and its icon over the card's top edge.
          child: HeroLabel(
            label: r.type.name,
            icon: recipientTypeIcon(r.type),
            cardColor: fill,
            child: card,
          ),
        ),
        Positioned(
          right: AppSpacing.lg,
          bottom: 0,
          child: Material(
            color: colors.highlight,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onEdit,
              child: SizedBox(
                height: _tabHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined,
                          size: AppIconSize.sm, color: colors.onFill),
                      AppSpacing.hGapXs,
                      Text('EDIT',
                          style: type.label.copyWith(
                              color: colors.onFill,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Every change to a recipient, applied together on Save: the name, the
/// type, and spellings to add or split off. Save is off until something
/// changes. Returns null on Cancel.
class _EditSheet extends StatefulWidget {
  const _EditSheet({required this.recipient});

  final Recipient recipient;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final _name = TextEditingController(text: widget.recipient.name);
  final _spelling = TextEditingController();
  late RecipientType _type = widget.recipient.type;
  final _removed = <String>{};
  final _added = <String>[];

  @override
  void dispose() {
    _name.dispose();
    _spelling.dispose();
    super.dispose();
  }

  List<String> get _spellings => [
        ...widget.recipient.aliases.where((a) => !_removed.contains(a)),
        ..._added,
      ];

  void _add() {
    final text = _spelling.text.trim();
    if (text.isEmpty || _spellings.contains(text)) return;
    setState(() => _added.add(text));
    _spelling.clear();
  }

  void _remove(String spelling) => setState(() {
        if (!_added.remove(spelling)) _removed.add(spelling);
      });

  /// Whether Save has anything to apply. A blank name keeps the old one.
  bool get _changed {
    final name = _name.text.trim();
    return (name.isNotEmpty && name != widget.recipient.name) ||
        _type != widget.recipient.type ||
        _added.isNotEmpty ||
        _removed.isNotEmpty;
  }

  void _save() {
    final r = widget.recipient;
    Navigator.pop(
      context,
      RecipientEdit(
        name: _name.text.trim(),
        type: _type == r.type ? null : _type,
        added: _added.toSet(),
        removed: _removed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final spellings = _spellings;
    return Padding(
      // Above the keyboard.
      padding:
          EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Edit recipient', style: context.type.h2),
              AppSpacing.gapMd,
              const AppSectionLabel('Name'),
              AppSpacing.gapSm,
              TextField(
                controller: _name,
                // Rebuilds, so that Save follows the name.
                onChanged: (_) => setState(() {}),
              ),
              AppSpacing.gapMd,
              const AppSectionLabel('Type'),
              AppSpacing.gapSm,
              AppSegmented<RecipientType>(
                value: _type,
                onChanged: (t) => setState(() => _type = t),
                segments: const [
                  AppSegment(value: RecipientType.person, label: 'Person'),
                  AppSegment(value: RecipientType.merchant, label: 'Merchant'),
                  AppSegment(value: RecipientType.unsorted, label: 'Unsorted'),
                ],
              ),
              AppSpacing.gapMd,
              const AppSectionLabel('Spellings'),
              AppSpacing.gapSm,
              _SpellingsTable(
                spellings: spellings,
                // A recipient keeps at least one spelling.
                onRemove: spellings.length > 1 ? _remove : null,
              ),
              AppSpacing.gapSm,
              TextField(
                controller: _spelling,
                decoration: InputDecoration(
                  hintText: 'Add a spelling',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Add spelling',
                    onPressed: _add,
                  ),
                ),
                onSubmitted: (_) => _add(),
              ),
              AppSpacing.gapLg,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Cancel',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  AppSpacing.hGapSm,
                  Expanded(
                    child: AppButton(
                      label: 'Save',
                      variant: AppButtonVariant.dark,
                      // Faded, and takes no taps, until something changes.
                      onPressed: _changed ? _save : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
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

/// The spellings in a rounded grey table, one per row, split by hairlines.
class _SpellingsTable extends StatelessWidget {
  const _SpellingsTable({
    required this.spellings,
    this.onRemove,
    this.ink,
    this.background,
    this.singleLine = false,
  });

  final List<String> spellings;

  /// The text and line colour, and the colour under the table. The page's
  /// ink and surface when not given.
  final Color? ink;
  final Color? background;

  /// Cuts a long spelling to one line, ending in an ellipsis.
  final bool singleLine;

  /// Takes a spelling out. Null hides the button.
  final void Function(String spelling)? onRemove;

  /// The opacity of the lines between rows, as in a transaction's details.
  static const _lineAlpha = 0.25;

  /// The opacity of the ink tint that makes the table grey. A tint, not
  /// [AppColors.quietFill], which is the dark sheet's own colour.
  static const _tintAlpha = 0.06;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = this.ink ?? colors.ink;
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(ink.withValues(alpha: _tintAlpha),
            background ?? colors.surface),
        borderRadius: AppRadius.smAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, spelling) in spellings.indexed) ...[
            if (i > 0)
              AppHairline(
                height: 1,
                color: ink.withValues(alpha: _lineAlpha),
              ),
            ListTile(
              dense: true,
              // Short rows: the spellings are a list to read, not to tap.
              visualDensity: const VisualDensity(
                  vertical: VisualDensity.minimumDensity),
              minVerticalPadding: 0,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              title: Text(spelling,
                  maxLines: singleLine ? 1 : null,
                  overflow: singleLine ? TextOverflow.ellipsis : null,
                  style: this.ink == null
                      ? context.type.body
                      : context.type.body.copyWith(color: ink)),
              trailing: onRemove == null
                  ? null
                  : IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: AppIconSize.md),
                      // The spelling becomes a recipient of its own.
                      tooltip: 'Split off',
                      onPressed: () => onRemove!(spelling),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
