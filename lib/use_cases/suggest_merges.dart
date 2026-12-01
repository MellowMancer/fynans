import 'package:fynans/entities/recipient.dart';
import 'package:fynans/use_cases/normalise_party.dart';

/// Two recipients that may be one, and why.
class MergeSuggestion {
  const MergeSuggestion(this.a, this.b, this.reason);

  final Recipient a;
  final Recipient b;
  final String reason;
}

/// The key under which a dismissed pair is stored: the two recipient keys,
/// sorted, so that the order of the pair does not matter.
String mergePairKey(String a, String b) =>
    a.compareTo(b) <= 0 ? '$a|$b' : '$b|$a';

/// The shortest word of a UPI handle that can match a first name.
const _minHandleWord = 3;

/// Pairs of frequent recipients that may be the same person or merchant.
/// A suggestion is only a suggestion: the user confirms every merge. Pairs
/// whose [mergePairKey] is in [dismissed] are skipped.
List<MergeSuggestion> suggestMerges(
  List<Recipient> recipients, {
  Set<String> dismissed = const {},
}) {
  final frequent = recipients.where((r) => r.isFrequent).toList();
  final suggestions = <MergeSuggestion>[];
  for (var i = 0; i < frequent.length; i++) {
    for (var j = i + 1; j < frequent.length; j++) {
      final a = frequent[i], b = frequent[j];
      if (dismissed.contains(mergePairKey(a.key, b.key))) continue;
      final reason = _reason(a, b);
      if (reason != null) suggestions.add(MergeSuggestion(a, b, reason));
    }
  }
  return suggestions;
}

String? _reason(Recipient a, Recipient b) {
  final aNames = _names(a), bNames = _names(b);
  for (final x in aNames) {
    for (final y in bNames) {
      if (_sameName(x, y)) return 'Same name';
    }
  }
  if (_handleMatchesName(a, bNames) || _handleMatchesName(b, aNames)) {
    return 'UPI ID matches the name';
  }
  return null;
}

/// The recipient's name-like spellings, as word lists.
List<List<String>> _names(Recipient r) => [
      for (final alias in r.aliases)
        if (!isUpiId(alias)) alias.split(' '),
    ];

/// Two names are the same when each word matches, allowing an initial for
/// a word: "j bloke" and "john bloke".
bool _sameName(List<String> x, List<String> y) {
  if (x.length != y.length) return false;
  var full = 0;
  for (var i = 0; i < x.length; i++) {
    final p = x[i], q = y[i];
    if (p == q) {
      full++;
      continue;
    }
    final initial = p.length == 1 ? p : (q.length == 1 ? q : null);
    final word = p.length == 1 ? q : p;
    if (initial == null || !word.startsWith(initial)) return false;
  }
  // At least one whole word must match, or "j b" would match anyone.
  return full > 0;
}

/// True when one of [r]'s UPI handles starts with the first word of a name:
/// "johnb@okhdfc" and "john bloke".
bool _handleMatchesName(Recipient r, List<List<String>> names) {
  for (final alias in r.aliases.where(isUpiId)) {
    final handle = alias.split('@').first.replaceAll(RegExp(r'[^a-z]'), '');
    for (final name in names) {
      final first = name.first;
      if (first.length >= _minHandleWord && handle.startsWith(first)) {
        return true;
      }
    }
  }
  return false;
}
