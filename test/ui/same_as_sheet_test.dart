import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/blocs/developer_mode/developer_mode_cubit.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/recipient_detail_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';

import '../fakes/fake_payee_repository.dart';
import '../fakes/fake_settings_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

void main() {
  late FakePayeeRepository payees;
  final card = aTransaction(party: 'john@okhdfc', date: DateTime(2026, 7));

  /// A card, expanded, with its party's sheet open.
  Future<void> openPartySheet(WidgetTester tester,
      {bool canOpenRecipient = true}) async {
    final transactions = FakeTransactionRepository()
      ..seed([card, aTransaction(party: 'John Bloke', date: DateTime(2026, 6))]);
    payees = FakePayeeRepository();
    await tester.pumpWidget(MultiRepositoryProvider(
      providers: [
        RepositoryProvider<TransactionRepository>.value(value: transactions),
        RepositoryProvider<PayeeRepository>.value(value: payees),
      ],
      child: BlocProvider(
        create: (_) => DeveloperModeCubit(FakeSettingsRepository()),
        child: MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: TransactionListItem(
                transaction: card, canOpenRecipient: canOpenRecipient),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('john@okhdfc'));
    await tester.pumpAndSettle();
    // The party in the details, a link; the first is the card's title.
    await tester.tap(find.text('john@okhdfc').last);
    await tester.pumpAndSettle();
  }

  testWidgets('"Same as another…" merges the party into the picked recipient',
      (tester) async {
    await openPartySheet(tester);
    await tester.tap(find.text('Same as another…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Bloke'));
    await tester.pumpAndSettle();

    final directory = payees.directory;
    expect(directory.payees.single.name, 'John Bloke');
    expect(directory.aliases.map((a) => a.alias),
        unorderedEquals(['john@okhdfc', 'john bloke']));
  });

  testWidgets('"Open recipient" opens the party\'s recipient page',
      (tester) async {
    await openPartySheet(tester);
    await tester.tap(find.text('Open recipient'));
    await tester.pumpAndSettle();

    expect(find.byType(RecipientDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on the recipient\'s own page, the sheet does not open it',
      (tester) async {
    await openPartySheet(tester, canOpenRecipient: false);

    expect(find.text('Open recipient'), findsNothing);
    expect(find.text('Same as another…'), findsOneWidget);
  });
}
