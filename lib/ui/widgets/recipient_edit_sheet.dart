import 'package:flutter/material.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/recipient_actions.dart';
import 'package:fynans/ui/widgets/spellings_table.dart';

/// Every change to a recipient, applied together on Save: the name, the
/// type, and spellings to add or split off. Save is off until something
/// changes. Returns null on Cancel.
class RecipientEditSheet extends StatefulWidget {
  const RecipientEditSheet({super.key, required this.recipient});

  final Recipient recipient;

  @override
  State<RecipientEditSheet> createState() => _RecipientEditSheetState();
}

class _RecipientEditSheetState extends State<RecipientEditSheet> {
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
      child: AppSheet(
        title: 'Edit recipient',
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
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
              SpellingsTable(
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
            ],
          ),
        ),
        actions: AppSheetActions(
          secondaryLabel: 'Cancel',
          onSecondary: () => Navigator.pop(context),
          primaryLabel: 'Save',
          // Faded, and takes no taps, until something changes.
          onPrimary: _changed ? _save : null,
        ),
      ),
    );
  }
}
