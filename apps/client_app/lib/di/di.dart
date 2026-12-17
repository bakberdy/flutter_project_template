import 'package:client_app/di/di.config.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart'
    show ApiClientFactory, ClientHeadersProvider, sl;
import 'package:core/di/injection.module.dart';
import 'package:injectable/injectable.dart';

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
  sl<ApiClientFactory>()
    ..registerHeadersProvider(sl<AcceptLanguageHeadersProvider>())
    // X-Client-Instance, X-Client-Platform, X-App-Version (Story 101.2, D3).
    ..registerHeadersProvider(sl<ClientHeadersProvider>());
  registerSessionObjects(sl);
}
