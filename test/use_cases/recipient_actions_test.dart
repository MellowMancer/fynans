import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/use_cases/build_recipients.dart';
import 'package:fynans/use_cases/recipient_actions.dart';

import '../fakes/fake_payee_repository.dart';
import '../support/builders.dart';

void main() {
  late FakePayeeRepository payees;
  late RecipientActions actions;
  final transactions = [
    aTransaction(party: 'john@okhdfc', date: DateTime(2026, 1, 1)),
    aTransaction(party: 'john@okhdfc', date: DateTime(2026, 1, 2)),
    aTransaction(party: 'JOHN BLOKE', date: DateTime(2026, 1, 3)),
    aTransaction(party: 'JOHN BLOKE', date: DateTime(2026, 1, 4)),
  ];

  List<Recipient> recipients() => buildRecipients(
      transactions: transactions, directory: payees.directory);

  setUp(() {
    payees = FakePayeeRepository();
    actions = RecipientActions(payees, now: () => DateTime(2026, 2, 1));
  });

  test('renaming an implicit recipient stores it with its spelling', () async {
    await actions.edit(recipients().first, const RecipientEdit(name: '  John  '));

    expect(payees.directory.payees.single.name, 'John');
    final john = recipients().singleWhere((r) => r.isStored);
    expect(john.name, 'John');
    expect(john.aliases, {'john bloke'});
  });

  test('merging two implicit recipients makes one, under the chosen name',
      () async {
    final [a, b] = recipients();
    await actions.merge(a, [b], name: 'John');

    final list = recipients();
    expect(list.single.name, 'John');
    expect(list.single.count, 4);
    expect(list.single.aliases, {'john@okhdfc', 'john bloke'});
  });

  test('merging into a stored payee keeps its pin', () async {
    final [a, b] = recipients();
    await actions.setPinned(a, true);
    final stored = recipients().singleWhere((r) => r.isStored);
    final other = recipients().singleWhere((r) => !r.isStored);

    await actions.merge(other, [stored]);

    expect(payees.directory.payees, hasLength(1));
    expect(recipients().single.pinned, isTrue);
    expect(b, isNotNull);
  });

  test('splitting off a spelling makes it a recipient of its own', () async {
    final [a, b] = recipients();
    await actions.merge(a, [b], name: 'John');

    await actions.splitOff('john@okhdfc');

    expect(recipients(), hasLength(2));
  });

  test('one edit of an implicit recipient stores one payee with every change',
      () async {
    final bloke = recipients().singleWhere((r) => r.name == 'JOHN BLOKE');
    await actions.edit(
      bloke,
      const RecipientEdit(
          name: 'John', type: RecipientType.person, added: {'J Bloke'}),
    );

    final payee = payees.directory.payees.single;
    expect(payee.name, 'John');
    expect(payee.type, RecipientType.person);
    expect(payees.directory.aliases.map((a) => a.alias),
        unorderedEquals(['john bloke', 'j bloke']));
  });

  test('a blank name keeps the old one, and no type keeps it automatic',
      () async {
    await actions.edit(recipients().first, const RecipientEdit(name: '  '));

    final payee = payees.directory.payees.single;
    expect(payee.name, 'JOHN BLOKE');
    expect(payee.type, isNull);
  });

  test('a removed spelling is split off into a recipient of its own',
      () async {
    final [a, b] = recipients();
    await actions.merge(a, [b], name: 'John');
    final john = recipients().single;

    await actions.edit(
        john, const RecipientEdit(name: 'John', removed: {'john@okhdfc'}));

    expect(recipients(), hasLength(2));
  });

  test('an added spelling stores the recipient with both spellings',
      () async {
    final bloke = recipients().singleWhere((r) => r.name == 'JOHN BLOKE');
    await actions.edit(
        bloke, const RecipientEdit(name: '', added: {'  Mr J. Bloke '}));

    expect(payees.directory.aliases.map((a) => a.alias),
        unorderedEquals(['john bloke', 'j bloke']));
  });

  test("another recipient's spelling moves, and the two become one",
      () async {
    final bloke = recipients().singleWhere((r) => r.name == 'JOHN BLOKE');
    await actions.edit(
        bloke, const RecipientEdit(name: '', added: {'john@okhdfc'}));

    final list = recipients();
    expect(list.single.count, 4);
    expect(list.single.aliases, {'john bloke', 'john@okhdfc'});
  });

  test('a blank added spelling is ignored', () async {
    final bloke = recipients().singleWhere((r) => r.name == 'JOHN BLOKE');
    await actions.edit(bloke, const RecipientEdit(name: '', added: {'   '}));

    expect(payees.directory.aliases.map((a) => a.alias), ['john bloke']);
  });
}
