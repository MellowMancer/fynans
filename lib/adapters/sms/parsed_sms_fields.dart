import 'package:fynans/adapters/sms/parsed_transaction.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/guess_card_issuer.dart';

/// The start of the note that the importer wrote on every transaction it
/// imported before schema version 3. The sender follows it, up to the next
/// [noteSeparator]. The importer no longer writes a note: `smsId` marks an
/// imported transaction, and the values that the note held are fields now.
/// The backfill still reads these notes on older rows.
const autoImportNotePrefix = 'Auto-imported from SMS';

/// The separator between the parts of that note.
const noteSeparator = ' · ';

/// Copies the values that an SMS carries onto [transaction], so that the SMS
/// text itself is not needed. [cardIssuer] is the issuer of the card that the
/// transaction is linked to, if any; it names the bank better than a guess
/// from the sender.
void applyParsedSmsFields(
  Transaction transaction,
  ParsedTransactionDetails details, {
  required String sender,
  String? cardIssuer,
}) {
  // On a card SMS, the parser's account number holds the card's digits, so
  // only a bank account SMS gives account digits.
  final isAccountSms = !details.isCreditCard && details.cardLast4 == null;
  transaction
    ..bank = cardIssuer ?? guessCardIssuer(sender)
    ..accountLast4 = isAccountSms ? details.accountNumber : null
    ..cardLast4 = details.cardLast4
    ..balanceAfter = details.balance
    ..sender = sender;
}

/// The sender named in a note that the importer wrote before version 3, or
/// null when the note is not one, for example after the user rewrote it.
String? senderFromNote(String? note) {
  const start = '$autoImportNotePrefix$noteSeparator';
  if (note == null || !note.startsWith(start)) return null;
  final sender = note.substring(start.length).split(noteSeparator).first.trim();
  return sender.isEmpty ? null : sender;
}
