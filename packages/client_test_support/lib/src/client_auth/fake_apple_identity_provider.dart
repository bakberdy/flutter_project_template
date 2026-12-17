// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Sign in with Apple on the device, in place of the `sign_in_with_apple`
/// plugin (which has no test implementation): the plugin is not mocked, the
/// module's own `AppleIdentityProvider` contract is. Offered on iOS only
/// (BRQ-01 5), so a test sets [available] before the screen is pumped.
class FakeAppleIdentityProvider implements AppleIdentityProvider {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const requestCredentialOp = 'apple_identity.request_credential';

  /// Whether the platform offers the button.
  bool available = false;

  /// What Apple's sheet ends with: a credential, or [cancelled] / an SDK
  /// failure when set.
  bool cancelled = false;
  bool sdkFails = false;

  @override
  Either<Failure, bool> get isAvailable => Right(available);

  @override
  FutureEither<AppleCredential> requestCredential() async {
    await FakeCallControl.instance.enter(requestCredentialOp);
    const source = 'FakeAppleIdentityProvider.requestCredential';
    if (cancelled) {
      return const Left(
        ProviderSignInCancelledFailure(
          provider: IdentityProvider.apple,
          source: source,
        ),
      );
    }
    if (sdkFails) {
      return const Left(
        ProviderSdkFailure(provider: IdentityProvider.apple, source: source),
      );
    }
    return const Right(
      AppleCredential(identityToken: 'apple-identity-token', nonce: 'nonce'),
    );
  }
}
