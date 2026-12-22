import 'package:client_auth/src/common/config/di/client_auth_di.module.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_client_ids.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/google_sign_in_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/data/providers/unavailable_google_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/apple_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/providers/google_identity_provider.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/get_auth_providers_use_case.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  Future<GetIt> build(MobileServices services) async {
    final sl = GetIt.asNewInstance();
    await ClientAuthPackageModule().init(
      SelectiveGetItHelper(sl, services.name, {
        GoogleIdentityProvider,
        GoogleClientIds,
        AppleIdentityProvider,
        GetAuthProvidersUseCase,
      }),
    );
    return sl;
  }

  test('a gms build signs in with Google through its SDK', () async {
    final sl = await build(MobileServices.gms);

    expect(sl<GoogleIdentityProvider>(), isA<GoogleSignInIdentityProvider>());
  });

  test('a no-gms build offers no Google button', () async {
    final sl = await build(MobileServices.noGms);

    expect(
      sl<GoogleIdentityProvider>(),
      isA<UnavailableGoogleIdentityProvider>(),
    );
    final providers = await sl<GetAuthProvidersUseCase>()(const NoParams());

    expect(
      providers.getOrElse(() => throw StateError('failed')),
      isNot(contains(IdentityProvider.google)),
    );
  });
}
