import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_sign_in_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/sign_in_with_apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/unavailable_google_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// The identity providers of the app: the Apple and Google SDKs. Google
/// sign-in needs Google services, so a `no-gms` build registers a provider
/// that is never offered instead.
@module
abstract class IdentityProviderModule {
  @singleton
  AppleIdentityProvider appleIdentityProvider() =>
      SignInWithAppleIdentityProvider();

  @gmsServices
  @singleton
  GoogleIdentityProvider googleIdentityProvider(GoogleClientIds clientIds) =>
      GoogleSignInIdentityProvider(clientIds);

  @noGmsServices
  @singleton
  GoogleIdentityProvider unavailableGoogleIdentityProvider() =>
      const UnavailableGoogleIdentityProvider();
}
