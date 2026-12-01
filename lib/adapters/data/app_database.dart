import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fynans/adapters/data/parsed_sms_backfill.dart';
import 'package:fynans/entities/detected_card.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/payment_card.dart';
import 'package:fynans/entities/transaction.dart';

part 'app_database.g.dart';

/// Stores a `List<String>` as a JSON array.
///
/// Tags and groups are matched case- and trim-insensitively by
/// `TransactionFilter`, which is deliberately the only place those semantics
/// live. Keeping the lists opaque to SQL means the predicate is never
/// reimplemented as a WHERE clause that could drift from it.
class StringListConverter extends TypeConverter<List<String>, String>
    with JsonTypeConverter2<List<String>, String, List<dynamic>> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);

  @override
  List<String> fromJson(List<dynamic> json) => json.cast<String>();

  @override
  List<dynamic> toJson(List<String> value) => value;
}

@DataClassName('TransactionRow')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  RealColumn get amount => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get party => text()();
  BoolColumn get isInflow => boolean().withDefault(const Constant(false))();

  /// See `Transaction.kind`. The default exists only because SQLite needs a
  /// value for the rows that already exist when the version 2 migration adds
  /// this NOT NULL column. Every writer sets the kind itself.
  TextColumn get kind => textEnum<TransactionKind>()
      .withDefault(Constant(TransactionKind.expense.name))();

  TextColumn get note => text().nullable()();

  /// Raw-SMS identity of auto-imported records; null for manual entries.
  ///
  /// Unique, so import idempotency is a schema invariant rather than a
  /// read-then-write check. SQLite treats NULLs as distinct, so any number of
  /// manual entries coexist.
  TextColumn get smsId => text().nullable().unique()();

  TextColumn get smsBody => text().nullable()();

  TextColumn get tags => text().map(const StringListConverter())();
  TextColumn get groups => text().map(const StringListConverter())();

  /// The card this spend/payment belongs to; null for ordinary bank
  /// transactions. `PRAGMA foreign_keys = ON` (see [AppDatabase.migration])
  /// is what actually enforces this reference — SQLite ignores it otherwise.
  IntColumn get cardId => integer().nullable().references(Cards, #id)();

  /// The available limit reported by this transaction's card SMS, if any.
  /// See `Transaction.cardAvailableLimit`.
  RealColumn get cardAvailableLimit => real().nullable()();

  // The values parsed from the SMS. See the fields of the same names on
  // `Transaction`. Added in version 3.
  TextColumn get bank => text().nullable()();
  TextColumn get accountLast4 => text().nullable()();
  TextColumn get cardLast4 => text().nullable()();
  RealColumn get balanceAfter => real().nullable()();
  TextColumn get sender => text().nullable()();
}

@DataClassName('CardRow')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get issuer => text()();
  TextColumn get type => textEnum<CardType>()();
  TextColumn get status => textEnum<CardStatus>()();

  /// 2-4 digits, stored as text so a leading zero survives.
  TextColumn get last4 => text()();

  /// Bank Acct Last 4 digits. Only for Debit Cards
  TextColumn get accountLast4 => text().nullable()();

  /// The Credit Limit for any credit card. Only for Credit Cards
  RealColumn get creditLimit => real().nullable()();
  TextColumn get nickname => text().nullable()();
  DateTimeColumn get closedOn => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {issuer, type, last4},
      ];
}

/// A card sighted in SMS that doesn't match any registered [Cards] row —
/// never a saved spend, just a "we noticed this, is it yours?" candidate.
/// See `TransactionSmsIngestor` (where unmatched card SMS record a sighting
/// instead of being silently dropped) and `DetectedCardsBanner`.
@DataClassName('DetectedCardRow')
class DetectedCards extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Best-effort friendly name derived from the sender (e.g. "HDFC"); falls
  /// back to the raw sender when nothing maps. Never authoritative — the user
  /// can retype it when confirming.
  TextColumn get issuerGuess => text()();
  TextColumn get sender => text()();
  /// What was found. Version 5; every older sighting was a credit card.
  TextColumn get type => textEnum<SightingType>()
      .withDefault(Constant(SightingType.creditCard.name))();

  /// The card digits. Null for an account sighting (nullable since
  /// version 5).
  TextColumn get last4 => text().nullable()();

  /// The bank account digits that the SMS also named, if any. Added in
  /// version 4.
  TextColumn get accountLast4 => text().nullable()();
  DateTimeColumn get firstSeen => dateTime()();
  DateTimeColumn get lastSeen => dateTime()();
  IntColumn get sightingCount => integer().withDefault(const Constant(1))();

  /// True once the user says "not mine" — stays true so the same card isn't
  /// re-prompted on a future sighting.
  BoolColumn get dismissed => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {issuerGuess, type, last4, accountLast4},
      ];
}

/// A card's billing-cycle statement — due date, total/minimum due. Parsed
/// from a statement SMS instead of the excluded-outright treatment
/// `Transactions` gives that same SMS; see `entities/card_statement.dart`.
@DataClassName('CardStatementRow')
class CardStatements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  DateTimeColumn get statementDate => dateTime()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  RealColumn get totalDue => real().nullable()();
  RealColumn get minimumDue => real().nullable()();
  TextColumn get smsId => text().nullable().unique()();
  TextColumn get smsBody => text().nullable()();

  /// One statement per card and due date. A reminder that repeats the
  /// statement's figures is then ignored, so the real statement's date stays
  /// the anchor for the card balance.
  @override
  List<Set<Column>> get uniqueKeys => [
        {cardId, dueDate},
      ];
}

/// A recipient the user acted on. See `Payee`. Added in version 6.
@DataClassName('PayeeRow')
class Payees extends Table {
  /// A UUID, so that the row can sync between phones later.
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// The type the user chose; null lets the app classify the recipient.
  TextColumn get type => textEnum<RecipientType>().nullable()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A normalised spelling of a party, and the payee it belongs to. Added in
/// version 6.
@DataClassName('PayeeAliasRow')
class PayeeAliases extends Table {
  TextColumn get alias => text()();
  TextColumn get payeeId => text().references(Payees, #id)();

  @override
  Set<Column> get primaryKey => {alias};
}

/// A suggested merge that the user said is not the same, by `mergePairKey`.
/// Added in version 6.
@DataClassName('MergeDismissalRow')
class MergeDismissals extends Table {
  TextColumn get pairKey => text()();

  @override
  Set<Column> get primaryKey => {pairKey};
}

@DriftDatabase(tables: [
  Transactions,
  Cards,
  DetectedCards,
  CardStatements,
  Payees,
  PayeeAliases,
  MergeDismissals,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 6;

  /// Stores DateTime as ISO-8601 text rather than Drift's default unix
  /// *seconds*, which truncates. SMS timestamps carry sub-second precision and
  /// `DateRange` ends at `23:59:59.999999`; the text form is also
  /// lexicographically ordered, so comparisons and ORDER BY still work.
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(cards);
            await m.createTable(detectedCards);
            await m.createTable(cardStatements);
            await m.addColumn(transactions, transactions.cardId);
            await m.addColumn(transactions, transactions.cardAvailableLimit);
            await m.renameColumn(
              transactions,
              'is_credit',
              transactions.isInflow,
            );
            await m.addColumn(transactions, transactions.kind);
            // The new kind column starts as expense on every existing row.
            // Version 1 recorded only the direction, so an inflow was income.
            await (update(transactions)..where((t) => t.isInflow.equals(true)))
                .write(const TransactionsCompanion(
              kind: Value(TransactionKind.income),
            ));
            await _createIndexes();
          }
          if (from < 3) {
            // The values parsed from the SMS, so that the SMS text itself
            // is not needed. Rows already imported get them from their SMS.
            // One transaction, so that a failure keeps none of the step; and
            // each column only once, so that a database left half-upgraded
            // by an older build still upgrades.
            await transaction(() async {
              for (final column in [
                transactions.bank,
                transactions.accountLast4,
                transactions.cardLast4,
                transactions.balanceAfter,
                transactions.sender,
              ]) {
                await _addColumnOnce(m, transactions, column);
              }
              await backfillParsedSmsFields(this);
            });
          }
          if (from < 4) {
            await transaction(() async {
              await _addColumnOnce(
                  m, detectedCards, detectedCards.accountLast4);
            });
          }
          if (from < 5) {
            // Sightings of debit cards and bank accounts too. SQLite cannot
            // relax NOT NULL on last4 or change the unique key in place, so
            // the table is rebuilt, keeping every row; old rows are credit
            // card sightings, which is the new type column's default.
            await transaction(() async {
              await m.alterTable(TableMigration(
                detectedCards,
                newColumns: [detectedCards.type],
              ));
            });
          }
          if (from < 6) {
            // Recipients: only the user's decisions are stored, so nothing
            // is backfilled. Each table only once, as for columns.
            await transaction(() async {
              for (final table in <TableInfo<Table, dynamic>>[
                payees,
                payeeAliases,
                mergeDismissals,
              ]) {
                await _createTableOnce(m, table);
              }
            });
          }
        },
        beforeOpen: (details) async {
          // SQLite/SQLCipher default this off, which makes the `references`
          // above decorative rather than enforced. Separate from the
          // `PRAGMA key` in encrypted_database.dart, which must run first and
          // before Drift touches the connection at all.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Creates [table] unless it already exists.
  Future<void> _createTableOnce(
      Migrator m, TableInfo<Table, dynamic> table) async {
    final existing = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(table.actualTableName)],
    ).get();
    if (existing.isEmpty) await m.createTable(table);
  }

  /// Adds [column] to [table] unless the table already has it.
  Future<void> _addColumnOnce(
    Migrator m,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final existing = await customSelect(
      'PRAGMA table_info("${table.actualTableName}")',
    ).get();
    if (existing.any((row) => row.data['name'] == column.name)) return;
    await m.addColumn(table, column);
  }

  /// Every index in the schema. `IF NOT EXISTS` makes each statement safe on
  /// a version 1 database, which already has `idx_transactions_date`.
  static const _indexStatements = [
    // Every query is date-scoped and ordered by date.
    'CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions (date)',
    'CREATE INDEX IF NOT EXISTS idx_transactions_card_id '
        'ON transactions (card_id)',
    'CREATE INDEX IF NOT EXISTS idx_card_statements_card_id '
        'ON card_statements (card_id)',
  ];

  Future<void> _createIndexes() async {
    for (final statement in _indexStatements) {
      await customStatement(statement);
    }
  }
}
