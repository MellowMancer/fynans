import 'dart:convert';
import 'package:fynans/entities/card_statement.dart';
import 'package:fynans/entities/detected_card.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/detected_card_repository.dart';
import 'package:fynans/ports/missing_card_exception.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/adapters/sms/parsed_sms_fields.dart';
import 'package:fynans/adapters/sms/parsed_transaction.dart';
import 'package:fynans/use_cases/new_transaction_kind.dart';
import 'package:fynans/adapters/sms/sms_parser_service.dart';
import 'package:fynans/use_cases/guess_card_issuer.dart';
import 'package:fynans/use_cases/match_transaction_to_card.dart';

/// Turns a bank-transaction SMS into a saved [Transaction], or a card
/// statement SMS into a saved [CardStatement] — never both for the same SMS.
class TransactionSmsIngestor {
  final SmsParserService _parser;
  final TransactionRepository _repository;
  final CardRepository _cardRepository;
  final DetectedCardRepository _detectedCardRepository;
  final CardStatementRepository _statementRepository;

  /// Fetched once and reused for this instance's lifetime, not per [ingest]
  /// call — `SmsIntakeService.catchUp` creates one ingestor and calls
  /// [ingest] up to 1000 times per launch sweep.
  Future<List<PaymentCard>>? _cardsFuture;

  TransactionSmsIngestor({
    required TransactionRepository repository,
    required CardRepository cardRepository,
    required DetectedCardRepository detectedCardRepository,
    required CardStatementRepository statementRepository,
  })  : _parser = SmsParserService(),
        _repository = repository,
        _cardRepository = cardRepository,
        _detectedCardRepository = detectedCardRepository,
        _statementRepository = statementRepository;

  Future<List<PaymentCard>> _cards() =>
      _cardsFuture ??= _cardRepository.fetchCards();

  /// Returns true if a new transaction was saved. A recognized statement SMS
  /// returns false too — it saves a [CardStatement], never a [Transaction] —
  /// so callers counting "transactions imported" (`SmsIntakeService.catchUp`)
  /// don't have to distinguish the two.
  Future<bool> ingest({
    required String sender,
    required String body,
    required DateTime date,
  }) async {
    try {
      return await _ingest(sender: sender, body: body, date: date);
    } on MissingCardException {
      // The user deleted the card after this sweep read the card list. Read
      // the list again, and import the SMS as if the card was never added.
      _cardsFuture = null;
      return ingest(sender: sender, body: body, date: date);
    }
  }

  Future<bool> _ingest({
    required String sender,
    required String body,
    required DateTime date,
  }) async {
    final statement = _parser.parseCardStatement(
      sender: sender,
      body: body,
      date: date,
    );
    if (statement != null) {
      final card = matchCard(
        await _cards(),
        last4: statement.cardLast4,
        sender: sender,
      );
      if (card?.id != null) {
        final smsId = smsIdFor(sender: sender, body: body, date: date);
        await _statementRepository.importStatement(CardStatement()
          ..cardId = card!.id!
          ..statementDate = statement.statementDate
          ..dueDate = statement.dueDate
          ..totalDue = statement.totalDue
          ..minimumDue = statement.minimumDue
          ..smsId = smsId
          ..smsBody = body);
      }
      // Unmatched → drop, same as an unmatched card transaction, minus the
      // detected-card sighting: a statement alone (no spend yet) is a
      // thinner signal that the card is actually the user's.
      return false;
    }

    final details = _parser.parseTransactionDetails(
      sender: sender,
      body: body,
      date: date,
    );
    if (details == null) return false;
    // Only money-moving SMS become transactions.
    if (details.type != TransactionType.debit &&
        details.type != TransactionType.credit) {
      return false;
    }

    final card = await _cardFor(details, sender);
    // Every money-moving SMS is saved, matched to a card or not. Real money
    // is never guess-attributed to a card: an unmatched card SMS is saved
    // with no card, so it counts at once. Its digits are kept, and a
    // sighting of the card or account asks the user to register it;
    // registering it links the row (see relinkTransactionToCard below).
    final cardId = card?.id;
    final cardAvailableLimit =
        card?.type == CardType.credit ? details.availableLimit : null;

    final isInflow = details.type == TransactionType.credit;
    final party = (details.merchant?.trim().isNotEmpty ?? false)
        ? details.merchant!.trim()
        : sender;

    // De-dupe on raw SMS identity: keeps the launch sweep idempotent while
    // distinct SMS sharing minute+amount+party still import separately.
    final smsId = smsIdFor(sender: sender, body: body, date: date);

    final kind = details.isRepayment
        ? TransactionKind.repayment
        : details.isRefund
            ? TransactionKind.refund
            : newTransactionKind(
                isInflow: isInflow,
                card: card,
                onCreditCard: details.isCreditCard,
              );

    final t = Transaction()
      ..amount = details.amount
      ..date = details.date
      ..isInflow = isInflow
      ..kind = kind
      ..party = party
      ..tags = <String>[]
      ..group = <String>[]
      ..smsId = smsId
      // Keep the original text so the UI can show what was parsed.
      ..smsBody = body
      ..cardId = cardId
      ..cardAvailableLimit = cardAvailableLimit;
    applyParsedSmsFields(t, details, sender: sender, cardIssuer: card?.issuer);
    if (card == null) await _recordSighting(t, details, date);

    final imported = await _repository.importTransaction(t);
    if (imported) return true;

    // Already on disk under this smsId — the common case is just a repeat
    // scan (nothing to do). But if this is a matched card SMS, the existing
    // row may have been imported before the SMS was recognised as a card SMS,
    // so it has no card, and its kind ignores the card. Link it to the card
    // and set the kind for that card now, because importTransaction's
    // insert-or-ignore has no way to do that itself.
    if (cardId != null) {
      return _repository.relinkTransactionToCard(
        smsId: smsId,
        cardId: cardId,
        kind: kind,
        cardAvailableLimit: cardAvailableLimit,
      );
    }
    return false;
  }

  /// The registered card that an SMS belongs to. An SMS that says
  /// "credit card" only matches a credit card. A debit card SMS, or one that
  /// names a card only by its digits ("HDFC Bank Card 1234"), matches a card
  /// of either type. A bank account SMS matches the debit card that draws
  /// from that account, by its account digits.
  Future<PaymentCard?> _cardFor(
      ParsedTransactionDetails details, String sender) async {
    final cards = await _cards();
    if (!details.isCreditCard && details.cardLast4 == null) {
      return matchCard(
        cards.where((c) => c.type == CardType.debit).toList(),
        last4: details.accountNumber,
        sender: sender,
        digitsOf: (c) => c.accountLast4,
      );
    }
    final candidates = details.isCreditCard
        ? cards.where((c) => c.type == CardType.credit).toList()
        : cards;
    return matchCard(candidates, last4: details.cardLast4, sender: sender);
  }

  /// Records the card or bank account that an unmatched SMS names, so that
  /// the user is prompted to register it. [t] carries the digits that the
  /// SMS gave: a credit card, a debit card, or only a bank account.
  Future<void> _recordSighting(
      Transaction t, ParsedTransactionDetails details, DateTime date) async {
    final type = details.isCreditCard
        ? SightingType.creditCard
        : t.cardLast4 != null
            ? SightingType.debitCard
            : SightingType.account;
    final digits =
        type == SightingType.account ? t.accountLast4 : t.cardLast4;
    if (digits == null) return;
    final sender = t.sender!;
    await _detectedCardRepository.recordSighting(
      sender: sender,
      issuerGuess: guessCardIssuer(sender),
      type: type,
      last4: t.cardLast4,
      accountLast4: t.accountLast4,
      seenAt: date,
    );
  }
}

/// Deterministic identity of a raw SMS, derived purely from its content

String smsIdFor({
  required String sender,
  required String body,
  required DateTime date,
}) {
  const int fnvOffsetBasis = 0xcbf29ce484222325;
  const int fnvPrime = 0x100000001b3;

  final payload = utf8.encode(
    '$sender\u0000$body\u0000${date.millisecondsSinceEpoch}',
  );

  var hash = fnvOffsetBasis;
  for (final byte in payload) {
    hash ^= byte;
    hash = hash * fnvPrime; // wraps at 64 bits
  }

  // Emit as two unsigned 32-bit halves so the text form is always positive.
  final high = (hash >> 32).toUnsigned(32).toRadixString(16).padLeft(8, '0');
  final low = hash.toUnsigned(32).toRadixString(16).padLeft(8, '0');
  return '$high$low';
}
