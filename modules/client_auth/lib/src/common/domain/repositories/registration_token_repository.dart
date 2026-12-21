import 'package:client_auth/src/common/domain/entities/registration_token.dart';

/// Keeps the [RegistrationToken] in memory between the sign-in that issued
/// it and the registration that redeems it.
///
/// The sign-in module holds it; the registration reads it and clears it
/// once redeemed. It is never written to storage, so a restart starts a
/// new sign-in.
abstract interface class RegistrationTokenRepository {
  /// The held token; null when none is held or the held one has expired.
  RegistrationToken? get current;

  /// Replaces the held token with [token].
  void hold(RegistrationToken token);

  /// Drops the held token.
  void clear();
}
