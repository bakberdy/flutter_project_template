import 'package:client_notifications/src/common/config/di/client_notifications_di.module.dart';
import 'package:client_notifications/src/common/data/datasources/push_token_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

@InjectableInit.microPackage(
  ignoreUnregisteredTypes: [
    NotificationDataSource,
    NotificationSettingsDataSource,
    PushTokenDataSource,
  ],
)
Future<void> configureClientNotificationsDependencies() async =>
    ClientNotificationsPackageModule().init(GetItHelper(GetIt.instance));
