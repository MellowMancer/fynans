import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/recipient_sort.dart';
import 'package:fynans/use_cases/sort_recipients.dart';

Recipient _r(String name,
        {double spent = 0, double received = 0, int count = 1,
        bool pinned = false}) =>
    Recipient(
      key: name,
      name: name,
      type: RecipientType.unsorted,
      aliases: {name},
      spellings: [name],
      count: count,
      spent: spent,
      received: received,
      isFrequent: true,
      pinned: pinned,
    );

void main() {
  // Most recently seen first, as buildRecipients gives them.
  final list = [
    _r('cafe', spent: 50, count: 3),
    _r('Bob', spent: 200, received: 10),
    _r('anna', received: 90, count: 5),
    _r('Zed', pinned: true),
  ];

  List<String> names(RecipientSort sort) =>
      sortRecipients(list, sort).map((r) => r.name).toList();

  test('each order keeps pinned recipients first', () {
    expect(names(RecipientSort.recent), ['Zed', 'cafe', 'Bob', 'anna']);
    expect(names(RecipientSort.name), ['Zed', 'anna', 'Bob', 'cafe']);
    expect(names(RecipientSort.spent), ['Zed', 'Bob', 'cafe', 'anna']);
    expect(names(RecipientSort.received), ['Zed', 'anna', 'Bob', 'cafe']);
    expect(names(RecipientSort.count), ['Zed', 'anna', 'cafe', 'Bob']);
  });

  test('ties keep the most recently seen first', () {
    final tied = [_r('b'), _r('a')];
    expect(sortRecipients(tied, RecipientSort.spent).map((r) => r.name),
        ['b', 'a']);
  });
}
