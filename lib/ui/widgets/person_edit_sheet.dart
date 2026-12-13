import 'package:flutter/material.dart';
import 'package:fynans/ui/utils/person_icons.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/widgets/common/common.dart';
import 'package:fynans/use_cases/person_actions.dart';
import 'package:fynans/ui/widgets/spellings_table.dart';

/// Every change to a person, applied together on Save: the name, the
/// type, and spellings to add or split off. Save is off until something
/// changes. Returns null on Cancel.
class PersonEditSheet extends StatefulWidget {
  const PersonEditSheet({super.key, required this.person});

  final Person person;

  @override
  State<PersonEditSheet> createState() => _PersonEditSheetState();
}

class _PersonEditSheetState extends State<PersonEditSheet> {
  late final _name = TextEditingController(text: widget.person.name);
  final _spelling = TextEditingController();
  late PersonType _type = widget.person.type;
  final _removed = <String>{};
  final _added = <String>[];

  @override
  void dispose() {
    _name.dispose();
    _spelling.dispose();
    super.dispose();
  }

  List<String> get _spellings => [
        ...widget.person.aliases.where((a) => !_removed.contains(a)),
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
    return (name.isNotEmpty && name != widget.person.name) ||
        _type != widget.person.type ||
        _added.isNotEmpty ||
        _removed.isNotEmpty ||
        _spelling.text.trim().isNotEmpty;
  }

  void _save() {
    // A spelling typed but not yet added with + counts too.
    _add();
    final r = widget.person;
    Navigator.pop(
      context,
      PersonEdit(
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
        title: 'Edit person',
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
              AppSegmented<PersonType>(
                value: _type,
                onChanged: (t) => setState(() => _type = t),
                segments: [
                  for (final type in PersonType.values)
                    AppSegment(value: type, label: personTypeLabel(type)),
                ],
              ),
              AppSpacing.gapMd,
              const AppSectionLabel('Spellings'),
              AppSpacing.gapSm,
              SpellingsTable(
                spellings: spellings,
                // A person keeps at least one spelling.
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
                // Save turns on as soon as a spelling is typed.
                onChanged: (_) => setState(() {}),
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
