import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/classify_recipient.dart';
import 'package:fynans/use_cases/normalise_party.dart';

/// The number of transactions from which a recipient is listed on its own,
/// not under "Seen once".
const frequentRecipientCount = 2;

/// The recipient key for a transaction's [party]: its payee's id when the
/// user has acted on that spelling, otherwise the normalised party.
String recipientKey(String party, Map<String, String> payeeIdByAlias) {
  final alias = normaliseParty(party);
  return payeeIdByAlias[alias] ?? '${Recipient.implicitPrefix}$alias';
}

/// Each stored spelling mapped to its payee's id. A payee's own name counts
/// as one of its spellings, so a transaction entered under that name joins
/// it. A stored alias wins over a name.
Map<String, String> payeeIdsByAlias(PayeeDirectory directory) => {
      for (final p in directory.payees) normaliseParty(p.name): p.id,
      for (final a in directory.aliases) a.alias: a.payeeId,
    };

/// Each stored spelling mapped to its payee's name.
Map<String, String> payeeNamesByAlias(PayeeDirectory directory) {
  final names = {for (final p in directory.payees) p.id: p.name};
  return {
    for (final MapEntry(key: alias, value: id)
        in payeeIdsByAlias(directory).entries)
      if (names[id] case final name?) alias: name,
  };
}

/// Every recipient in [transactions], with the user's decisions in
/// [directory] applied: merged spellings are one recipient, and a chosen
/// name, type and pin win. A stored payee is listed even with no
/// transactions. Sorted pinned first, then by most recently seen.
List<Recipient> buildRecipients({
  required List<Transaction> transactions,
  required PayeeDirectory directory,
}) {
  final payeeIdByAlias = payeeIdsByAlias(directory);
  final payeesById = {for (final p in directory.payees) p.id: p};
  final aliasesByPayee = <String, Set<String>>{};
  for (final a in directory.aliases) {
    aliasesByPayee.putIfAbsent(a.payeeId, () => {}).add(a.alias);
  }

  final groups = <String, List<Transaction>>{};
  for (final t in transactions) {
    if (normaliseParty(t.party).isEmpty) continue;
    groups.putIfAbsent(recipientKey(t.party, payeeIdByAlias), () => []).add(t);
  }
  for (final id in payeesById.keys) {
    groups.putIfAbsent(id, () => []);
  }

  final recipients = [
    for (final MapEntry(key: key, value: group) in groups.entries)
      _recipient(key, group, payeesById[key], aliasesByPayee[key]),
  ];
  recipients.sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    final aSeen = a.lastSeen, bSeen = b.lastSeen;
    if (aSeen == null || bSeen == null) return aSeen == null ? 1 : -1;
    return bSeen.compareTo(aSeen);
  });
  return recipients;
}

/// Each party text in [transactions] mapped to its recipient's name, so that
/// the spellings of one recipient show under one name.
Map<String, String> recipientNameByParty({
  required List<Transaction> transactions,
  required PayeeDirectory directory,
}) =>
    {
      for (final r
          in buildRecipients(transactions: transactions, directory: directory))
        for (final s in r.spellings) s: r.name,
    };

Recipient _recipient(String key, List<Transaction> group, Payee? payee,
    Set<String>? storedAliases) {
  // Newest first, so the latest spelling names an untouched recipient.
  final byDate = [...group]..sort((a, b) => b.date.compareTo(a.date));
  final spellings = <String>[];
  for (final t in byDate) {
    final party = t.party.trim();
    if (!spellings.contains(party)) spellings.add(party);
  }
  // A stored payee's spellings are its aliases (perhaps none); an implicit
  // recipient's one spelling is in its key.
  final aliases = payee != null
      ? (storedAliases ?? <String>{})
      : {key.substring(Recipient.implicitPrefix.length)};

  double sum(bool inflow) => group
      .where((t) => t.isInflow == inflow)
      .fold(0, (total, t) => total + t.amount);

  return Recipient(
    key: key,
    name: payee?.name ?? (spellings.isEmpty ? key : spellings.first),
    type: payee?.type ?? classifyRecipient(group),
    aliases: aliases,
    spellings: spellings,
    count: group.length,
    spent: sum(false),
    received: sum(true),
    isFrequent: payee != null || group.length >= frequentRecipientCount,
    payeeId: payee?.id,
    pinned: payee?.pinned ?? false,
    lastSeen: byDate.isEmpty ? null : byDate.first.date,
  );
}
