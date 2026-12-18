import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/push/data/datasources/push_token_data_source.dart';

/// The interfaces of the data sources of this module, for
/// `ensureNoSampleDataInProduction`: the app passes the lists of every module,
/// and a production build refuses to start while one of these is still a
/// `SampleDataSource`. Add a new data source interface here.
const clientNotificationsRemoteDataSources = <Type>[
  NotificationDataSource,
  NotificationSettingsDataSource,
  PushTokenDataSource,
];
