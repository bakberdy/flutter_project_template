import 'package:client_app/di/di.config.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_auth/client_auth.dart';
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
const appRemoteDataSources = <Type>[
  ...coreRemoteDataSources,
  ...sharedRemoteDataSources,
  ...clientAuthRemoteDataSources,
  ...clientProfileRemoteDataSources,
  ...clientPreferencesRemoteDataSources,
  ...clientNotificationsRemoteDataSources,
];

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CorePackageModule),
    ExternalModule(SharedPackageModule),
    ExternalModule(ClientAuthPackageModule),
    ExternalModule(ClientProfilePackageModule),
    ExternalModule(ClientPreferencesPackageModule),
    ExternalModule(ClientNotificationsPackageModule),
  ],
)
/// Builds the dependency injection for the services of this build
/// (`Env.services`): a `gms` build gets the implementations that need Google
/// services, a `no-gms` build their stand-ins. A build without the `SERVICES`
/// define stops here with a message that says what to pass.
Future<void> configureDependencies() async {
  await sl.init(environment: Env.services.name);
  ensureRemoteDataSourcesRegistered(
    sl,
    remoteDataSources: appRemoteDataSources,
  );
  sl<ApiClientFactory>().registerHeadersProvider(
    sl<AcceptLanguageHeadersProvider>(),
  );
  registerSessionObjects(sl);
}
