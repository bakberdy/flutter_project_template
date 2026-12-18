// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/sample_notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/sample_notification_settings_data_source.dart';
import 'package:client_notifications/src/features/push/data/datasources/push_token_data_source.dart';
import 'package:client_notifications/src/features/push/data/datasources/sample_push_token_data_source.dart';
import 'package:client_notifications/src/features/push/domain/contracts/device_locale_reader.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_test_support/src/client_notifications/fake_device_locale_reader.dart';
import 'package:client_test_support/src/client_notifications/fake_push_gateway.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_notifications/src/features/notification_center/data/datasources/sample_notification_data_source.dart';
export 'package:client_notifications/src/features/notification_settings/data/datasources/sample_notification_settings_data_source.dart';
export 'package:client_notifications/src/features/push/data/datasources/sample_push_token_data_source.dart';
export 'package:client_test_support/src/client_notifications/fake_device_locale_reader.dart';
export 'package:client_test_support/src/client_notifications/fake_push_gateway.dart';

/// Registers the data sources of `client_notifications` and its device side
/// for tests:
/// - the notification center (`SampleNotificationDataSource`);
/// - the notification settings (`SampleNotificationSettingsDataSource`);
/// - the push token (`SamplePushTokenDataSource`);
/// - the OS and the push provider behind the module's `PushGateway`
///   (`FakePushGateway`: permission, token, taps; the plugins are not
///   mocked);
/// - the device language behind `DeviceLocaleReader`
///   (`FakeDeviceLocaleReader.language`, `en` by default).
///
/// Each is also registered under its own type, so a test seeds it with
/// `sl<SampleNotificationDataSource>()` and so on, and delays, holds or fails
/// its calls through `calls`.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so each
/// instance is registered as the implementation of its contract
/// (`await registerFake<Contract>(sl, instance)`): the module then skips its
/// own registration. Do not resolve module classes here.
Future<void> registerClientNotificationsFakes(GetIt sl) async {
  final center = SampleNotificationDataSource();
  final settings = SampleNotificationSettingsDataSource();
  final tokens = SamplePushTokenDataSource();
  final gateway = FakePushGateway();
  final deviceLocale = FakeDeviceLocaleReader();
  sl
    ..registerSingleton<SampleNotificationDataSource>(center)
    ..registerSingleton<SampleNotificationSettingsDataSource>(settings)
    ..registerSingleton<SamplePushTokenDataSource>(tokens)
    ..registerSingleton<FakeDeviceLocaleReader>(deviceLocale)
    ..registerSingleton<FakePushGateway>(gateway, dispose: (g) => g.dispose());
  await registerFake<NotificationDataSource>(sl, center);
  await registerFake<NotificationSettingsDataSource>(sl, settings);
  await registerFake<PushTokenDataSource>(sl, tokens);
  await registerFake<PushGateway>(sl, gateway);
  await registerFake<DeviceLocaleReader>(sl, deviceLocale);
}
