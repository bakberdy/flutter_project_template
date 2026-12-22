import 'package:client_app/di/app_di.module.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_home/client_home.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Every data-source interface the app must implement. The template ships no
/// implementation: register yours (see `docs/connect-your-backend.md`), and
/// the app refuses to start while one is missing (see
/// `ensureRemoteDataSourcesRegistered`). A new module adds its own list here.
/// The template ships the ones Keycloak answers (`docs/keycloak.md`), and an
/// app that signs people in through it needs none of
/// `clientAuthOwnSignInDataSources`.
const appRemoteDataSources = <Type>[
  ...coreRemoteDataSources,
  ...sharedRemoteDataSources,
  ...clientAuthRemoteDataSources,
  ...clientProfileRemoteDataSources,
  ...clientPreferencesRemoteDataSources,
  ...clientNotificationsRemoteDataSources,
];

/// Builds the dependency injection for the services of this build
/// (`Env.services`): a `gms` build gets the implementations that need Google
/// services, a `no-gms` build their stand-ins. A build without the `SERVICES`
/// define stops here with a message that says what to pass. A build that names
/// a provider (`Env.oidc`) signs people in through Keycloak.
Future<void> configureDependencies() async {
  final keycloak = Env.oidc.isConfigured;
  final gh = GetItHelper(
    sl,
    null,
    NoEnvOrContainsAny({
      Env.services.name,
      if (keycloak) keycloakSignIn.name,
    }),
  );
  await CorePackageModule().init(gh);
  await SharedPackageModule().init(gh);
  await ClientAuthPackageModule().init(gh);
  await ClientProfilePackageModule().init(gh);
  await ClientPreferencesPackageModule().init(gh);
  await ClientNotificationsPackageModule().init(gh);
  await ClientHomePackageModule().init(gh);
  ensureRemoteDataSourcesRegistered(
    sl,
    remoteDataSources: keycloak
        ? appRemoteDataSources.where(
            (type) => !clientAuthOwnSignInDataSources.contains(type),
          )
        : appRemoteDataSources,
  );
  sl<ApiClientFactory>().registerHeadersProvider(
    sl<AcceptLanguageHeadersProvider>(),
  );
  await ClientAppPackageModule().init(gh);
}
