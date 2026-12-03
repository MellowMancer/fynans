/// What an SMS sighting found.
enum SightingType {
  /// A credit card, by its card digits.
  creditCard,

  /// A debit card, by its card digits.
  debitCard,

  /// A bank account, by its account digits, with no card named.
  account,
}

/// A card or bank account sighted in SMS that matches no registered card:
/// a "we noticed this, is it yours?" candidate. The SMS's spend is saved on
/// its own; a sighting only prompts the user to register the card.
class DetectedCard {
  /// Storage-assigned row identity, null until the record has been saved.
  int? id;

  /// Best-effort friendly name derived from the sender; the user can retype
  /// it when confirming, so this is a starting point, not a fact.
  late String issuerGuess;

  /// The raw SMS sender that produced this sighting.
  late String sender;

  /// What was found: a credit card, a debit card or a bank account.
  SightingType type = SightingType.creditCard;

  /// The card's last digits. Null for an [SightingType.account] sighting.
  String? last4;

  /// The bank account's last digits, if the SMS named them. Always set for
  /// an [SightingType.account] sighting. It fills the account field when
  /// the user registers the card.
  String? accountLast4;

  late DateTime firstSeen;
  late DateTime lastSeen;

  /// How many SMS have matched this sighting so far.
  int sightingCount = 1;

  /// True once the user says "not mine" — the sighting stays around (so a
  /// re-sighting doesn't recreate it) but is filtered out of the prompt.
  bool dismissed = false;
}
