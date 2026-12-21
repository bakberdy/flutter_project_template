import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// What this device keeps of the signed-in account. Used when the account is
/// deleted, so nothing of it stays behind.
abstract interface class LocalAccountDataRepository {
  /// Removes the sign-in tokens, the held restriction and every other value
  /// this module keeps for the account.
  FutureEither<Unit> clear();
}
