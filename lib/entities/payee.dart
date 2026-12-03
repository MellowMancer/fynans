/// Whether someone in People is an individual or a merchant.
enum PersonType {
  person,
  merchant,

  /// The signals were not clear enough to choose.
  unsorted,
}

/// A person that the user has acted on: renamed, merged, pinned or given
/// a type. People that the user never touched have no [Payee]; they are
/// worked out from the transactions (see `buildPeople`).
class Payee {
  Payee({
    required this.id,
    required this.name,
    required this.createdAt,
    this.type,
    this.pinned = false,
  });

  /// A UUID, so that the record can sync between phones later.
  final String id;

  final String name;

  /// The type the user chose, or null to let the app classify it.
  final PersonType? type;

  /// Pinned people stay at the top of the list and never fade.
  final bool pinned;

  final DateTime createdAt;

  /// A copy with the given fields changed. [autoType] clears the type, so
  /// that the app classifies the person again.
  Payee copyWith({
    String? name,
    PersonType? type,
    bool autoType = false,
    bool? pinned,
  }) =>
      Payee(
        id: id,
        name: name ?? this.name,
        type: autoType ? null : (type ?? this.type),
        pinned: pinned ?? this.pinned,
        createdAt: createdAt,
      );
}

/// One spelling of a person, in its normalised form (see
/// `normaliseParty`), and the payee it belongs to.
class PayeeAlias {
  const PayeeAlias({required this.alias, required this.payeeId});

  final String alias;
  final String payeeId;
}

/// Every stored payee and alias, read together so that they always match.
class PayeeDirectory {
  const PayeeDirectory({this.payees = const [], this.aliases = const []});

  final List<Payee> payees;
  final List<PayeeAlias> aliases;
}
