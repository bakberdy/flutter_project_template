import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Sign in with Apple on the device (Story 101.4, D2). Fails with a
/// `ProviderSignInCancelledFailure` or a `ProviderSdkFailure`.
abstract interface class AppleIdentityProvider {
  /// Whether this platform offers Apple sign-in (iOS only, BRQ-01 1.5).
  Either<Failure, bool> get isAvailable;

  /// Shows Apple's sheet and returns the identity token with its nonce.
  FutureEither<AppleCredential> requestCredential();
}
