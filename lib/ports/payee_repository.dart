import 'package:fynans/entities/payee.dart';

/// Where the user's decisions about recipients are kept: the payees they
/// acted on, the spellings (aliases) that belong to each, and the merge
/// suggestions they dismissed.
abstract class PayeeRepository {
  /// Every payee and alias, again after each change.
  Stream<PayeeDirectory> watchDirectory();

  /// The payee with [id], or null.
  Future<Payee?> fetchPayee(String id);

  /// Saves [payee]: inserts it, or replaces the one with its id.
  Future<void> save(Payee payee);

  /// Saves [into] and makes every alias in [aliases] belong to it, then
  /// deletes the payees in [absorbed]. All or nothing.
  Future<void> merge(
    Payee into, {
    required Set<String> aliases,
    Set<String> absorbed = const {},
  });

  /// Detaches [alias] from its payee, so that the spelling is a recipient of
  /// its own again. A payee left with no aliases is deleted.
  Future<void> splitOff(String alias);

  /// Remembers that the user said a suggested pair is not the same.
  Future<void> dismiss(String pairKey);

  /// The pair keys that the user dismissed, again after each change.
  Stream<Set<String>> watchDismissed();
}
