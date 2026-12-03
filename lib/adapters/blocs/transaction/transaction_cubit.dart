import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/adapters/blocs/latest_subscription.dart';
import 'package:fynans/entities/date_range.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/entities/transaction_filter.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/use_cases/summarise_transactions.dart';
import 'transaction_state.dart';

/// Streams the selected month's transactions and their computed summary,
/// holding a single live subscription to the repository at a time.
class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository _repository;
  final _month = LatestSubscription<List<Transaction>>();

  TransactionCubit(this._repository) : super(TransactionInitial());

  /// Subscribes to [month]'s transactions, dropping any prior subscription so
  /// re-fetches (init, month-swipe, refresh) never leak a stream.
  Future<void> fetchTransactionsForMonth(DateTime month) async {
    await _month.switchTo(
      () => _repository.listenToTransactionsInRange(
        range: DateRange.month(month),
        // Excludes card spends — they're surfaced under their card, not
        // in the main list.
        filter: const TransactionFilter.empty(),
      ),
      onStart: () => emit(TransactionLoadInProgress()),
      onData: (transactions) => emit(TransactionLoadSuccess(
          summary: summariseTransactions(transactions),
          transactions: transactions)),
      onError: (error) => emit(TransactionLoadFailure(error.toString())),
    );
  }

  @override
  Future<void> close() async {
    await _month.dispose();
    return super.close();
  }
}
