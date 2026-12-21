import 'dart:ui';

import 'package:client_notifications/src/features/push_token/data/datasources/device_locale_data_source.dart';
import 'package:injectable/injectable.dart';

/// The [DeviceLocaleDataSource] of the app: the platform's locale.
@LazySingleton(as: DeviceLocaleDataSource)
class PlatformDeviceLocaleDataSource implements DeviceLocaleDataSource {
  @override
  String get languageCode => PlatformDispatcher.instance.locale.languageCode;
}
