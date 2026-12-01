import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/use_cases/suggest_merges.dart';

Recipient _r(String alias, {bool frequent = true}) => Recipient(
      key: '${Recipient.implicitPrefix}$alias',
      name: alias,
      type: RecipientType.unsorted,
      aliases: {alias},
      spellings: [alias],
      count: 2,
      spent: 0,
      received: 0,
      isFrequent: frequent,
    );

void main() {
  test('an initial and a full name are suggested as the same name', () {
    final s = suggestMerges([_r('j bloke'), _r('john bloke')]);
    expect(s.single.reason, 'Same name');
  });

  test('a UPI handle that starts with a first name is suggested', () {
    final s = suggestMerges([_r('johnb@okhdfc'), _r('john bloke')]);
    expect(s.single.reason, 'UPI ID matches the name');
  });

  test('different people are not suggested', () {
    expect(suggestMerges([_r('john bloke'), _r('jane doe')]), isEmpty);
    expect(suggestMerges([_r('j b'), _r('jo bo')]), isEmpty,
        reason: 'initials alone are too weak');
  });

  test('a dismissed pair and one-off recipients are skipped', () {
    final a = _r('j bloke'), b = _r('john bloke');
    expect(suggestMerges([a, b], dismissed: {mergePairKey(b.key, a.key)}),
        isEmpty);
    expect(suggestMerges([a, _r('john bloke', frequent: false)]), isEmpty);
  });
}
