import 'package:fynans/entities/recipient.dart';
import 'package:fynans/entities/recipient_sort.dart';

/// [recipients] in [sort] order, pinned first. [recipients] must come most
/// recently seen first, as `buildRecipients` gives them: that order is
/// [RecipientSort.recent], and it breaks every tie.
List<Recipient> sortRecipients(List<Recipient> recipients, RecipientSort sort) {
  final position = {for (final (i, r) in recipients.indexed) r.key: i};

  int by(Recipient a, Recipient b) => switch (sort) {
        RecipientSort.recent => 0,
        RecipientSort.name =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        RecipientSort.spent => b.spent.compareTo(a.spent),
        RecipientSort.received => b.received.compareTo(a.received),
        RecipientSort.count => b.count.compareTo(a.count),
      };

  return [...recipients]..sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      final order = by(a, b);
      return order != 0 ? order : position[a.key]!.compareTo(position[b.key]!);
    });
}
