import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/ports/payee_repository.dart';
import 'package:fynans/use_cases/build_recipients.dart';
import 'package:fynans/use_cases/normalise_party.dart';

/// The stored recipients' names by spelling, so that a transaction card can
/// show who its party is.
class RecipientNamesCubit extends Cubit<Map<String, String>> {
  RecipientNamesCubit(PayeeRepository payees) : super(const {}) {
    _subscription = payees
        .watchDirectory()
        .listen((directory) => emit(payeeNamesByAlias(directory)));
  }

  late final StreamSubscription<PayeeDirectory> _subscription;

  /// The recipient name for [party], or [party] itself when the user has not
  /// named or merged that spelling.
  String nameFor(String party) => state[normaliseParty(party)] ?? party;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
