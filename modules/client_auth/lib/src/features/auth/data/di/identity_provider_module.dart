import 'package:client_auth/src/features/auth/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/auth/data/providers/google_sign_in_identity_provider.dart';
import 'package:client_auth/src/features/auth/data/providers/sample_apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/data/providers/sample_google_identity_provider.dart';
import 'package:client_auth/src/features/auth/data/providers/sample_identity_providers.dart';
import 'package:client_auth/src/features/auth/data/providers/sign_in_with_apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:injectable/injectable.dart';

/// The identity providers of the app: the simulated ones, or the SDK ones
/// (see [SampleIdentityProviders]).
@module
abstract class IdentityProviderModule {
  @singleton
  AppleIdentityProvider appleIdentityProvider() =>
      SampleIdentityProviders.simulated
      ? SampleAppleIdentityProvider()
      : SignInWithAppleIdentityProvider();

  @singleton
  GoogleIdentityProvider googleIdentityProvider(GoogleClientIds clientIds) =>
      SampleIdentityProviders.simulated
      ? SampleGoogleIdentityProvider()
      : GoogleSignInIdentityProvider(clientIds);
}
