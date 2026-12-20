import 'package:core/core.dart';

/// Reads the information about the installed app and the device it runs on.
abstract class DeviceInfoRepository {
  FutureEither<AppDeviceInfo> getDeviceInfo();

  FutureEither<AppInfo> getAppInfo();
}
