import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/use_cases/build_people.dart';

import '../support/builders.dart';

void main() {
  final jan = DateTime(2026, 1, 10), feb = DateTime(2026, 2, 10);

  Person only(List<Person> list, String name) =>
      list.singleWhere((r) => r.name == name);

  test('spellings with one normalised form are one person', () {
    final list = buildPeople(
      transactions: [
        aTransaction(party: 'JOHN BLOKE', amount: 100, date: jan),
        aTransaction(party: 'Mr John Bloke', amount: 50, date: feb),
      ],
      directory: const PayeeDirectory(),
    );
    final john = list.single;
    expect(john.count, 2);
    expect(john.spent, 150);
    expect(john.name, 'Mr John Bloke', reason: 'the latest spelling');
    expect(john.isStored, isFalse);
    expect(john.key, '${Person.implicitPrefix}john bloke');
  });

  test('two or more transactions make a person frequent; one does not',
      () {
    final list = buildPeople(
      transactions: [
        aTransaction(party: 'Cafe A'),
        aTransaction(party: 'Cafe A'),
        aTransaction(party: 'Cafe B'),
      ],
      directory: const PayeeDirectory(),
    );
    expect(only(list, 'Cafe A').isFrequent, isTrue);
    expect(only(list, 'Cafe B').isFrequent, isFalse);
  });

  test('merged spellings are one person with the stored name and type',
      () {
    final john = Payee(
        id: 'p1',
        name: 'John',
        type: PersonType.person,
        createdAt: jan);
    final list = buildPeople(
      transactions: [
        aTransaction(party: 'john@okhdfc', amount: 10, date: jan),
        aTransaction(
            party: 'JOHN BLOKE', amount: 5, date: feb, isInflow: true),
      ],
      directory: PayeeDirectory(payees: [
        john,
      ], aliases: const [
        PayeeAlias(alias: 'john@okhdfc', payeeId: 'p1'),
        PayeeAlias(alias: 'john bloke', payeeId: 'p1'),
      ]),
    );
    final r = list.single;
    expect(r.name, 'John');
    expect(r.type, PersonType.person);
    expect(r.spent, 10);
    expect(r.received, 5);
    expect(r.isFrequent, isTrue);
    expect(r.spellings, ['JOHN BLOKE', 'john@okhdfc']);
  });

  test('a stored payee is listed even with no transactions, and pinned first',
      () {
    final list = buildPeople(
      transactions: [aTransaction(party: 'Cafe A', date: feb)],
      directory: PayeeDirectory(
        payees: [Payee(id: 'p1', name: 'Mum', pinned: true, createdAt: jan)],
      ),
    );
    expect(list.map((r) => r.name), ['Mum', 'Cafe A']);
    expect(list.first.count, 0);
    expect(list.first.isFrequent, isTrue);
  });

  test("a transaction under a payee's name joins that payee", () {
    final list = buildPeople(
      transactions: [aTransaction(party: 'john'), aTransaction(party: 'JB')],
      directory: PayeeDirectory(
        payees: [Payee(id: 'p1', name: 'John', createdAt: jan)],
        aliases: const [PayeeAlias(alias: 'jb', payeeId: 'p1')],
      ),
    );
    expect(list.single.name, 'John');
    expect(list.single.count, 2);
  });

  test('personNameByParty maps every spelling to its person name', () {
    final names = personNameByParty(
      transactions: [
        aTransaction(party: 'john@okhdfc'),
        aTransaction(party: ' JOHN BLOKE '),
        aTransaction(party: 'Cafe'),
      ],
      directory: PayeeDirectory(
        payees: [Payee(id: 'p1', name: 'John', createdAt: jan)],
        aliases: const [
          PayeeAlias(alias: 'john@okhdfc', payeeId: 'p1'),
          PayeeAlias(alias: 'john bloke', payeeId: 'p1'),
        ],
      ),
    );
    expect(names,
        {'john@okhdfc': 'John', 'JOHN BLOKE': 'John', 'Cafe': 'Cafe'});
  });

  test('payeeNamesByAlias maps stored spellings and names to the name', () {
    final names = payeeNamesByAlias(PayeeDirectory(
      payees: [Payee(id: 'p1', name: 'John', createdAt: jan)],
      aliases: const [PayeeAlias(alias: 'john@okhdfc', payeeId: 'p1')],
    ));
    expect(names, {'john': 'John', 'john@okhdfc': 'John'});
  });
}
