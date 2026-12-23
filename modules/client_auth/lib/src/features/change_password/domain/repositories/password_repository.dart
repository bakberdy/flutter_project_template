import 'package:core/core.dart';

/// Changing the password on the provider's page in the system browser.
abstract interface class PasswordRepository {
  /// Opens the page and waits for the person to come back. The session they
  /// signed in to on the way there replaces the stored one, but only when it
  /// belongs to the account [userId].
  ///
  /// A success says that the page reported the change. Fails with a
  /// `BrowserSignInFailure`, a `ChangePasswordFailure` or a transport
  /// failure of `core`.
  FutureEither<void> change({required String userId});
}
