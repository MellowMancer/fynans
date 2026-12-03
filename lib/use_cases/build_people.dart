import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/classify_person.dart';
import 'package:fynans/use_cases/normalise_party.dart';

/// The number of transactions from which a person is listed on its own,
/// not under "Seen once".
const frequentPersonCount = 2;

/// The person key for a transaction's [party]: its payee's id when the
/// user has acted on that spelling, otherwise the normalised party.
String personKey(String party, Map<String, String> payeeIdByAlias) {
  final alias = normaliseParty(party);
  return payeeIdByAlias[alias] ?? '${Person.implicitPrefix}$alias';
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

/// Every person in [transactions], with the user's decisions in
/// [directory] applied: merged spellings are one person, and a chosen
/// name, type and pin win. A stored payee is listed even with no
/// transactions. Sorted pinned first, then by most recently seen.
List<Person> buildPeople({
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
    groups.putIfAbsent(personKey(t.party, payeeIdByAlias), () => []).add(t);
  }
  for (final id in payeesById.keys) {
    groups.putIfAbsent(id, () => []);
  }

  final people = [
    for (final MapEntry(key: key, value: group) in groups.entries)
      _person(key, group, payeesById[key], aliasesByPayee[key]),
  ];
  people.sort((a, b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    final aSeen = a.lastSeen, bSeen = b.lastSeen;
    if (aSeen == null || bSeen == null) return aSeen == null ? 1 : -1;
    return bSeen.compareTo(aSeen);
  });
  return people;
}

/// Each party text in [transactions] mapped to its person's name, so that
/// the spellings of one person show under one name.
Map<String, String> personNameByParty({
  required List<Transaction> transactions,
  required PayeeDirectory directory,
}) =>
    {
      for (final r
          in buildPeople(transactions: transactions, directory: directory))
        for (final s in r.spellings) s: r.name,
    };

Person _person(String key, List<Transaction> group, Payee? payee,
    Set<String>? storedAliases) {
  // Newest first, so the latest spelling names an untouched person.
  final byDate = [...group]..sort((a, b) => b.date.compareTo(a.date));
  final spellings = <String>[];
  for (final t in byDate) {
    final party = t.party.trim();
    if (!spellings.contains(party)) spellings.add(party);
  }
  // A stored payee's spellings are its aliases (perhaps none); an implicit
  // person's one spelling is in its key.
  final aliases = payee != null
      ? (storedAliases ?? <String>{})
      : {key.substring(Person.implicitPrefix.length)};

  double sum(bool inflow) => group
      .where((t) => t.isInflow == inflow)
      .fold(0, (total, t) => total + t.amount);

  return Person(
    key: key,
    name: payee?.name ?? (spellings.isEmpty ? key : spellings.first),
    type: payee?.type ?? classifyPerson(group),
    aliases: aliases,
    spellings: spellings,
    count: group.length,
    spent: sum(false),
    received: sum(true),
    isFrequent: payee != null || group.length >= frequentPersonCount,
    payeeId: payee?.id,
    pinned: payee?.pinned ?? false,
    lastSeen: byDate.isEmpty ? null : byDate.first.date,
  );
}
