import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Google sign-in on the device (Story 101.4, D2). Fails with a
/// `ProviderSignInCancelledFailure` or a `ProviderSdkFailure`.
abstract interface class GoogleIdentityProvider {
  /// Whether this platform offers Google sign-in and its client id is
  /// configured (Story 101.4, D3).
  Either<Failure, bool> get isAvailable;

  /// Shows Google's account picker and returns the ID token.
  FutureEither<String> requestIdToken();
}
