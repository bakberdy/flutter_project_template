import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_sign_in_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/sign_in_with_apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:injectable/injectable.dart';

/// The identity providers of the app: the Apple and Google SDKs.
@module
abstract class IdentityProviderModule {
  @singleton
  AppleIdentityProvider appleIdentityProvider() =>
      SignInWithAppleIdentityProvider();

  @singleton
  GoogleIdentityProvider googleIdentityProvider(GoogleClientIds clientIds) =>
      GoogleSignInIdentityProvider(clientIds);
}
