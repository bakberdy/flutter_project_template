import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/push_token/data/datasources/push_token_data_source.dart';

/// The interfaces of the data sources of this module. The module ships no
/// implementation of them: the app registers its own, and checks at start
/// that each one is (`ensureRemoteDataSourcesRegistered`). Add a new data
/// source interface here.
const clientNotificationsRemoteDataSources = <Type>[
  NotificationDataSource,
  NotificationSettingsDataSource,
  PushTokenDataSource,
];
