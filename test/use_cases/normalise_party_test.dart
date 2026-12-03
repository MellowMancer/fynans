import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/use_cases/normalise_party.dart';

void main() {
  test('spellings of one name normalise to one form', () {
    for (final (raw, expected) in [
      ('JOHN BLOKE', 'john bloke'),
      ('  John   Bloke ', 'john bloke'),
      ('Mr. John Bloke', 'john bloke'),
      ('Mr John Bloke.', 'john bloke'),
      ('Shri Raj Kumar', 'raj kumar'),
      ('Tom & Jerry Cafe', 'tom & jerry cafe'),
      ("D'Souza", "d'souza"),
      ('राज कुमार', 'राज कुमार'),
    ]) {
      expect(normaliseParty(raw), expected, reason: raw);
    }
  });

  test('a UPI ID is only lower-cased', () {
    expect(normaliseParty(' John.Doe@OKHDFC '), 'john.doe@okhdfc');
    expect(isUpiId('john.doe@okhdfc'), isTrue);
    expect(isUpiId('John Doe'), isFalse);
  });

  test('a title alone is kept, so the party is not lost', () {
    expect(normaliseParty('Mr'), 'mr');
  });
}
