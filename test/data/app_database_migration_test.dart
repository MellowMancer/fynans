import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/adapters/data/app_database.dart';
import 'package:fynans/entities/detected_card.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:sqlite3/sqlite3.dart';

const _allIndexes = [
  'idx_transactions_date',
  'idx_transactions_card_id',
  'idx_card_statements_card_id',
];

/// The transactions table exactly as a real version 1 install has it.
/// Version 1 is the only released schema.
const _v1TransactionsTable = '''
  CREATE TABLE "transactions" (
    "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
    "amount" REAL NOT NULL,
    "date" TEXT NOT NULL,
    "party" TEXT NOT NULL,
    "is_credit" INTEGER NOT NULL DEFAULT 0 CHECK ("is_credit" IN (0, 1)),
    "note" TEXT NULL,
    "sms_id" TEXT NULL UNIQUE,
    "sms_body" TEXT NULL,
    "tags" TEXT NOT NULL,
    "groups" TEXT NOT NULL
  );
''';

Future<Set<String>> _indexNames(AppDatabase db) async => (await db
        .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' "
            "AND name NOT LIKE 'sqlite_%'")
        .get())
    .map((r) => r.data['name'] as String)
    .toSet();

void main() {
  test('v1 -> v2 preserves existing rows and adds every card table and index',
      () async {
    // A raw v1-shaped database, built by hand from the exact DDL a real v1
    // install has. Version 1 is the only released schema. Its onCreate made
    // idx_transactions_date, so a real v1 database already has that index,
    // and the upgrade must not fail on it.
    final raw = sqlite3.openInMemory();
    raw.execute(_v1TransactionsTable);
    raw.execute('CREATE INDEX idx_transactions_date ON transactions (date);');
    raw.execute('''
      INSERT INTO "transactions"
        (amount, date, party, is_credit, note, sms_id, sms_body, tags, groups)
      VALUES
        (500.0, '2026-01-15 10:30:00.000000', 'Corner Cafe', 0, NULL, 'abc123',
         'Rs.500 debited', '["food"]', '[]'),
        (9000.0, '2026-01-16 09:00:00.000000', 'Employer', 1, NULL, 'def456',
         'Rs.9000 credited', '[]', '[]');
    ''');
    raw.execute('PRAGMA user_version = 1');

    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);

    // The existing rows survived, with the new card columns defaulted to null.
    final rows = await (db.select(db.transactions)
          ..orderBy([(t) => OrderingTerm(expression: t.date)]))
        .get();
    expect(rows, hasLength(2));
    final outflow = rows.first;
    expect(outflow.party, 'Corner Cafe');
    expect(outflow.smsId, 'abc123');
    expect(outflow.tags, ['food']);
    expect(outflow.cardId, isNull);
    expect(outflow.cardAvailableLimit, isNull);

    // is_credit became is_inflow, and kind was filled from the direction.
    expect(outflow.isInflow, isFalse);
    expect(outflow.kind, TransactionKind.expense);
    final inflow = rows.last;
    expect(inflow.party, 'Employer');
    expect(inflow.isInflow, isTrue);
    expect(inflow.kind, TransactionKind.income);

    // The cards table has the type and status columns, and a statement can
    // reference a card.
    final cardId = await db.into(db.cards).insert(CardsCompanion.insert(
          issuer: 'HDFC',
          last4: '1234',
          type: CardType.credit,
          status: CardStatus.active,
        ));
    final cards = await db.select(db.cards).get();
    expect(cards.single.type, CardType.credit);
    expect(cards.single.status, CardStatus.active);
    await db.into(db.cardStatements).insert(CardStatementsCompanion.insert(
          cardId: cardId,
          statementDate: DateTime(2026, 1, 20),
        ));
    expect(await db.select(db.cardStatements).get(), hasLength(1));
    expect(await db.select(db.detectedCards).get(), isEmpty);

    expect(await _indexNames(db), containsAll(_allIndexes));
  });

  test('the upgrade to v3 fills the parsed SMS fields from each stored SMS',
      () async {
    final raw = sqlite3.openInMemory();
    raw.execute(_v1TransactionsTable);
    raw.execute('''
      INSERT INTO "transactions"
        (amount, date, party, is_credit, note, sms_id, sms_body, tags, groups)
      VALUES
        (500.0, '2026-07-08 10:30:00.000000', 'john', 0,
         'Auto-imported from SMS · AX-HDFCBK · A/c x1234', 'bank1',
         'Rs.500.00 debited from a/c XX1234 to john@okhdfc on 08Jul. Avl Bal Rs.9000',
         '[]', '[]'),
        (259.0, '2026-01-15 09:00:00.000000', 'SBICRD', 0,
         'Auto-imported from SMS · SBICRD', 'card1',
         'Rs.259.00 spent on your SBI Credit Card ending with 1234 on 15Jan26. Your available limit is Rs.1,235.00.',
         '[]', '[]'),
        (80.0, '2026-07-09 12:00:00.000000', 'cafe', 0,
         'my own note', 'edited1', 'Rs.80.00 debited from a/c XX1234.',
         '[]', '[]');
    ''');
    raw.execute('PRAGMA user_version = 1');

    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);
    final rows = {
      for (final r in await db.select(db.transactions).get()) r.smsId: r,
    };

    final bank = rows['bank1']!;
    expect(bank.bank, 'HDFC');
    expect(bank.accountLast4, '1234');
    expect(bank.cardLast4, isNull);
    expect(bank.balanceAfter, 9000);
    expect(bank.sender, 'AX-HDFCBK');

    final card = rows['card1']!;
    expect(card.bank, 'SBI Card');
    expect(card.cardLast4, '1234');
    expect(card.accountLast4, isNull);

    // The user rewrote this note, so the sender is unknown: no guessing.
    final edited = rows['edited1']!;
    expect(edited.sender, isNull);
    expect(edited.bank, isNull);
  });

  test('an upgrade that an earlier build left half done still completes',
      () async {
    // The state the phone was left in: some version 3 columns already added,
    // but the version still recorded as the old one.
    final raw = sqlite3.openInMemory();
    raw.execute(_v1TransactionsTable);
    raw.execute('ALTER TABLE "transactions" ADD COLUMN "bank" TEXT NULL;');
    raw.execute('PRAGMA user_version = 1');

    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);

    expect(await db.select(db.transactions).get(), isEmpty);
    // Reading the table selects every column, so a missing column throws.
    expect(await db.select(db.detectedCards).get(), isEmpty);
    expect(await db.select(db.payees).get(), isEmpty);
    expect(await db.select(db.payeeAliases).get(), isEmpty);
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.data['user_version'], 6);
  });

  test('the upgrade to v5 rebuilds detected_cards and keeps every sighting',
      () async {
    // detected_cards exactly as version 4 left it.
    final raw = sqlite3.openInMemory();
    raw.execute(_v1TransactionsTable);
    raw.execute('''
      CREATE TABLE "detected_cards" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        "issuer_guess" TEXT NOT NULL,
        "sender" TEXT NOT NULL,
        "last4" TEXT NOT NULL,
        "first_seen" TEXT NOT NULL,
        "last_seen" TEXT NOT NULL,
        "sighting_count" INTEGER NOT NULL DEFAULT 1,
        "dismissed" INTEGER NOT NULL DEFAULT 0 CHECK ("dismissed" IN (0, 1)),
        "account_last4" TEXT NULL,
        UNIQUE ("issuer_guess", "last4")
      );
    ''');
    raw.execute('''
      INSERT INTO "detected_cards"
        (issuer_guess, sender, last4, first_seen, last_seen, sighting_count)
      VALUES ('SBI Card', 'SBICRD', '1234', '2026-01-15T09:00:00.000',
              '2026-01-20T09:00:00.000', 3);
    ''');
    raw.execute('PRAGMA user_version = 4');

    final db = AppDatabase(NativeDatabase.opened(raw));
    addTearDown(db.close);

    final sighting = (await db.select(db.detectedCards).get()).single;
    expect(sighting.issuerGuess, 'SBI Card');
    expect(sighting.last4, '1234');
    expect(sighting.sightingCount, 3);
    expect(sighting.type, SightingType.creditCard,
        reason: 'every sighting before version 5 was a credit card');

    // An account sighting, with no card digits, now fits.
    await db.into(db.detectedCards).insert(DetectedCardsCompanion.insert(
          issuerGuess: 'HDFC',
          sender: 'HDFCBK',
          type: const Value(SightingType.account),
          accountLast4: const Value('5678'),
          firstSeen: DateTime(2026, 2, 1),
          lastSeen: DateTime(2026, 2, 1),
        ));
    expect(await db.select(db.detectedCards).get(), hasLength(2));
  });

  test('a fresh install lands directly on schema 6, with every index',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 6);
    expect(await db.select(db.cards).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.detectedCards).get(), isEmpty);
    expect(await db.select(db.cardStatements).get(), isEmpty);
    expect(await _indexNames(db), containsAll(_allIndexes));
  });

  test('foreign_keys pragma is enabled, so cardId references are enforced',
      () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(result.data['foreign_keys'], 1);
  });
}
