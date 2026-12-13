import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ui/widgets/transaction_list_item.dart';
import 'package:fynans/adapters/blocs/cards/cards_cubit.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/card_detail_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/widgets/period_bar.dart';
import 'package:fynans/ui/widgets/transaction_swipe_row.dart';
import 'package:fynans/ui/utils/formatters.dart';

import '../fakes/fake_card_repository.dart';
import '../fakes/fake_card_statement_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

/// Fails the first watch, like a database that is not ready yet.
class _FailsOnce extends FakeCardRepository {
  bool _failed = false;

  @override
  Stream<List<PaymentCard>> watchCards() {
    if (_failed) return super.watchCards();
    _failed = true;
    return Stream.error(StateError('SQL error'));
  }
}

Transaction spend(double amount, DateTime date, int cardId) =>
    aTransaction(amount: amount, date: date, cardId: cardId);

void main() {
  late FakeTransactionRepository transactionRepository;
  late FakeCardRepository cardRepository;
  late FakeCardStatementRepository statementRepository;
  late PaymentCard card;

  setUp(() {
    transactionRepository = FakeTransactionRepository();
    cardRepository = FakeCardRepository();
    statementRepository = FakeCardStatementRepository();
    card = aCard(creditLimit: 50000);
    cardRepository.seed([card]);
  });

  tearDown(() async {
    await transactionRepository.dispose();
    await cardRepository.dispose();
    await statementRepository.dispose();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<TransactionRepository>.value(
              value: transactionRepository),
          RepositoryProvider<CardRepository>.value(value: cardRepository),
          RepositoryProvider<CardStatementRepository>.value(
              value: statementRepository),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: BlocProvider(
            create: (context) => CardsCubit(
              context.read<TransactionRepository>(),
              context.read<CardRepository>(),
              context.read<CardStatementRepository>(),
            )..loadCards(),
            child: CardDetailScreen(cardId: card.id!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'defaults to the current month: a transaction from a different month '
      'is excluded from the list, but the all-time summary still counts it',
      (tester) async {
    final now = DateTime.now();
    final lastYear = DateTime(now.year - 1, now.month, 1);
    transactionRepository.seed([
      spend(1000, DateTime(now.year, now.month, 5), card.id!),
      spend(4000, lastYear, card.id!),
    ]);

    await pumpScreen(tester);

    // All-time available = 50000 - (1000 + 4000) = 45000 — the CardTile
    // summary counts both, even though only one is in the visible month.
    expect(find.textContaining('45,000', findRichText: true), findsWidgets);

    // Only the current-month transaction's row renders in the list.
    Finder inRow(String text) => find.descendant(
        of: find.byType(TransactionListItem), matching: find.text(text));
    // A card spend is money out, so the card shows a minus sign.
    expect(inRow('−${Fmt.money(1000, decimals: 0)}'), findsOneWidget);
    expect(inRow('−${Fmt.money(4000, decimals: 0)}'), findsNothing);
  });

  testWidgets('a row slides to Edit, Delete and Cancel', (tester) async {
    await transactionRepository
        .saveTransaction(spend(250, DateTime.now(), card.id!));
    await pumpScreen(tester);

    await tester.drag(find.byType(TransactionSwipeRow), const Offset(-500, 0));
    await tester.pumpAndSettle();

    // Inside the row: the app bar has an edit button of its own.
    Finder inRow(IconData icon) => find.descendant(
        of: find.byType(TransactionSwipeRow), matching: find.byIcon(icon));
    expect(inRow(Icons.edit_outlined), findsOneWidget);
    expect(inRow(Icons.delete_outline_rounded), findsOneWidget);
    expect(inRow(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('a failed load shows an error, and Retry shows the card',
      (tester) async {
    cardRepository = _FailsOnce()..seed([card]);
    await pumpScreen(tester);
    expect(find.text('Could not load the card'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Could not load the card'), findsNothing);
    expect(find.byType(PeriodBar), findsOneWidget);
  });

  testWidgets("the period's figures count only the period",
      (tester) async {
    final now = DateTime.now();
    transactionRepository.seed([
      spend(300, DateTime(now.year, now.month, 3), card.id!),
      spend(700, DateTime(now.year, now.month, 10), card.id!),
      spend(9999, DateTime(now.year - 1, now.month, 1), card.id!),
    ]);

    await pumpScreen(tester);

    // 300 + 700 = 1000 this month; the 9999 from last year is excluded.
    expect(find.textContaining('1,000', findRichText: true), findsWidgets);
    expect(find.textContaining('9,999', findRichText: true), findsNothing);
  });

  testWidgets(
      'empty state distinguishes "no transactions in this period" from '
      '"no transactions yet"', (tester) async {
    final now = DateTime.now();
    transactionRepository.seed([
      spend(500, DateTime(now.year - 1, now.month, 1), card.id!),
    ]);

    await pumpScreen(tester);

    expect(find.text('No transactions in this period'), findsOneWidget);
    expect(find.text('No transactions yet'), findsNothing);
  });

  testWidgets('truly empty card shows "No transactions yet"', (tester) async {
    await pumpScreen(tester);

    expect(find.text('No transactions yet'), findsOneWidget);
    expect(find.text('No transactions in this period'), findsNothing);
  });

  testWidgets(
      'a debit card shows Inflow, Net and Per day under the period; a credit '
      'card shows the money spent alone', (tester) async {
    await pumpScreen(tester);
    expect(find.text('Inflow'), findsNothing);

    card = aCard(id: 2, type: CardType.debit);
    cardRepository.seed([card]);
    await pumpScreen(tester);
    expect(find.text('Inflow'), findsOneWidget);
    expect(find.text('Net'), findsOneWidget);
    expect(find.text('Per day'), findsOneWidget);
  });

  testWidgets('a swipe to the right shows the previous month',
      (tester) async {
    final now = DateTime.now();
    transactionRepository.seed([
      spend(4321, DateTime(now.year, now.month - 1, 5), card.id!),
    ]);
    await pumpScreen(tester);
    expect(find.byType(TransactionSwipeRow), findsNothing);

    await tester.fling(find.byType(PeriodBar), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text(Fmt.monthYear(DateTime(now.year, now.month - 1))),
        findsOneWidget);
    expect(find.byType(TransactionSwipeRow), findsOneWidget);
  });

  testWidgets(
      'Remove card offers close and untrack for a card with history, with '
      'what each one hides', (tester) async {
    transactionRepository.seed([spend(450, DateTime.now(), card.id!)]);
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Remove card'));
    await tester.pumpAndSettle();

    expect(find.text('Close this card'), findsOneWidget);
    expect(find.text('Untrack this card'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    // Closed today, so today's spend stays. Untracked hides it.
    expect(find.text('Hides 0 transactions (${Fmt.money(0)}).'),
        findsOneWidget);
    expect(find.text('Hides 1 transaction (${Fmt.money(450)}).'),
        findsOneWidget);

    await tester.tap(find.text('Untrack this card'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    final stored = (await cardRepository.fetchCards()).single;
    expect(stored.status, CardStatus.untracked);
  });

  testWidgets('Remove card offers delete for a card with no history',
      (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Remove card'));
    await tester.pumpAndSettle();

    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Close this card'), findsNothing);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(await cardRepository.fetchCards(), isEmpty);
  });

  testWidgets(
      'a retired card shows what it hides and can be restored, with no '
      'remove or add button', (tester) async {
    transactionRepository.seed([spend(450, DateTime.now(), card.id!)]);
    await cardRepository.untrackCard(card);
    await pumpScreen(tester);

    expect(find.byTooltip('Remove card'), findsNothing);
    expect(find.byTooltip('Add transaction'), findsNothing);
    expect(
      find.text('Hides 1 transaction (${Fmt.money(450)}) from your lists '
          'and totals.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Restore card'));
    await tester.pumpAndSettle();

    expect((await cardRepository.fetchCards()).single.status,
        CardStatus.active);
    expect(find.byTooltip('Remove card'), findsOneWidget);
  });

  testWidgets('the card wears its type in block letters, with the issuer under it',
      (tester) async {
    await pumpScreen(tester);

    // Three texts: the label's halo, fill and outline.
    expect(find.text('CREDIT'), findsNWidgets(3));
    expect(find.text('Credit'), findsNothing);
    // The issuer shows once, on the card, not in the app bar too.
    expect(find.text(card.issuer), findsOneWidget);
  });
}
