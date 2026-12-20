import 'package:client_app/di/di.config.dart';
import 'package:client_app/di/sample_session.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/di/use_dummy_json.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Every data-source interface the template ships with a sample behind it.
/// A production build refuses to start while one of them still answers from
/// a `SampleDataSource` (see `ensureNoSampleDataInProduction`). A new module
/// adds its own list here.
const appRemoteDataSources = <Type>[
  ...coreRemoteDataSources,
  ...clientAuthRemoteDataSources,
  ...clientProfileRemoteDataSources,
  ...clientPreferencesRemoteDataSources,
  ...clientNotificationsRemoteDataSources,
];

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CorePackageModule),
    ExternalModule(ClientAuthPackageModule),
    ExternalModule(ClientProfilePackageModule),
    ExternalModule(ClientPreferencesPackageModule),
    ExternalModule(ClientNotificationsPackageModule),
  ],
)
Future<void> configureDependencies() async {
  await sl.init();
  if (hasBackend) await useDummyJson(sl);
  sl<ApiClientFactory>().registerHeadersProvider(
    sl<AcceptLanguageHeadersProvider>(),
  );
  registerSessionObjects(sl);
  await restoreSampleSession(sl);
  ensureNoSampleDataInProduction(
    sl,
    remoteDataSources: appRemoteDataSources,
    isProduction: Env.isProduction,
    allowSampleData: Env.allowSampleData,
  );
}
