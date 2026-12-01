import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/use_cases/build_recipients.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/recipient_actions.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

/// The recipients screen's state.
class RecipientsState {
  const RecipientsState({
    this.loading = true,
    this.recipients = const [],
    this.suggestions = const [],
    this.transactionsByKey = const {},
  });

  final bool loading;

  /// Every recipient, pinned first, then most recently seen.
  final List<Recipient> recipients;

  final List<MergeSuggestion> suggestions;

  /// Each recipient's transactions, newest first, by [Recipient.key].
  final Map<String, List<Transaction>> transactionsByKey;
}

/// Keeps the recipients live: all-time transactions, the stored payees and
/// the dismissed suggestions, combined with `buildRecipients`. Actions go
/// through [RecipientActions]; the streams then bring the new state.
class RecipientsCubit extends Cubit<RecipientsState> {
  RecipientsCubit(this._transactions, PayeeRepository payees)
      : _payees = payees,
        _actions = RecipientActions(payees),
        super(const RecipientsState());

  final TransactionRepository _transactions;
  final PayeeRepository _payees;
  final RecipientActions _actions;
  final _subscriptions = <StreamSubscription<Object?>>[];

  List<Transaction>? _latestTransactions;
  PayeeDirectory? _directory;
  Set<String>? _dismissed;

  /// Starts listening. Call once.
  void load() {
    _subscriptions
      ..add(_transactions
          .listenToTransactionsInRange(range: DateRange.allTime())
          .listen((t) => _update(() => _latestTransactions = t)))
      ..add(_payees
          .watchDirectory()
          .listen((d) => _update(() => _directory = d)))
      ..add(_payees
          .watchDismissed()
          .listen((d) => _update(() => _dismissed = d)));
  }

  void _update(void Function() change) {
    change();
    final transactions = _latestTransactions;
    final directory = _directory;
    final dismissed = _dismissed;
    if (transactions == null || directory == null || dismissed == null) {
      return;
    }
    final recipients =
        buildRecipients(transactions: transactions, directory: directory);
    final idByAlias = payeeIdsByAlias(directory);
    final byKey = <String, List<Transaction>>{};
    for (final t in transactions) {
      if (normaliseParty(t.party).isEmpty) continue;
      byKey.putIfAbsent(recipientKey(t.party, idByAlias), () => []).add(t);
    }
    for (final list in byKey.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }
    emit(RecipientsState(
      loading: false,
      recipients: recipients,
      suggestions: suggestMerges(recipients, dismissed: dismissed),
      transactionsByKey: byKey,
    ));
  }

  Future<void> rename(Recipient r, String name) => _actions.rename(r, name);

  Future<void> setType(Recipient r, RecipientType? type) =>
      _actions.setType(r, type);

  Future<void> setPinned(Recipient r, bool pinned) =>
      _actions.setPinned(r, pinned);

  Future<void> merge(Recipient keep, List<Recipient> others, {String? name}) =>
      _actions.merge(keep, others, name: name);

  Future<void> addSpelling(Recipient r, String spelling) =>
      _actions.addSpelling(r, spelling);

  Future<void> splitOff(String alias) => _actions.splitOff(alias);

  Future<void> dismissSuggestion(MergeSuggestion s) =>
      _actions.dismissSuggestion(s.a, s.b);

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
