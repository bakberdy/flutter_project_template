// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Google sign-in on the device, in place of the `google_sign_in` plugin
/// (which has no test implementation): the module's own
/// `GoogleIdentityProvider` contract is faked. Offered on iOS and Android
/// when a client id is configured (Story 101.4 D3), so a test sets
/// [available] before the screen is pumped.
class FakeGoogleIdentityProvider implements GoogleIdentityProvider {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const requestIdTokenOp = 'google_identity.request_id_token';

  /// Whether the platform offers the button.
  bool available = false;

  /// What Google's picker ends with: a token, or [cancelled] / an SDK failure
  /// when set.
  bool cancelled = false;
  bool sdkFails = false;

  @override
  Either<Failure, bool> get isAvailable => Right(available);

  @override
  FutureEither<String> requestIdToken() async {
    await FakeCallControl.instance.enter(requestIdTokenOp);
    const source = 'FakeGoogleIdentityProvider.requestIdToken';
    if (cancelled) {
      return const Left(
        ProviderSignInCancelledFailure(
          provider: IdentityProvider.google,
          source: source,
        ),
      );
    }
    if (sdkFails) {
      return const Left(
        ProviderSdkFailure(provider: IdentityProvider.google, source: source),
      );
    }
    return const Right('google-id-token');
  }
}
