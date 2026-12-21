// The contract lives in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/push_token/domain/contracts/device_locale_reader.dart';

/// The device language behind the module's `DeviceLocaleReader`: a widget
/// test cannot set the platform locale, so the test sets [language] (`en` by
/// default).
class FakeDeviceLocaleReader implements DeviceLocaleReader {
  /// The language code the device reports.
  String language = 'en';

  @override
  String get languageCode => language;
}
