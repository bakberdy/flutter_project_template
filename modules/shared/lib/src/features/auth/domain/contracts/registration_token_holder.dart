import 'package:equatable/equatable.dart';

/// The short-lived token of a verified number or provider identity that
/// has no account yet (`registration_required`, BRQ-01 S3.4, S4.2), which
/// the registration (S5) redeems.
class RegistrationToken extends Equatable {
  const RegistrationToken({required this.value, required this.expiresAt});

  /// Opaque and single use; never logged or persisted.
  final String value;

  /// When the backend stops accepting [value] (30 minutes after issue).
  final DateTime expiresAt;

  /// Whether [value] is no longer accepted at [now].
  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  @override
  List<Object?> get props => [value, expiresAt];
}

/// Keeps the [RegistrationToken] in memory between the sign-in that issued
/// it and the registration that redeems it.
///
/// The sign-in module holds it; the registration reads it and clears it
/// once redeemed. It is never written to storage, so a restart starts a
/// new sign-in.
abstract interface class RegistrationTokenHolder {
  /// The held token; null when none is held or the held one has expired.
  RegistrationToken? get current;

  /// Replaces the held token with [token].
  void hold(RegistrationToken token);

  /// Drops the held token.
  void clear();
}
