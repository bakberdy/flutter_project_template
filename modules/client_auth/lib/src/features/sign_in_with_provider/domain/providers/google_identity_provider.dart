import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Google sign-in on the device. Fails with a
/// `ProviderSignInCancelledFailure` or a `ProviderSdkFailure`.
abstract interface class GoogleIdentityProvider {
  /// Whether this platform offers Google sign-in and its client id is
  /// configured.
  Either<Failure, bool> get isAvailable;

  /// Shows Google's account picker and returns the ID token.
  FutureEither<String> requestIdToken();
}
