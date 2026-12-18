import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/providers/google_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// [GoogleIdentityProvider] with a made-up ID token, in place of Google's
/// account picker. [cancelled] and [sdkFails] play the two ways the picker
/// fails.
class SampleGoogleIdentityProvider
    implements GoogleIdentityProvider, SampleDataSource {
  static const requestIdTokenOp = 'google_identity.request_id_token';

  final SampleBehavior behavior = SampleBehavior();

  /// Whether the button is offered.
  bool available = true;

  bool cancelled = false;
  bool sdkFails = false;

  @override
  Either<Failure, bool> get isAvailable => Right(available);

  @override
  FutureEither<String> requestIdToken() async {
    await behavior.enter(requestIdTokenOp);
    const source = 'SampleGoogleIdentityProvider.requestIdToken';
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
    return const Right('sample-google-id-token');
  }
}
