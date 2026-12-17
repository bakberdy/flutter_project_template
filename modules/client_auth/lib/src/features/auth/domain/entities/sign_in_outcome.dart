import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What a verified SMS code or an Apple / Google identity led to
/// (contract `AuthSignInResponse`, BRQ-01 S3.4, S4.2).
sealed class SignInOutcome extends Equatable {
  const SignInOutcome();
}

/// An existing account signed in; its tokens are stored.
final class SignedIn extends SignInOutcome {
  const SignedIn({
    required this.userId,
    required this.consentRequired,
    this.restriction,
  });

  final String userId;

  /// A new legal document version needs re-consent (BRQ-01 A22).
  final bool consentRequired;

  /// Why the account has a restricted session (`session_scope:
  /// account_restricted`, BRQ-01 A19); null for a full session.
  final AccountRestriction? restriction;

  @override
  List<Object?> get props => [userId, consentRequired, restriction];
}

/// The number or identity has no account yet: registration (S5) redeems
/// [token].
final class RegistrationRequired extends SignInOutcome {
  const RegistrationRequired({required this.token});

  final RegistrationToken token;

  @override
  List<Object?> get props => [token];
}
