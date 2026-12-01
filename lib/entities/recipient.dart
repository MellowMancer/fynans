import 'package:fynans/entities/payee.dart';

/// A person or merchant behind one or more spellings of a transaction's
/// party, worked out from the transactions and the stored [PayeeDirectory].
/// Never stored itself.
class Recipient {
  const Recipient({
    required this.key,
    required this.name,
    required this.type,
    required this.aliases,
    required this.spellings,
    required this.count,
    required this.spent,
    required this.received,
    required this.isFrequent,
    this.payeeId,
    this.pinned = false,
    this.lastSeen,
  });

  /// The key of an implicit recipient: this prefix and its normalised party.
  static const implicitPrefix = 'party:';

  /// The payee's id, or [implicitPrefix] and the normalised party when the
  /// user has never acted on this recipient.
  final String key;

  final String name;
  final RecipientType type;

  /// The normalised spellings that resolve to this recipient.
  final Set<String> aliases;

  /// The party texts as written in the transactions.
  final List<String> spellings;

  /// The number of transactions with this recipient.
  final int count;

  /// The total of the money sent to this recipient.
  final double spent;

  /// The total of the money received from this recipient.
  final double received;

  /// Seen in two or more transactions, or acted on by the user. The list
  /// shows these; the others are under "Seen once".
  final bool isFrequent;

  /// The stored payee's id, or null for an implicit recipient.
  final String? payeeId;

  final bool pinned;
  final DateTime? lastSeen;

  bool get isStored => payeeId != null;
}
