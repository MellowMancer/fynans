import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/use_cases/new_uuid.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

/// What the user can do to recipients. A recipient that was never touched
/// has no stored payee; the first action stores it, with its spellings.
class RecipientActions {
  RecipientActions(this._payees, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final PayeeRepository _payees;
  final DateTime Function() _now;

  Future<void> rename(Recipient recipient, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _payees.save((await _stored(recipient)).copyWith(name: trimmed));
  }

  /// Sets the recipient's type. Null hands the choice back to the app.
  Future<void> setType(Recipient recipient, RecipientType? type) async {
    final payee = await _stored(recipient);
    await _payees.save(type == null
        ? payee.copyWith(autoType: true)
        : payee.copyWith(type: type));
  }

  Future<void> setPinned(Recipient recipient, bool pinned) async =>
      _payees.save((await _stored(recipient)).copyWith(pinned: pinned));

  /// Makes [keep] and [others] one recipient, named [name] or [keep]'s name.
  /// A stored payee among them is kept, so that its pin and type stay.
  Future<void> merge(
    Recipient keep,
    List<Recipient> others, {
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

  /// Adds [spelling] to [recipient], so that transactions with it join the
  /// recipient. A spelling that another recipient has moves here.
  Future<void> addSpelling(Recipient recipient, String spelling) async {
    final alias = normaliseParty(spelling);
    if (alias.isEmpty || recipient.aliases.contains(alias)) return;
    await _payees.merge(await _stored(recipient), aliases: {alias});
  }

  /// Makes the spelling [alias] a recipient of its own again.
  Future<void> splitOff(String alias) => _payees.splitOff(alias);

  /// Remembers that [a] and [b] are not the same, so the pair is not
  /// suggested again.
  Future<void> dismissSuggestion(Recipient a, Recipient b) =>
      _payees.dismiss(mergePairKey(a.key, b.key));

  Future<Payee> _stored(Recipient recipient) async {
    final id = recipient.payeeId;
    if (id != null) {
      final payee = await _payees.fetchPayee(id);
      if (payee != null) return payee;
    }
    final payee = _newPayee(recipient.name);
    await _payees.merge(payee, aliases: recipient.aliases);
    return payee;
  }

  Payee _newPayee(String name) =>
      Payee(id: newUuid(), name: name, createdAt: _now());
}
