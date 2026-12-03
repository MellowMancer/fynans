import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/entities/payee.dart';
import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/person_sort.dart';
import 'package:fynans/use_cases/sort_people.dart';

Person _r(String name,
        {double spent = 0, double received = 0, int count = 1,
        bool pinned = false}) =>
    Person(
      key: name,
      name: name,
      type: PersonType.unsorted,
      aliases: {name},
      spellings: [name],
      count: count,
      spent: spent,
      received: received,
      isFrequent: true,
      pinned: pinned,
    );

void main() {
  // Most recently seen first, as buildPeople gives them.
  final list = [
    _r('cafe', spent: 50, count: 3),
    _r('Bob', spent: 200, received: 10),
    _r('anna', received: 90, count: 5),
    _r('Zed', pinned: true),
  ];

  List<String> names(PersonSort sort) =>
      sortPeople(list, sort).map((r) => r.name).toList();

  test('each order keeps pinned people first', () {
    expect(names(PersonSort.recent), ['Zed', 'cafe', 'Bob', 'anna']);
    expect(names(PersonSort.name), ['Zed', 'anna', 'Bob', 'cafe']);
    expect(names(PersonSort.spent), ['Zed', 'Bob', 'cafe', 'anna']);
    expect(names(PersonSort.received), ['Zed', 'anna', 'Bob', 'cafe']);
    expect(names(PersonSort.count), ['Zed', 'anna', 'cafe', 'Bob']);
  });

  test('ties keep the most recently seen first', () {
    final tied = [_r('b'), _r('a')];
    expect(sortPeople(tied, PersonSort.spent).map((r) => r.name),
        ['b', 'a']);
  });
}
