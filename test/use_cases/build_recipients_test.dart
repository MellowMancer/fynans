import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/use_cases/build_recipients.dart';

import '../support/builders.dart';

void main() {
  final jan = DateTime(2026, 1, 10), feb = DateTime(2026, 2, 10);

  Recipient only(List<Recipient> list, String name) =>
      list.singleWhere((r) => r.name == name);

  test('spellings with one normalised form are one recipient', () {
    final list = buildRecipients(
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
    expect(john.key, '${Recipient.implicitPrefix}john bloke');
  });

  test('two or more transactions make a recipient frequent; one does not',
      () {
    final list = buildRecipients(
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

  test('merged spellings are one recipient with the stored name and type',
      () {
    final john = Payee(
        id: 'p1',
        name: 'John',
        type: RecipientType.person,
        createdAt: jan);
    final list = buildRecipients(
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
    expect(r.type, RecipientType.person);
    expect(r.spent, 10);
    expect(r.received, 5);
    expect(r.isFrequent, isTrue);
    expect(r.spellings, ['JOHN BLOKE', 'john@okhdfc']);
  });

  test('a stored payee is listed even with no transactions, and pinned first',
      () {
    final list = buildRecipients(
      transactions: [aTransaction(party: 'Cafe A', date: feb)],
      directory: PayeeDirectory(
        payees: [Payee(id: 'p1', name: 'Mum', pinned: true, createdAt: jan)],
      ),
    );
    expect(list.map((r) => r.name), ['Mum', 'Cafe A']);
    expect(list.first.count, 0);
    expect(list.first.isFrequent, isTrue);
  });
}
