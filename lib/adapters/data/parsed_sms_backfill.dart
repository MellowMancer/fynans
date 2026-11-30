import 'package:drift/drift.dart';
import 'package:fynans/adapters/data/app_database.dart';
import 'package:fynans/adapters/sms/parsed_sms_fields.dart';
import 'package:fynans/adapters/sms/sms_parser_service.dart';
import 'package:fynans/entities/transaction.dart';

/// Fills the parsed SMS fields (bank, account and card digits, balance and
/// sender) of the rows imported before schema version 3, by parsing their
/// stored SMS again, exactly as the importer does. The sender is read back
/// from the note that the importer wrote. A row whose note no longer names
/// the sender, or whose SMS no longer parses, is left as it is.
Future<void> backfillParsedSmsFields(AppDatabase db) async {
  final parser = SmsParserService();
  final issuers = {
    for (final card in await db.select(db.cards).get()) card.id: card.issuer,
  };
  final rows = await (db.select(db.transactions)
        ..where((t) => t.smsBody.isNotNull()))
      .get();

  for (final row in rows) {
    final sender = senderFromNote(row.note);
    if (sender == null) continue;
    final details = parser.parseTransactionDetails(
      sender: sender,
      body: row.smsBody!,
      date: row.date,
    );
    if (details == null) continue;

    final parsed = Transaction();
    applyParsedSmsFields(parsed, details,
        sender: sender, cardIssuer: issuers[row.cardId]);
    await (db.update(db.transactions)..where((t) => t.id.equals(row.id)))
        .write(TransactionsCompanion(
      bank: Value(parsed.bank),
      accountLast4: Value(parsed.accountLast4),
      cardLast4: Value(parsed.cardLast4),
      balanceAfter: Value(parsed.balanceAfter),
      sender: Value(parsed.sender),
    ));
  }
}
