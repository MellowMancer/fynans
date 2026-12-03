import 'dart:async';

import 'package:fynans/entities/payee.dart';
import 'package:fynans/ports/payee_repository.dart';

/// An in-memory [PayeeRepository] that behaves like the Drift one.
class FakePayeeRepository implements PayeeRepository {
  final _payees = <String, Payee>{};
  final _aliases = <String, String>{}; // alias -> payee id
  final _dismissed = <String>{};
  final _changes = StreamController<void>.broadcast();

  PayeeDirectory get directory => PayeeDirectory(
        payees: _payees.values.toList(),
        aliases: [
          for (final MapEntry(key: alias, value: id) in _aliases.entries)
            PayeeAlias(alias: alias, payeeId: id),
        ],
      );

  @override
  Stream<PayeeDirectory> watchDirectory() => _watch(() => directory);

  @override
  Future<Payee?> fetchPayee(String id) async => _payees[id];

  @override
  Future<void> save(Payee payee) async {
    _payees[payee.id] = payee;
    _changes.add(null);
  }

  @override
  Future<void> merge(
    Payee into, {
    required Set<String> aliases,
    Set<String> absorbed = const {},
  }) async {
    _payees[into.id] = into;
    for (final alias in aliases) {
      _aliases[alias] = into.id;
    }
    for (final id in absorbed.where((id) => id != into.id)) {
      _aliases.removeWhere((_, payeeId) => payeeId == id);
      _payees.remove(id);
    }
    _changes.add(null);
  }

  @override
  Future<void> splitOff(String alias) async {
    final id = _aliases.remove(alias);
    if (id == null) return;
    if (!_aliases.containsValue(id)) _payees.remove(id);
    _changes.add(null);
  }

  @override
  Future<void> dismiss(String pairKey) async {
    _dismissed.add(pairKey);
    _changes.add(null);
  }

  @override
  Stream<Set<String>> watchDismissed() => _watch(() => {..._dismissed});

  /// The value now, then again after each change. A controller, not an
  /// `async*` body, so that cancelling never waits for a next event.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<void>? changes;
    late final StreamController<T> controller;
    controller = StreamController<T>(
      onListen: () {
        controller.add(read());
        changes = _changes.stream.listen((_) => controller.add(read()));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }
}
