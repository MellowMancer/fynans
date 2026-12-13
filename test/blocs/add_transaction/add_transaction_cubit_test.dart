import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/adapters/blocs/add_transaction/add_transaction_cubit.dart';
import 'package:fynans/adapters/blocs/add_transaction/add_transaction_state.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';

import '../../fakes/fake_payee_repository.dart';
import '../../fakes/fake_transaction_repository.dart';
import '../../support/builders.dart';

/// Fails every save with an error text that contains the row, like a real
/// database error can.
class _FailingSaves extends FakeTransactionRepository {
  @override
  Future<void> saveTransaction(Transaction transaction) async =>
      throw StateError('SQL error: INSERT party = ${transaction.party}');
}

void main() {
  group('AddTransactionCubit', () {
    late FakeTransactionRepository repo;

    setUp(() => repo = FakeTransactionRepository());

    test('a second save while the first runs is ignored', () async {
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      Future<void> save() => cubit.save(
            amount: '80',
            party: 'Cafe',
            group: '',
            tags: const [],
            isInflow: false,
            date: DateTime(2026, 7, 5),
          );
      // A double tap: the second call starts before the first one ends.
      await Future.wait([save(), save()]);

      final saved = await repo.fetchTransactionsInRange(
          range: DateRange.month(DateTime(2026, 7)));
      expect(saved, hasLength(1));
    });

    test('a valid save persists a correctly-constructed transaction', () async {
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AddTransactionState>()
              .having((s) => s.status, 'status', SaveStatus.inProgress),
          isA<AddTransactionState>()
              .having((s) => s.status, 'status', SaveStatus.success),
        ]),
      );

      await cubit.save(
        amount: '120.50',
        party: 'Cafe',
        group: 'Food, Outing',
        tags: ['food'],
        isInflow: false,
        note: 'lunch',
        date: DateTime(2026, 7, 5),
      );
      await expectation;

      final saved = await repo.fetchTransactionsInRange(
          range: DateRange.month(DateTime(2026, 7)));
      expect(saved, hasLength(1));
      final t = saved.single;
      expect(t.amount, 120.50);
      expect(t.party, 'Cafe');
      expect(t.group, ['Food', 'Outing']);
      expect(t.tags, ['food']);
      expect(t.isInflow, isFalse);
      expect(t.note, 'lunch');
    });

    test('a picked kind is saved', () async {
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      await cubit.save(
        amount: '500',
        party: 'Savings',
        group: '',
        tags: ['food'],
        isInflow: false,
        date: DateTime(2026, 7, 5),
        kind: TransactionKind.transfer,
      );

      final saved = await repo.fetchTransactionsInRange(
          range: DateRange.month(DateTime(2026, 7)));
      expect(saved.single.kind, TransactionKind.transfer);
    });

    test('a failed save shows a plain message, not the error text', () async {
      final cubit = AddTransactionCubit(_FailingSaves());
      addTearDown(cubit.close);

      await cubit.save(
        amount: '500',
        party: 'Secret Shop',
        group: '',
        tags: ['food'],
        isInflow: false,
        date: DateTime(2026, 7, 5),
      );

      expect(cubit.state.status, SaveStatus.failure);
      expect(cubit.state.message, AddTransactionCubit.saveFailedMessage);
    });

    test('loading suggestions exposes groups and parties from the repo',
        () async {
      repo.seed([
        aTransaction(group: ['Food'], party: 'Cafe'),
        aTransaction(group: ['Rent'], party: 'Landlord'),
      ]);
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      await cubit.loadSuggestions();

      expect(cubit.state.groups, containsAll(['Food', 'Rent']));
      expect(cubit.state.parties, containsAll(['Cafe', 'Landlord']));
    });

    test('person names come first in the party suggestions', () async {
      repo.seed([aTransaction(party: 'john@okhdfc')]);
      final payees = FakePayeeRepository();
      await payees.save(Payee(id: 'p1', name: 'John', createdAt: DateTime(2026)));
      final cubit = AddTransactionCubit(repo, payees: payees);
      addTearDown(cubit.close);

      await cubit.loadSuggestions();

      expect(cubit.state.parties, ['John', 'john@okhdfc']);
    });

    test('an invalid amount is rejected and nothing is saved', () async {
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<AddTransactionState>()
              .having((s) => s.status, 'status', SaveStatus.inProgress),
          isA<AddTransactionState>()
              .having((s) => s.status, 'status', SaveStatus.invalid)
              .having((s) => s.message, 'message', isNotNull),
        ]),
      );

      await cubit.save(
        amount: 'abc',
        party: 'Cafe',
        group: '',
        tags: ['food'],
        isInflow: false,
        note: null,
        date: DateTime(2026, 7, 5),
      );
      await expectation;

      final saved = await repo.fetchTransactionsInRange(
          range: DateRange.month(DateTime(2026, 7)));
      expect(saved, isEmpty);
    });

    test('a credit with a blank party defaults the party to "Me"', () async {
      final cubit = AddTransactionCubit(repo);
      addTearDown(cubit.close);

      await cubit.save(
        amount: '500',
        party: '',
        group: '',
        tags: ['salary'],
        isInflow: true,
        note: null,
        date: DateTime(2026, 7, 5),
      );

      final saved = await repo.fetchTransactionsInRange(
          range: DateRange.month(DateTime(2026, 7)));
      expect(saved.single.party, 'Me');
      expect(saved.single.isInflow, isTrue);
    });
  });
}
