import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/data/app_database.dart';
import 'package:fynans/adapters/data/drift_payee_repository.dart';
import 'package:fynans/entities/payee.dart';

void main() {
  late AppDatabase db;
  late DriftPayeeRepository repo;
  final created = DateTime(2026, 1, 1);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftPayeeRepository(db);
  });
  tearDown(() => db.close());

  test('merge saves the payee, moves the aliases, deletes the absorbed',
      () async {
    await repo.merge(Payee(id: 'a', name: 'A', createdAt: created),
        aliases: {'x'});
    await repo.merge(Payee(id: 'b', name: 'B', createdAt: created),
        aliases: {'y'});

    await repo.merge(
        Payee(id: 'a', name: 'John', pinned: true, createdAt: created),
        aliases: {'x', 'y'},
        absorbed: {'b'});

    final dir = await repo.watchDirectory().first;
    expect(dir.payees.single.name, 'John');
    expect(dir.payees.single.pinned, isTrue);
    expect(dir.aliases.map((a) => (a.alias, a.payeeId)).toSet(),
        {('x', 'a'), ('y', 'a')});
  });

  test('split off removes the alias, and the payee when none are left',
      () async {
    await repo.merge(Payee(id: 'a', name: 'A', createdAt: created),
        aliases: {'x', 'y'});

    await repo.splitOff('x');
    expect((await repo.watchDirectory().first).payees, hasLength(1));

    await repo.splitOff('y');
    final dir = await repo.watchDirectory().first;
    expect(dir.payees, isEmpty);
    expect(dir.aliases, isEmpty);
  });

  test('a saved type round-trips, and null means automatic', () async {
    await repo.save(Payee(
        id: 'a', name: 'A', type: RecipientType.merchant, createdAt: created));
    expect((await repo.fetchPayee('a'))!.type, RecipientType.merchant);

    await repo.save((await repo.fetchPayee('a'))!.copyWith(autoType: true));
    expect((await repo.fetchPayee('a'))!.type, isNull);
  });

  test('dismissals are remembered once', () async {
    await repo.dismiss('p|q');
    await repo.dismiss('p|q');
    expect(await repo.watchDismissed().first, {'p|q'});
  });
}
