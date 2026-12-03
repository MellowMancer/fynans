import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/card_statement.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/card_repository.dart';
import 'package:fynans/ports/card_statement_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/use_cases/remove_card.dart';
import 'package:fynans/use_cases/summarise_card.dart';
import 'cards_state.dart';

/// Streams every card's summary, transactions, and latest statement, live:
/// reacts to a card being added/deleted, to that card's own transactions
/// changing (an SMS import, a manual entry), and to a new statement SMS
/// arriving — same as [TransactionCubit] does for the month.
///
/// Fans out two subscriptions per card on top of the cards subscription
/// itself: [TransactionRepository.listenToTransactionsForCard] and
/// [CardStatementRepository.watchLatestStatement] are both per-card, not a
/// single combined stream.
class CardsCubit extends Cubit<CardsState> {
  final TransactionRepository _repository;
  final CardRepository _cardRepository;
  final CardStatementRepository _statementRepository;

  StreamSubscription<List<PaymentCard>>? _cardsSubscription;
  final Map<int, StreamSubscription<List<Transaction>>> _txnSubscriptions = {};
  final Map<int, List<Transaction>> _transactionsByCard = {};
  final Map<int, StreamSubscription<CardStatement?>> _statementSubscriptions =
      {};
  final Map<int, CardStatement?> _statementByCard = {};
  List<PaymentCard> _cards = const [];

  /// Bumped per [loadCards] call so a late event from a superseded
  /// subscription set can be discarded instead of overwriting current state.
  int _generation = 0;

  CardsCubit(this._repository, this._cardRepository, this._statementRepository)
      : super(CardsInitial());

  Future<void> loadCards() async {
    final generation = ++_generation;
    await _cancelAll();
    emit(CardsLoadInProgress());

    _cardsSubscription = _cardRepository.watchCards().listen(
      (cards) {
        if (isClosed || generation != _generation) return;
        _onCardsChanged(cards, generation);
      },
      onError: (Object _) => _fail(generation),
    );
  }

  /// The failure message. The page does not show the error text, because it
  /// can contain SQL and card details.
  static const loadFailedMessage = 'The cards could not be loaded. Try again.';

  /// Shows the failure until the user retries with [loadCards]. The cubit
  /// stops every query, so that a later event cannot replace the failure.
  void _fail(int generation) {
    if (isClosed || generation != _generation) return;
    _generation++;
    unawaited(_cancelAll());
    emit(const CardsLoadFailure(loadFailedMessage));
  }

  void _onCardsChanged(List<PaymentCard> cards, int generation) {
    _cards = cards;
    final ids = cards.map((c) => c.id).whereType<int>().toSet();
    _syncPerCard(_txnSubscriptions, _transactionsByCard, ids,
        _repository.listenToTransactionsForCard, generation);
    _syncPerCard(_statementSubscriptions, _statementByCard, ids,
        _statementRepository.watchLatestStatement, generation);
    _emitSummaries();
  }

  /// Keeps one subscription in [subs] for each card in [ids]. It drops the
  /// cards that are gone, with their values in [cache], and listens to
  /// [watch] for each new card, caching each value before it emits.
  void _syncPerCard<T>(
    Map<int, StreamSubscription<T>> subs,
    Map<int, T> cache,
    Set<int> ids,
    Stream<T> Function(int id) watch,
    int generation,
  ) {
    for (final id in subs.keys.toList()) {
      if (!ids.contains(id)) {
        subs.remove(id)?.cancel();
        cache.remove(id);
      }
    }
    for (final id in ids) {
      subs[id] ??= watch(id).listen(
        (value) {
          if (isClosed || generation != _generation) return;
          cache[id] = value;
          _emitSummaries();
        },
        onError: (Object _) => _fail(generation),
      );
    }
  }

  void _emitSummaries() {
    final active = <CardWithTransactions>[];
    final retired = <CardWithTransactions>[];
    for (final card in _cards) {
      final transactions = _transactionsByCard[card.id] ?? const [];
      final isActive = card.status == CardStatus.active;
      final entry = CardWithTransactions(
        summary: card.type == CardType.credit
            ? summariseCard(
                card,
                transactions,
                latestStatement: _statementByCard[card.id],
              )
            : summariseDebitCard(card, transactions, month: DateTime.now()),
        transactions: transactions,
        latestStatement: _statementByCard[card.id],
        hidden: isActive
            ? null
            : HiddenTransactions.of(transactions, card.status, card.closedOn),
      );
      (isActive ? active : retired).add(entry);
    }
    emit(CardsLoadSuccess(active, retired: retired));
  }

  Future<void> _cancelAll() async {
    await _cardsSubscription?.cancel();
    _cardsSubscription = null;
    await _cancelEach(_txnSubscriptions, _transactionsByCard);
    await _cancelEach(_statementSubscriptions, _statementByCard);
  }

  /// Cancels every subscription in [subs], and empties [subs] and [cache].
  Future<void> _cancelEach<T>(
      Map<int, StreamSubscription<T>> subs, Map<int, T> cache) async {
    for (final sub in subs.values) {
      await sub.cancel();
    }
    subs.clear();
    cache.clear();
  }

  @override
  Future<void> close() async {
    _generation++; // invalidate any in-flight events
    await _cancelAll();
    return super.close();
  }
}
