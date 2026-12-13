import 'package:bloc/bloc.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/ports/transaction_repository.dart';
import 'package:fynans/use_cases/save_transaction.dart';
import 'add_transaction_state.dart';

/// Drives the add-transaction form: loads group/party suggestions and performs
/// saves via the [SaveTransaction] use case, emitting loading/success/invalid/
/// failure states.
class AddTransactionCubit extends Cubit<AddTransactionState> {
  final TransactionRepository _repository;
  final PayeeRepository? _payees;
  final SaveTransaction _saveTransaction;

  AddTransactionCubit(TransactionRepository repository,
      {PayeeRepository? payees})
      : _repository = repository,
        _payees = payees,
        _saveTransaction = SaveTransaction(repository),
        super(const AddTransactionState());

  /// The failure message when the repository cannot save the row.
  static const saveFailedMessage =
      'The transaction could not be saved. Try again.';

  /// Loads group/party autocomplete suggestions from the repository. The
  /// people' names come first, then the party texts seen so far.
  Future<void> loadSuggestions() async {
    final groups = await _repository.getAllGroups();
    final directory = await _payees?.watchDirectory().first;
    final names = directory?.payees.map((p) => p.name) ?? const <String>[];
    final parties = {...names, ...await _repository.getAllParties()}.toList();
    emit(state.copyWith(groups: groups, parties: parties));
  }

  /// Validates and persists the given form values via the use case, emitting
  /// [SaveStatus.inProgress] then success/invalid/failure. [existing] is the
  /// saved row that the user edits, if any. [kind] is the kind that the user
  /// picked, if any.
  Future<void> save({
    required String amount,
    required String party,
    required String group,
    required List<String> tags,
    required bool isInflow,
    required DateTime date,
    String? note,
    Transaction? existing,
    PaymentCard? card,
    TransactionKind? kind,
  }) async {
    // A second tap while the first save runs would save the row twice.
    if (state.status == SaveStatus.inProgress) return;
    emit(state.copyWith(status: SaveStatus.inProgress));
    try {
      final result = await _saveTransaction(
        amount: amount,
        party: party,
        group: group,
        tags: tags,
        isInflow: isInflow,
        date: date,
        note: note,
        existing: existing,
        card: card,
        kind: kind,
      );
      if (!result.isSuccess) {
        emit(state.copyWith(status: SaveStatus.invalid, message: result.error));
        return;
      }
      emit(state.copyWith(status: SaveStatus.success));
    } catch (_) {
      // Keep the message plain: the error text can contain SQL and the row.
      emit(state.copyWith(
          status: SaveStatus.failure, message: saveFailedMessage));
    }
  }
}
