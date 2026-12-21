import 'dart:ui';

import 'package:client_notifications/src/features/push_token/domain/contracts/device_locale_reader.dart';
import 'package:injectable/injectable.dart';

/// The [DeviceLocaleReader] of the app: the platform's locale.
@LazySingleton(as: DeviceLocaleReader)
class PlatformDeviceLocaleReader implements DeviceLocaleReader {
  @override
  String get languageCode => PlatformDispatcher.instance.locale.languageCode;
}
