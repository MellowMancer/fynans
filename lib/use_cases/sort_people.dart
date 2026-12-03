import 'package:fynans/entities/person.dart';
import 'package:fynans/entities/person_sort.dart';

/// [people] in [sort] order, pinned first. [people] must come most
/// recently seen first, as `buildPeople` gives them: that order is
/// [PersonSort.recent], and it breaks every tie.
List<Person> sortPeople(List<Person> people, PersonSort sort) {
  final position = {for (final (i, r) in people.indexed) r.key: i};

  int by(Person a, Person b) => switch (sort) {
        PersonSort.recent => 0,
        PersonSort.name =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        PersonSort.spent => b.spent.compareTo(a.spent),
        PersonSort.received => b.received.compareTo(a.received),
        PersonSort.count => b.count.compareTo(a.count),
      };

  return [...people]..sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final order = by(a, b);
      return order != 0 ? order : position[a.key]!.compareTo(position[b.key]!);
    });
}
