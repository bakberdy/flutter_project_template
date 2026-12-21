// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/common/domain/repositories/push_repository.dart';
import 'package:client_notifications/src/features/notification_center/data/datasources/notification_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/push_token/data/datasources/device_locale_data_source.dart';
import 'package:client_notifications/src/features/push_token/data/datasources/push_token_data_source.dart';
import 'package:client_test_support/src/client_notifications/fake_device_locale_data_source.dart';
import 'package:client_test_support/src/client_notifications/fake_push_repository.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_notification_data_source.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_notification_settings_data_source.dart';
import 'package:client_test_support/src/client_notifications/sample/sample_push_token_data_source.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_notifications/fake_device_locale_data_source.dart';
export 'package:client_test_support/src/client_notifications/fake_push_repository.dart';
export 'package:client_test_support/src/client_notifications/sample/sample_notification_data_source.dart';
export 'package:client_test_support/src/client_notifications/sample/sample_notification_settings_data_source.dart';
export 'package:client_test_support/src/client_notifications/sample/sample_push_token_data_source.dart';

/// Registers the data sources of `client_notifications` and its device side
/// for tests:
/// - the notification center (`SampleNotificationDataSource`);
/// - the notification settings (`SampleNotificationSettingsDataSource`);
/// - the push token (`SamplePushTokenDataSource`);
/// - the OS and the push provider behind the module's `PushRepository`
///   (`FakePushRepository`: permission, token, taps; the plugins are not
///   mocked);
/// - the device language behind `DeviceLocaleDataSource`
///   (`FakeDeviceLocaleDataSource.language`, `en` by default).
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
  final gateway = FakePushRepository();
  final deviceLocale = FakeDeviceLocaleDataSource();
  sl
    ..registerSingleton<SampleNotificationDataSource>(center)
    ..registerSingleton<SampleNotificationSettingsDataSource>(settings)
    ..registerSingleton<SamplePushTokenDataSource>(tokens)
    ..registerSingleton<FakeDeviceLocaleDataSource>(deviceLocale)
    ..registerSingleton<FakePushRepository>(
      gateway,
      dispose: (g) => g.dispose(),
    );
  await registerFake<NotificationDataSource>(sl, center);
  await registerFake<NotificationSettingsDataSource>(sl, settings);
  await registerFake<PushTokenDataSource>(sl, tokens);
  await registerFake<PushRepository>(sl, gateway);
  await registerFake<DeviceLocaleDataSource>(sl, deviceLocale);
}
