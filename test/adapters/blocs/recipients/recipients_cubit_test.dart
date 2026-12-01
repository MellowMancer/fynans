import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/recipients/recipients_cubit.dart';

import '../../../fakes/fake_payee_repository.dart';
import '../../../fakes/fake_transaction_repository.dart';
import '../../../support/builders.dart';

void main() {
  late FakeTransactionRepository transactions;
  late RecipientsCubit cubit;

  Future<RecipientsState> settled() async {
    await Future<void>.delayed(Duration.zero);
    return cubit.state;
  }

  setUp(() async {
    transactions = FakeTransactionRepository();
    for (final (party, day) in [
      ('j bloke', 1),
      ('j bloke', 2),
      ('John Bloke', 3),
      ('John Bloke', 4),
      ('Corner Cafe', 5),
    ]) {
      await transactions.saveTransaction(
          aTransaction(party: party, date: DateTime(2026, 1, day)));
    }
    cubit = RecipientsCubit(transactions, FakePayeeRepository())..load();
  });

  tearDown(() => cubit.close());

  test('builds the recipients, their transactions and a suggestion', () async {
    final state = await settled();
    expect(state.loading, isFalse);
    expect(state.recipients.map((r) => r.name).toSet(),
        {'John Bloke', 'j bloke', 'Corner Cafe'});
    final john = state.recipients.firstWhere((r) => r.name == 'John Bloke');
    expect(state.transactionsByKey[john.key], hasLength(2));
    expect(state.suggestions.single.reason, 'Same name');
  });

  test('a merge updates the list live', () async {
    final s = (await settled()).suggestions.single;
    await cubit.merge(s.a, [s.b], name: 'John');

    final state = await settled();
    final john = state.recipients.singleWhere((r) => r.name == 'John');
    expect(john.count, 4);
    expect(state.transactionsByKey[john.key], hasLength(4));
    expect(state.suggestions, isEmpty);
  });

  test('dismissing a suggestion removes it', () async {
    await cubit.dismissSuggestion((await settled()).suggestions.single);
    expect((await settled()).suggestions, isEmpty);
  });
}
