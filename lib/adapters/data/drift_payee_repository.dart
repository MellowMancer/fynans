import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fynans/adapters/data/app_database.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/ports/payee_repository.dart';

/// [PayeeRepository] over the app's Drift database.
class DriftPayeeRepository implements PayeeRepository {
  DriftPayeeRepository(this._db);

  final AppDatabase _db;

  /// The directory now, then again after each change to the two tables.
  /// A controller, not an `async*` body: cancelling a generator that waits
  /// in `await for` only takes effect at its next yield, which may never
  /// come, so closing a listener would hang.
  @override
  Stream<PayeeDirectory> watchDirectory() {
    StreamSubscription<void>? changes;
    late final StreamController<PayeeDirectory> controller;
    controller = StreamController<PayeeDirectory>(
      onListen: () {
        _directory().then(controller.add, onError: controller.addError);
        changes = _db
            .tableUpdates(
                TableUpdateQuery.onAllTables([_db.payees, _db.payeeAliases]))
            .asyncMap((_) => _directory())
            .listen(controller.add, onError: controller.addError);
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  Future<PayeeDirectory> _directory() async {
    final payees = await _db.select(_db.payees).get();
    final aliases = await _db.select(_db.payeeAliases).get();
    return PayeeDirectory(
      payees: payees.map(_toPayee).toList(),
      aliases: [
        for (final a in aliases)
          PayeeAlias(alias: a.alias, payeeId: a.payeeId),
      ],
    );
  }

  @override
  Future<Payee?> fetchPayee(String id) async {
    final row = await (_db.select(_db.payees)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    return row == null ? null : _toPayee(row);
  }

  @override
  Future<void> save(Payee payee) =>
      _db.into(_db.payees).insertOnConflictUpdate(_toRow(payee));

  @override
  Future<void> merge(
    Payee into, {
    required Set<String> aliases,
    Set<String> absorbed = const {},
  }) =>
      _db.transaction(() async {
        await save(into);
        for (final alias in aliases) {
          await _db.into(_db.payeeAliases).insertOnConflictUpdate(
              PayeeAliasesCompanion.insert(alias: alias, payeeId: into.id));
        }
        for (final id in absorbed.where((id) => id != into.id)) {
          // Aliases first: they reference the payee.
          await (_db.delete(_db.payeeAliases)
                ..where((a) => a.payeeId.equals(id)))
              .go();
          await (_db.delete(_db.payees)..where((p) => p.id.equals(id))).go();
        }
      });

  @override
  Future<void> splitOff(String alias) => _db.transaction(() async {
        final row = await (_db.select(_db.payeeAliases)
              ..where((a) => a.alias.equals(alias)))
            .getSingleOrNull();
        if (row == null) return;
        await (_db.delete(_db.payeeAliases)
              ..where((a) => a.alias.equals(alias)))
            .go();
        final left = await (_db.select(_db.payeeAliases)
              ..where((a) => a.payeeId.equals(row.payeeId)))
            .get();
        if (left.isEmpty) {
          await (_db.delete(_db.payees)
                ..where((p) => p.id.equals(row.payeeId)))
              .go();
        }
      });

  @override
  Future<void> dismiss(String pairKey) => _db
      .into(_db.mergeDismissals)
      .insert(MergeDismissalsCompanion.insert(pairKey: pairKey),
          mode: InsertMode.insertOrIgnore);

  @override
  Stream<Set<String>> watchDismissed() => _db
      .select(_db.mergeDismissals)
      .watch()
      .map((rows) => {for (final r in rows) r.pairKey});

  Payee _toPayee(PayeeRow row) => Payee(
        id: row.id,
        name: row.name,
        type: row.type,
        pinned: row.pinned,
        createdAt: row.createdAt,
      );

  PayeesCompanion _toRow(Payee p) => PayeesCompanion.insert(
        id: p.id,
        name: p.name,
        type: Value(p.type),
        pinned: Value(p.pinned),
        createdAt: p.createdAt,
      );
}
