/// Titles that do not change who a party is: "Mr John" is "John".
const _titles = {'mr', 'mrs', 'ms', 'miss', 'dr', 'shri', 'sri', 'smt'};

final _upiId = RegExp(r'^[\w.-]+@[\w.-]+$');
final _punctuation = RegExp(r"[^\p{L}\p{M}\p{N}&'\s]", unicode: true);
final _spaces = RegExp(r'\s+');

/// True when [party] is a UPI ID, for example "john@okhdfc".
bool isUpiId(String party) => _upiId.hasMatch(party.trim());

/// The form of a transaction's party that identifies who it is: lower case,
/// single spaces, no titles and no punctuation. A UPI ID is only lower-cased.
/// Spellings with the same normalised form are the same recipient.
String normaliseParty(String party) {
  final lower = party.trim().toLowerCase();
  if (_upiId.hasMatch(lower)) return lower;
  final words = lower
      .replaceAll(_punctuation, ' ')
      .split(_spaces)
      .where((w) => w.isNotEmpty)
      .toList();
  while (words.length > 1 && _titles.contains(words.first)) {
    words.removeAt(0);
  }
  return words.join(' ');
}
