import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/transaction.dart';
import 'package:fynans/use_cases/normalise_party.dart';

/// How far the score must lean before a recipient is called a person or a
/// merchant. Anything closer stays unsorted.
const _decisive = 2;

/// Words that only a business uses in its name.
const _businessWords = {
  'pvt', 'private', 'ltd', 'limited', 'llp', 'inc', 'store', 'stores',
  'mart', 'enterprises', 'restaurant', 'cafe', 'hotel', 'services',
  'solutions', 'traders', 'pharmacy', 'foods', 'retail', 'technologies',
  'industries', 'agency', 'supermarket',
};

/// UPI IDs that merchants' payment providers hand out.
final _merchantUpi = RegExp(
    r'^(paytmqr|paytm-|bharatpe|razorpay|rzp|gpay-|ezetap|pinelabs|q\d{6,}|'
    r'.*merchant)|\.rzp@');

/// UPI IDs that look like a person's: a phone number or a name.
final _personUpi = RegExp(r'^(\d{10}|[a-z]+([._][a-z]+)*\d{0,3})@');

/// SMS wording that names a shop or a card terminal.
final _merchantWording = RegExp(r'\b(at|pos|purchase|merchant)\b');

/// SMS wording that names a person or a person-to-person transfer.
final _personWording = RegExp(r'\b(to (mr|ms|mrs)|p2p|imps|neft)\b');

/// Whether the transactions with one recipient look like a person's or a
/// merchant's. Each signal adds to one side; a close score is unsorted.
RecipientType classifyRecipient(List<Transaction> transactions) {
  var score = 0; // above 0 leans merchant, below 0 leans person

  // People rarely take card payments.
  if (transactions.any((t) => t.cardId != null || t.cardLast4 != null)) {
    score += 3;
  }

  // Money that goes both ways, not counting refunds, is between people.
  final paid = transactions.any((t) => !t.isInflow);
  final paidBack = transactions
      .any((t) => t.isInflow && t.kind != TransactionKind.refund);
  if (paid && paidBack) score -= 3;

  final bodies = transactions
      .map((t) => t.smsBody?.toLowerCase())
      .whereType<String>()
      .toList();
  if (bodies.any(_merchantWording.hasMatch)) score += 1;
  if (bodies.any(_personWording.hasMatch)) score -= 1;

  for (final party in transactions.map((t) => t.party.trim()).toSet()) {
    final normal = normaliseParty(party);
    if (isUpiId(normal)) {
      if (_merchantUpi.hasMatch(normal)) {
        score += 2;
      } else if (_personUpi.hasMatch(normal)) {
        score -= 1;
      }
    } else if (normal.split(' ').any(_businessWords.contains)) {
      score += 2;
    }
  }

  if (score >= _decisive) return RecipientType.merchant;
  if (score <= -_decisive) return RecipientType.person;
  return RecipientType.unsorted;
}
