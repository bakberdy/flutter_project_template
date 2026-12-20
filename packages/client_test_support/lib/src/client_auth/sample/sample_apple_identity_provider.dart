// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

/// [AppleIdentityProvider] with a made-up credential, in place of Apple's
/// sheet. Offered on iOS only, like the real one, unless [available] says
/// otherwise. [cancelled] and [sdkFails] play the two ways the sheet fails.
class SampleAppleIdentityProvider implements AppleIdentityProvider {
  static const requestCredentialOp = 'apple_identity.request_credential';

  final SampleCalls behavior = SampleCalls();

  /// Whether the button is offered; null follows the platform.
  bool? available;

  bool cancelled = false;
  bool sdkFails = false;

  @override
  Either<Failure, bool> get isAvailable => Right(
    available ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS),
  );

  @override
  FutureEither<AppleCredential> requestCredential() async {
    await behavior.enter(requestCredentialOp);
    const source = 'SampleAppleIdentityProvider.requestCredential';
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
      AppleCredential(
        identityToken: 'sample-apple-identity-token',
        nonce: 'sample-nonce',
      ),
    );
  }
}
