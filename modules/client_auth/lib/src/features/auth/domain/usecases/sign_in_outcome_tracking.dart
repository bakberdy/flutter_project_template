import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:shared/shared.dart';

/// Keeps or drops the registration token a sign-in returned, the same for
/// SMS and Apple / Google, and names the outcome for
/// analytics.
extension SignInOutcomeTokenX on SignInOutcome {
  /// Holds the token of a new identity, clears it for a sign-in; a
  /// restricted session keeps its restriction for the restricted state
  ///, any other sign-in drops an old one.
  void applyTo(
    RegistrationTokenHolder holder,
    AccountRestrictionHolder restrictionHolder,
  ) {
    switch (this) {
      case SignedIn(:final restriction):
        holder.clear();
        if (restriction == null) {
          restrictionHolder.clear();
        } else {
          restrictionHolder.hold(restriction);
        }
      case RegistrationRequired(:final token):
        holder.hold(token);
    }
  }

  /// `signed_in` or `registration_required`.
  String get analyticsName => switch (this) {
    SignedIn() => 'signed_in',
    RegistrationRequired() => 'registration_required',
  };
}
