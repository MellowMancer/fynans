import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_settings_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

void main() {
  testWidgets('"Same as…" merges the card\'s party into the picked recipient',
      (tester) async {
    final card = aTransaction(party: 'john@okhdfc', date: DateTime(2026, 7));
    final transactions = FakeTransactionRepository()
      ..seed([card, aTransaction(party: 'John Bloke', date: DateTime(2026, 6))]);
    final payees = FakePayeeRepository();

    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(value: payees),
      ],
      child: BlocProvider(
        create: (_) => DeveloperModeCubit(FakeSettingsRepository()),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: TransactionListItem(transaction: card)),
        ),
      ),
    ));

    await tester.tap(find.text('john@okhdfc'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Same as…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Bloke'));
    await tester.pumpAndSettle();

    final directory = payees.directory;
    expect(directory.payees.single.name, 'John Bloke');
    expect(directory.aliases.map((a) => a.alias),
        unorderedEquals(['john@okhdfc', 'john bloke']));
  });
}
