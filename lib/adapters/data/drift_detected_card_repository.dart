import 'package:drift/drift.dart';
import 'package:fynans/adapters/data/app_database.dart';
import 'package:fynans/entities/detected_card.dart';
import 'package:fynans/ports/detected_card_repository.dart';

/// Drift-backed implementation of [DetectedCardRepository].
class DriftDetectedCardRepository implements DetectedCardRepository {
  DriftDetectedCardRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> recordSighting({
    required String sender,
    required String issuerGuess,
    required DateTime seenAt,
    SightingType type = SightingType.creditCard,
    String? last4,
    String? accountLast4,
  }) async {
    final isAccount = type == SightingType.account;
    await _db.transaction(() async {
      // A card is found by its card digits, an account by its account
      // digits. Checked here because SQLite's unique key treats two nulls as
      // different.
      final existing = await (_db.select(_db.detectedCards)
            ..where((d) =>
                d.issuerGuess.equals(issuerGuess) &
                d.type.equalsValue(type) &
                (isAccount
                    ? d.accountLast4.equalsNullable(accountLast4)
                    : d.last4.equalsNullable(last4))))
          .getSingleOrNull();

      if (existing == null) {
        await _db.into(_db.detectedCards).insert(
              DetectedCardsCompanion.insert(
                issuerGuess: issuerGuess,
                sender: sender,
                type: Value(type),
                last4: Value(last4),
                accountLast4: Value(accountLast4),
                firstSeen: seenAt,
                lastSeen: seenAt,
              ),
            );
        return;
      }

      // Dismissal is sticky — a re-sighting must not resurrect the prompt.
      if (existing.dismissed) return;

      await (_db.update(_db.detectedCards)
            ..where((d) => d.id.equals(existing.id)))
          .write(DetectedCardsCompanion(
        sender: Value(sender),
        lastSeen: Value(seenAt),
        sightingCount: Value(existing.sightingCount + 1),
        // A later SMS may name the account that an earlier one did not.
        accountLast4: Value(accountLast4 ?? existing.accountLast4),
      ));
    });
  }

  @override
  Stream<List<DetectedCard>> watchPending() => (_db.select(_db.detectedCards)
        ..where((d) => d.dismissed.equals(false))
        ..orderBy([(d) => OrderingTerm.desc(d.lastSeen)]))
      .watch()
      .map((rows) => rows.map(_toEntity).toList());

  @override
  Future<void> dismiss(DetectedCard card) async {
    final id = card.id;
    if (id == null) return;
    await (_db.update(_db.detectedCards)..where((d) => d.id.equals(id)))
        .write(const DetectedCardsCompanion(dismissed: Value(true)));
  }

  @override
  Future<void> remove(DetectedCard card) async {
    final id = card.id;
    if (id == null) return;
    await (_db.delete(_db.detectedCards)..where((d) => d.id.equals(id))).go();
  }

  DetectedCard _toEntity(DetectedCardRow row) => DetectedCard()
    ..id = row.id
    ..issuerGuess = row.issuerGuess
    ..sender = row.sender
    ..type = row.type
    ..last4 = row.last4
    ..accountLast4 = row.accountLast4
    ..firstSeen = row.firstSeen
    ..lastSeen = row.lastSeen
    ..sightingCount = row.sightingCount
    ..dismissed = row.dismissed;
}
