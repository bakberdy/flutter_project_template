import 'package:equatable/equatable.dart';

/// The short-lived token of a verified number or provider identity that has no
/// account yet (`registration_required`), which the registration redeems.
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
