import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/features/auth/data/models/account_restriction_model.dart';
import 'package:equatable/equatable.dart';

/// The answer of a sign-in: an existing account is signed in, a new identity
/// has to register first.
sealed class SignInResult extends Equatable {
  const SignInResult();
}

final class SignedInResult extends SignInResult {
  const SignedInResult({
    required this.userId,
    required this.tokens,
    this.consentRequired = false,
    this.restriction,
  });

  final String userId;
  final SessionTokens tokens;

  /// A consent document has a new version the person has not accepted.
  final bool consentRequired;
  final AccountRestrictionModel? restriction;

  @override
  List<Object?> get props => [userId, tokens, consentRequired, restriction];
}

final class RegistrationRequiredResult extends SignInResult {
  const RegistrationRequiredResult({
    required this.registrationToken,
    required this.expiresAt,
  });

  /// Proves the verified identity when the registration is sent.
  final String registrationToken;
  final DateTime expiresAt;

  @override
  List<Object?> get props => [registrationToken, expiresAt];
}
