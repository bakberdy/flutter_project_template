import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:injectable/injectable.dart';

/// The providers whose "Continue with" button this platform offers: Apple
/// on iOS, Google when its client id is configured. A provider that cannot
/// tell is not offered.
@lazySingleton
class GetAuthProvidersUseCase {
  GetAuthProvidersUseCase(this._apple, this._google);

  final AppleIdentityProvider _apple;
  final GoogleIdentityProvider _google;

  List<IdentityProvider> call() => [
    if (_apple.isAvailable.getOrElse(() => false)) IdentityProvider.apple,
    if (_google.isAvailable.getOrElse(() => false)) IdentityProvider.google,
  ];
}
