import 'package:client_auth/src/features/auth/data/providers/apple_nonce.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// [AppleIdentityProvider] on `sign_in_with_apple`: no name or e-mail
/// scope (the registration asks for the name), the SHA-256 of a fresh
/// nonce in each request.
@Singleton(as: AppleIdentityProvider)
class SignInWithAppleIdentityProvider implements AppleIdentityProvider {
  @override
  Either<Failure, bool> get isAvailable =>
      Right(!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  @override
  FutureEither<AppleCredential> requestCredential() async {
    final source = '$runtimeType.requestCredential';
    final nonce = AppleNonce.generate();
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [],
        nonce: AppleNonce.sha256Of(nonce),
      );
      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        return Left(
          ProviderSdkFailure(provider: IdentityProvider.apple, source: source),
        );
      }
      return Right(AppleCredential(identityToken: identityToken, nonce: nonce));
    } on SignInWithAppleAuthorizationException catch (error) {
      return Left(
        error.code == AuthorizationErrorCode.canceled
            ? ProviderSignInCancelledFailure(
                provider: IdentityProvider.apple,
                source: source,
              )
            : ProviderSdkFailure(
                provider: IdentityProvider.apple,
                source: source,
              ),
      );
    } on Object {
      return Left(
        ProviderSdkFailure(provider: IdentityProvider.apple, source: source),
      );
    }
  }
}
