import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// Signing in on the provider's page in the system browser.
abstract interface class BrowserSignInRepository {
  /// Opens the page, waits for the person to come back and keeps the session
  /// they signed in to. [SignInMode.register] opens the registration page.
  /// Fails with a `BrowserSignInFailure`, or with a transport failure of
  /// `core`.
  FutureEither<void> signIn(SignInMode mode);
}
