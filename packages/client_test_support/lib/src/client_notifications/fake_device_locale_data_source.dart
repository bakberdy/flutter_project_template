// The contract lives in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/push_token/data/datasources/device_locale_data_source.dart';

/// The device language behind the module's `DeviceLocaleDataSource`: a widget
/// test cannot set the platform locale, so the test sets [language] (`en` by
/// default).
class FakeDeviceLocaleDataSource implements DeviceLocaleDataSource {
  /// The language code the device reports.
  String language = 'en';

  @override
  String get languageCode => language;
}
