import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/use_cases/build_people.dart';
import 'package:fynans/use_cases/normalise_party.dart';
import 'package:fynans/use_cases/person_actions.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

/// The people screen's state.
class PeopleState {
  const PeopleState({
    this.loading = true,
    this.people = const [],
    this.suggestions = const [],
    this.transactionsByKey = const {},
  });

  final bool loading;

  /// Every person, pinned first, then most recently seen.
  final List<Person> people;

  final List<MergeSuggestion> suggestions;

  /// Each person's transactions, newest first, by [Person.key].
  final Map<String, List<Transaction>> transactionsByKey;
}

/// Keeps the people live: all-time transactions, the stored payees and
/// the dismissed suggestions, combined with `buildPeople`. Actions go
/// through [PersonActions]; the streams then bring the new state.
class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._transactions, PayeeRepository payees)
      : _payees = payees,
        _actions = PersonActions(payees),
        super(const PeopleState());

  final TransactionRepository _transactions;
  final PayeeRepository _payees;
  final PersonActions _actions;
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
    final people =
        buildPeople(transactions: transactions, directory: directory);
    final idByAlias = payeeIdsByAlias(directory);
    final byKey = <String, List<Transaction>>{};
    for (final t in transactions) {
      if (normaliseParty(t.party).isEmpty) continue;
      byKey.putIfAbsent(personKey(t.party, idByAlias), () => []).add(t);
    }
    for (final list in byKey.values) {
      list.sort((a, b) => b.date.compareTo(a.date));
    }
    emit(PeopleState(
      loading: false,
      people: people,
      suggestions: suggestMerges(people, dismissed: dismissed),
      transactionsByKey: byKey,
    ));
  }

  Future<void> edit(Person r, PersonEdit edit) =>
      _actions.edit(r, edit);

  Future<void> setPinned(Person r, bool pinned) =>
      _actions.setPinned(r, pinned);

  Future<void> merge(Person keep, List<Person> others, {String? name}) =>
      _actions.merge(keep, others, name: name);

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
