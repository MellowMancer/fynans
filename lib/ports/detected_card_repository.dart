import 'package:fynans/entities/detected_card.dart';

/// Abstract seam for "cards seen in SMS but not registered" candidates.
abstract class DetectedCardRepository {
  /// Records or updates a sighting, identified by issuer, [type] and digits:
  /// [last4] for a card, [accountLast4] for an account. No-ops if a
  /// dismissed sighting already exists for it: dismissal is sticky.
  Future<void> recordSighting({
    required String sender,
    required String issuerGuess,
    required DateTime seenAt,
    SightingType type = SightingType.creditCard,
    String? last4,
    String? accountLast4,
  });

  /// Live, non-dismissed sightings, most recently seen first.
  Stream<List<DetectedCard>> watchPending();

  /// Marks [card] as "not mine" — stays on disk so a future sighting of the
  /// same (issuerGuess, last4) doesn't recreate the prompt.
  Future<void> dismiss(DetectedCard card);

  /// Removes [card] entirely — used once it's been registered as a real
  /// card, so the sighting doesn't linger looking like an open prompt.
  Future<void> remove(DetectedCard card);
}
