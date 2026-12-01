import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/recipients_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

void main() {
  testWidgets('frequent recipients are listed, one-offs are under Seen once',
      (tester) async {
    final transactions = FakeTransactionRepository();
    // Money both ways makes Ravi a person, so he shows under People.
    await transactions.saveTransaction(aTransaction(party: 'Ravi Kumar'));
    await transactions
        .saveTransaction(aTransaction(party: 'Ravi Kumar', isInflow: true));
    await transactions.saveTransaction(aTransaction(party: 'Once Only'));

    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(
            value: FakePayeeRepository()),
      ],
      child: MaterialApp(
          theme: AppTheme.light(), home: const RecipientsScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Ravi Kumar'), findsOneWidget);
    // Search covers every type and the one-offs.
    await tester.enterText(find.byType(TextField), 'once');
    await tester.pumpAndSettle();
    expect(find.text('Seen once (1)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
