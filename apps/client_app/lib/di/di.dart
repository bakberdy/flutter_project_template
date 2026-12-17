import 'package:client_app/di/di.config.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_attendance/client_attendance.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_events/client_events.dart';
import 'package:client_feed/client_feed.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_plans/client_plans.dart';
import 'package:client_preferences/client_preferences.dart';
import 'package:client_profile/client_profile.dart';
import 'package:client_safety/client_safety.dart';
import 'package:core/core.dart'
    show ApiClientFactory, ClientHeadersProvider, sl;
import 'package:core/di/injection.module.dart';
import 'package:injectable/injectable.dart';

@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(CorePackageModule),
    ExternalModule(ClientAuthPackageModule),
    ExternalModule(ClientChatsPackageModule),
    ExternalModule(ClientAttendancePackageModule),
    ExternalModule(ClientEventsPackageModule),
    ExternalModule(ClientProfilePackageModule),
    ExternalModule(ClientPreferencesPackageModule),
    ExternalModule(ClientFeedPackageModule),
    ExternalModule(ClientNotificationsPackageModule),
    ExternalModule(ClientPlansPackageModule),
    ExternalModule(ClientSafetyPackageModule),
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
