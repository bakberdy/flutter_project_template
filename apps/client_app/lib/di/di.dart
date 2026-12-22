import 'package:client_app/di/app_di.module.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_home/client_home.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// Every data-source interface of the app. The template ships the ones
/// Keycloak answers (`docs/keycloak.md`); register your own for the rest (see
/// `docs/connect-your-backend.md`), and the app refuses to start while one is
/// missing (see `ensureRemoteDataSourcesRegistered`). A new module adds its
/// own list here.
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
/// define, or without a Keycloak realm (`Env.oidc`), stops here with a message
/// that says what to pass.
Future<void> configureDependencies() async {
  final gh = GetItHelper(sl, null, NoEnvOrContains(Env.services.name));
  await CorePackageModule().init(gh);
  await SharedPackageModule().init(gh);
  await ClientAuthPackageModule().init(gh);
  await ClientProfilePackageModule().init(gh);
  await ClientPreferencesPackageModule().init(gh);
  await ClientNotificationsPackageModule().init(gh);
  await ClientHomePackageModule().init(gh);
  ensureRemoteDataSourcesRegistered(
    sl,
    remoteDataSources: appRemoteDataSources,
  );
  sl<ApiClientFactory>().registerHeadersProvider(
    sl<AcceptLanguageHeadersProvider>(),
  );
  await ClientAppPackageModule().init(gh);
}
