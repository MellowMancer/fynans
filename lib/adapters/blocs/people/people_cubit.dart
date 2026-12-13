import 'dart:async';

import 'package:bloc/bloc.dart';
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
    this.failed = false,
    this.people = const [],
    this.suggestions = const [],
    this.transactionsByKey = const {},
  });

  final bool loading;

  /// The data could not be loaded; the page offers a retry ([PeopleCubit.load]).
  final bool failed;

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

  /// The failure message. The page does not show the error text, because it
  /// can contain SQL and party names.
  static const loadFailedMessage = 'The people could not be loaded. Try again.';

  /// Shown if a merge fails.
  static const mergeFailedMessage =
      'The people could not be merged. Try again.';

  /// Starts listening. After a failure, call it again to retry.
  Future<void> load() async {
    await _cancelAll();
    _latestTransactions = null;
    _directory = null;
    _dismissed = null;
    if (state.failed) emit(const PeopleState());
    _subscriptions
      ..add(_transactions
          .listenToTransactionsInRange(range: DateRange.allTime())
          .listen((t) => _update(() => _latestTransactions = t),
              onError: _fail))
      ..add(_payees
          .watchDirectory()
          .listen((d) => _update(() => _directory = d), onError: _fail))
      ..add(_payees
          .watchDismissed()
          .listen((d) => _update(() => _dismissed = d), onError: _fail));
  }

  /// Shows the failure until the user retries. The cubit stops every
  /// stream, so that a later event cannot replace the failure.
  void _fail(Object _) {
    if (isClosed || state.failed) return;
    unawaited(_cancelAll());
    emit(const PeopleState(loading: false, failed: true));
  }

  Future<void> _cancelAll() async {
    final old = [..._subscriptions];
    _subscriptions.clear();
    for (final s in old) {
      await s.cancel();
    }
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

  Future<void> edit(Person r, PersonEdit edit) => _actions.edit(r, edit);

  Future<void> setPinned(Person r, bool pinned) =>
      _actions.setPinned(r, pinned);

  Future<void> merge(Person keep, List<Person> others, {String? name}) =>
      _actions.merge(keep, others, name: name);

  Future<void> dismissSuggestion(MergeSuggestion s) =>
      _actions.dismissSuggestion(s.a, s.b);

  @override
  Future<void> close() async {
    await _cancelAll();
    return super.close();
  }
}
