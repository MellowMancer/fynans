import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/use_cases/new_uuid.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

/// The changes from the edit sheet.
class PersonEdit {
  const PersonEdit({
    required this.name,
    this.type,
    this.added = const {},
    this.removed = const {},
  });

  /// The new name. A blank name keeps the old one.
  final String name;

  /// The type that the user chose, or null to keep the type as it is.
  final PersonType? type;

  /// Spellings to add, as typed.
  final Set<String> added;

  /// Stored spellings to split off into people of their own.
  final Set<String> removed;
}

/// What the user can do to people. A person that was never touched
/// has no stored payee; the first action stores it, with its spellings.
class PersonActions {
  PersonActions(this._payees, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final PayeeRepository _payees;
  final DateTime Function() _now;

  /// Applies the edit sheet's changes together. The stored payee is read
  /// once, so that a person that was never stored gets one row, not one
  /// per change.
  Future<void> edit(Person person, PersonEdit edit) async {
    var payee = await _stored(person);
    final name = edit.name.trim();
    if (name.isNotEmpty) payee = payee.copyWith(name: name);
    final type = edit.type;
    if (type != null) payee = payee.copyWith(type: type);
    final added = {for (final s in edit.added) normaliseParty(s)}..remove('');
    // Saves the payee too. A spelling that another person has moves here.
    await _payees.merge(payee, aliases: added);
    for (final alias in edit.removed) {
      await _payees.splitOff(alias);
    }
  }

  Future<void> setPinned(Person person, bool pinned) async =>
      _payees.save((await _stored(person)).copyWith(pinned: pinned));

  /// Makes [keep] and [others] one person, named [name] or [keep]'s name.
  /// A stored payee among them is kept, so that its pin and type stay.
  Future<void> merge(
    Person keep,
    List<Person> others, {
    String? name,
  }) async {
    final all = [keep, ...others];
    final storedId = all.map((r) => r.payeeId).whereType<String>().firstOrNull;
    final existing =
        storedId == null ? null : await _payees.fetchPayee(storedId);
    final target = (existing ?? _newPayee(keep.name))
        .copyWith(name: (name ?? keep.name).trim());
    await _payees.merge(
      target,
      aliases: {for (final r in all) ...r.aliases},
      absorbed: {
        for (final r in all)
          if (r.payeeId != null && r.payeeId != target.id) r.payeeId!,
      },
    );
  }

  /// Makes the spelling [alias] a person of its own again.
  Future<void> splitOff(String alias) => _payees.splitOff(alias);

  /// Remembers that [a] and [b] are not the same, so the pair is not
  /// suggested again.
  Future<void> dismissSuggestion(Person a, Person b) =>
      _payees.dismiss(mergePairKey(a.key, b.key));

  Future<Payee> _stored(Person person) async {
    final id = person.payeeId;
    if (id != null) {
      final payee = await _payees.fetchPayee(id);
      if (payee != null) return payee;
    }
    final payee = _newPayee(person.name);
    await _payees.merge(payee, aliases: person.aliases);
    return payee;
  }

  Payee _newPayee(String name) =>
      Payee(id: newUuid(), name: name, createdAt: _now());
}
