import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/detected_card_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/ui/screens/add_card_screen.dart';
import 'package:fynans/ui/screens/card_detail_screen.dart';
import 'package:fynans/ui/screens/cards_screen.dart';
import 'package:fynans/ui/theme/app_theme.dart';
import 'package:fynans/ui/utils/formatters.dart';
import 'package:fynans/ui/widgets/common/common.dart';

import '../fakes/fake_card_repository.dart';
import '../fakes/fake_card_statement_repository.dart';
import '../fakes/fake_detected_card_repository.dart';
import '../fakes/fake_transaction_repository.dart';
import '../support/builders.dart';

void main() {
  late FakeTransactionRepository transactionRepository;
  late FakeCardRepository cardRepository;
  late FakeDetectedCardRepository detectedCardRepository;
  late FakeCardStatementRepository statementRepository;

  setUp(() {
    transactionRepository = FakeTransactionRepository();
    cardRepository = FakeCardRepository();
    detectedCardRepository = FakeDetectedCardRepository();
    statementRepository = FakeCardStatementRepository();
  });

  tearDown(() async {
    await transactionRepository.dispose();
    await cardRepository.dispose();
    await detectedCardRepository.dispose();
    await statementRepository.dispose();
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        // Wraps MaterialApp itself, not `home:` — a pushed route (add card,
        // card detail) lives outside `home:`'s own subtree and needs the
        // providers to sit above the Navigator to see them, same as
        // main.dart's real composition root.
        providers: [
          RepositoryProvider<TransactionRepository>.value(
              value: transactionRepository),
          RepositoryProvider<CardRepository>.value(value: cardRepository),
          RepositoryProvider<DetectedCardRepository>.value(
              value: detectedCardRepository),
          RepositoryProvider<CardStatementRepository>.value(
              value: statementRepository),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const CardsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty state shown when no cards are registered', (tester) async {
    await pumpScreen(tester);

    expect(find.text('No cards yet'), findsOneWidget);
    expect(find.byIcon(Icons.credit_card_outlined), findsOneWidget);
  });

  testWidgets('a registered card renders its tile with issuer and last4',
      (tester) async {
    cardRepository.seed([
      aCard(issuer: 'HDFC', last4: '1234'),
    ]);

    await pumpScreen(tester);

    expect(find.textContaining('HDFC', findRichText: true), findsWidgets);
    expect(find.textContaining('1234', findRichText: true), findsWidgets);
    expect(find.text('No cards yet'), findsNothing);
  });

  testWidgets(
      'a card with a matched transaction shows spent, not available equal to full limit',
      (tester) async {
    final card = aCard(creditLimit: 50000);
    cardRepository.seed([card]);
    transactionRepository.seed([
      aTransaction(
        amount: 259,
        date: DateTime(2026, 1, 15),
        cardId: card.id,
      ),
    ]);

    await pumpScreen(tester);

    // 50000 - 259 = 49741 available; the tile shows both figures somewhere.
    expect(find.textContaining('49,741', findRichText: true), findsWidgets);
  });

  testWidgets('the add-card FAB opens AddCardScreen', (tester) async {
    cardRepository.seed([aCard()]);

    await pumpScreen(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(AddCardScreen), findsOneWidget);
  });

  testWidgets('tapping a card tile opens its detail screen', (tester) async {
    cardRepository.seed([aCard()]);

    await pumpScreen(tester);

    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();

    expect(find.byType(CardDetailScreen), findsOneWidget);
    expect(find.text('No transactions yet'), findsOneWidget);
  });

  group('DetectedCardsBanner', () {
    testWidgets('a pending sighting prompts even with zero registered cards',
        (tester) async {
      detectedCardRepository
          .seed([aSighting(issuerGuess: 'HDFC', last4: '1234')]);

      await pumpScreen(tester);

      expect(find.textContaining('HDFC', findRichText: true), findsWidgets);
      expect(find.textContaining('1234', findRichText: true), findsWidgets);
      expect(find.text('No cards yet'), findsOneWidget,
          reason: 'the empty state below the banner is unaffected');
    });

    testWidgets('nothing renders when there is no pending sighting',
        (tester) async {
      await pumpScreen(tester);

      expect(find.text('Not mine'), findsNothing);
      expect(find.text('Detected card'), findsNothing);
    });

    testWidgets('"Not mine" dismisses the sighting', (tester) async {
      detectedCardRepository.seed([aSighting()]);
      await pumpScreen(tester);

      await tester.tap(find.text('Not mine'));
      await tester.pumpAndSettle();

      expect(find.text('Not mine'), findsNothing);
      expect(detectedCardRepository.all.single.dismissed, isTrue);
    });

    testWidgets('"Add card" opens AddCardScreen pre-filled from the sighting',
        (tester) async {
      detectedCardRepository.seed([aSighting(issuerGuess: 'HDFC')]);
      await pumpScreen(tester);

      await tester.tap(find.text('Add card'));
      await tester.pumpAndSettle();

      expect(find.byType(AddCardScreen), findsOneWidget);
      final issuerField =
          tester.widget<TextFormField>(find.byType(TextFormField).first);
      expect(issuerField.controller!.text, 'HDFC');
    });
  });

  testWidgets(
      'a debit card shows its spending this month and its account, with no '
      'limit figures', (tester) async {
    cardRepository.seed([
      aCard(type: CardType.debit, accountLast4: '4321'),
    ]);
    await pumpScreen(tester);

    expect(find.text('Debit'), findsOneWidget);
    expect(find.text('SPENT THIS MONTH'), findsOneWidget);
    expect(find.text('FROM A/C •••• 4321'), findsOneWidget);
    expect(find.text('AVAILABLE'), findsNothing);
    expect(find.textContaining('% USED'), findsNothing);
  });

  testWidgets('a debit card shows money in green, a credit card in mango',
      (tester) async {
    cardRepository.seed([
      aCard(id: 1, type: CardType.debit, accountLast4: '4321'),
      aCard(id: 2, last4: '9876', creditLimit: 100000),
    ]);
    await pumpScreen(tester);

    MoneyTone toneOf(String label) => tester
        .widget<AppMetricTile>(find.widgetWithText(AppMetricTile, label))
        .tone;
    expect(toneOf('INCOME THIS MONTH'), MoneyTone.positive);
    expect(toneOf('AVAILABLE'), MoneyTone.accent);
    expect(toneOf('SPENT THIS MONTH'), MoneyTone.neutral);
    expect(toneOf('SPENT'), MoneyTone.neutral);
  });

  testWidgets("a debit card shows this month's income next to its spending",
      (tester) async {
    final debit = aCard(type: CardType.debit);
    cardRepository.seed([debit]);
    transactionRepository.seed([
      aTransaction(
        amount: 12345,
        date: DateTime.now(),
        isInflow: true,
        card: debit,
      ),
    ]);
    await pumpScreen(tester);

    expect(find.text('INCOME THIS MONTH'), findsOneWidget);
    expect(find.textContaining('12,345.00', findRichText: true), findsWidgets);
  });

  group('closed and untracked cards', () {
    PaymentCard closedCard() => aCard(
          issuer: 'AXIS',
          last4: '4321',
          status: CardStatus.closed,
          closedOn: DateTime(2026, 7, 31),
        );

    testWidgets('sit in a collapsed section that shows what they hide',
        (tester) async {
      final closed = closedCard();
      cardRepository.seed([
        aCard(),
        closed,
      ]);
      transactionRepository.seed([
        aTransaction(
          amount: 300,
          date: DateTime(2026, 8, 2),
          card: closed,
        ),
      ]);
      await pumpScreen(tester);

      expect(find.text('CLOSED AND UNTRACKED (1)'), findsOneWidget);
      expect(find.textContaining('4321', findRichText: true), findsNothing,
          reason: 'the section starts collapsed');

      await tester.tap(find.text('CLOSED AND UNTRACKED (1)'));
      await tester.pumpAndSettle();

      expect(find.textContaining('4321', findRichText: true), findsWidgets);
      expect(
        find.text('HIDES 1 TRANSACTION (${Fmt.money(300)})'),
        findsOneWidget,
      );
    });

    testWidgets(
        'with no active card, the page shows the section, not the '
        'empty state', (tester) async {
      cardRepository.seed([closedCard()]);
      await pumpScreen(tester);

      expect(find.text('No cards yet'), findsNothing);
      expect(find.text('CLOSED AND UNTRACKED (1)'), findsOneWidget);
    });
  });
}
