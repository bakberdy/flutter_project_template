import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:equatable/equatable.dart';
import 'package:shared/shared.dart';

/// What a verified SMS code or an Apple / Google identity led to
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

  /// A new legal document version needs re-consent.
  final bool consentRequired;

  /// Why the account has a restricted session; null for a full session.
  final AccountRestriction? restriction;

  @override
  List<Object?> get props => [userId, consentRequired, restriction];
}

/// The number or identity has no account yet: registration redeems
/// [token].
final class RegistrationRequired extends SignInOutcome {
  const RegistrationRequired({required this.token});

  final RegistrationToken token;

  @override
  List<Object?> get props => [token];
}
