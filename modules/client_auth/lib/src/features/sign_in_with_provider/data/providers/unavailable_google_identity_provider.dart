import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The [GoogleIdentityProvider] of a `no-gms` build: Google sign-in is not
/// offered, and nothing of Google's is called.
class UnavailableGoogleIdentityProvider implements GoogleIdentityProvider {
  const UnavailableGoogleIdentityProvider();

  @override
  Either<Failure, bool> get isAvailable => const Right(false);

  @override
  FutureEither<String> requestIdToken() async => const Left(
    ProviderUnavailableFailure(
      provider: IdentityProvider.google,
      source: 'UnavailableGoogleIdentityProvider.requestIdToken',
    ),
  );
}
