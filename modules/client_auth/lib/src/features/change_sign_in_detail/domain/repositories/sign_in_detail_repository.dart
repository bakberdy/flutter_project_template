import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:core/core.dart';

/// Changing the password or the e-mail address on the provider's page in the
/// system browser.
abstract interface class SignInDetailRepository {
  /// Opens the page of [detail] and waits for the person to come back. The
  /// session they signed in to on the way there replaces the stored one, but
  /// only when it belongs to the account [userId].
  ///
  /// A success says that the page reported the change. A new e-mail address
  /// has to be confirmed first, so that page ends when the person closes the
  /// browser. Fails with a `BrowserSignInFailure`, a
  /// `ChangeSignInDetailFailure` or a transport failure of `core`.
  FutureEither<void> change(SignInDetail detail, {required String userId});
}
