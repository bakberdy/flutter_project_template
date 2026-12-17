// The contracts of the data sources live in the modules' src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_center/data/datasources/notification_remote_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_remote_data_source.dart';
import 'package:client_notifications/src/features/push/data/datasources/push_token_remote_data_source.dart';
import 'package:client_notifications/src/features/push/domain/contracts/device_locale_reader.dart';
import 'package:client_notifications/src/features/push/domain/gateways/push_gateway.dart';
import 'package:client_test_support/src/client_notifications/fake_device_locale_reader.dart';
import 'package:client_test_support/src/client_notifications/fake_marketing_consent_store.dart';
import 'package:client_test_support/src/client_notifications/fake_notification_remote_data_source.dart';
import 'package:client_test_support/src/client_notifications/fake_notification_settings_remote_data_source.dart';
import 'package:client_test_support/src/client_notifications/fake_push_gateway.dart';
import 'package:client_test_support/src/client_notifications/fake_push_token_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

export 'package:client_test_support/src/client_notifications/fake_device_locale_reader.dart';
export 'package:client_test_support/src/client_notifications/fake_marketing_consent_store.dart';
export 'package:client_test_support/src/client_notifications/fake_notification_remote_data_source.dart';
export 'package:client_test_support/src/client_notifications/fake_notification_settings_remote_data_source.dart';
export 'package:client_test_support/src/client_notifications/fake_push_gateway.dart';
export 'package:client_test_support/src/client_notifications/fake_push_token_remote_data_source.dart';

/// Registers the fakes of the `client_notifications` data sources and of its
/// device side:
/// - the notification center (`FakeNotificationRemoteDataSource`);
/// - the notification settings (`FakeNotificationSettingsRemoteDataSource`);
/// - the push token (`FakePushTokenRemoteDataSource`);
/// - the OS and the push service behind the module's `PushGateway`
///   (`FakePushGateway`: permission, token, taps; the plugins are not
///   mocked);
/// - the device language behind `DeviceLocaleReader`
///   (`FakeDeviceLocaleReader.language`, `en` by default).
///
/// Each is also registered under its own type, so a test seeds it with
/// `sl<FakeNotificationRemoteDataSource>()` and so on.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start, so
/// register each fake as the implementation of its contract
/// (`await registerFake<Contract>(sl, FakeContract())`):
/// the module then skips its real registration and the real repositories
/// are built on the fake. Do not resolve module classes here; a fake that
/// needs the viewer takes `sl<ClientViewerSession>()`.
///
/// Consent C5 (`MarketingConsentStore`) belongs to `client_preferences`; see
/// [installFakeMarketingConsent] for a notification settings test that needs
/// it.
///
/// Owned by the client_notifications worker: edit only
/// `lib/src/client_notifications/**`.
Future<void> registerClientNotificationsFakes(GetIt sl) async {
  final session = sl<ClientViewerSession>();
  final center = FakeNotificationRemoteDataSource(session);
  final settings = FakeNotificationSettingsRemoteDataSource(session);
  final tokens = FakePushTokenRemoteDataSource(session);
  final gateway = FakePushGateway();
  final deviceLocale = FakeDeviceLocaleReader();
  sl
    ..registerSingleton<FakeNotificationRemoteDataSource>(center)
    ..registerSingleton<FakeNotificationSettingsRemoteDataSource>(settings)
    ..registerSingleton<FakePushTokenRemoteDataSource>(tokens)
    ..registerSingleton<FakeDeviceLocaleReader>(deviceLocale)
    ..registerSingleton<FakePushGateway>(gateway, dispose: (g) => g.dispose());
  await registerFake<NotificationRemoteDataSource>(sl, center);
  await registerFake<NotificationSettingsRemoteDataSource>(sl, settings);
  await registerFake<PushTokenRemoteDataSource>(sl, tokens);
  await registerFake<PushGateway>(sl, gateway);
  await registerFake<DeviceLocaleReader>(sl, deviceLocale);
}

/// Makes consent C5 readable and recordable in the started container: the
/// `MarketingConsentStore` of `client_preferences` has no fake data source
/// yet, so it reads as offline and the notification settings screen offers
/// no checkbox. Call it right after `ClientFakeEnvironment.create` and
/// BEFORE the screen is pumped (the use case that reads the store resolves
/// it when it first runs). Returns the fake to seed and inspect.
///
/// Replace it with the preferences fake when `client_preferences` has one.
Future<FakeMarketingConsentStore> installFakeMarketingConsent(
  GetIt sl, {
  bool granted = false,
  int maxPerWeek = 2,
  bool resetForNewText = false,
}) async {
  final store = FakeMarketingConsentStore(
    sl<ClientViewerSession>(),
    granted: granted,
    maxPerWeek: maxPerWeek,
    resetForNewText: resetForNewText,
  );
  if (sl.isRegistered<MarketingConsentStore>()) {
    await sl.unregister<MarketingConsentStore>();
  }
  sl
    ..registerSingleton<MarketingConsentStore>(store)
    ..registerSingleton<FakeMarketingConsentStore>(store);
  return store;
}
