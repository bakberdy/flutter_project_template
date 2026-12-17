import 'package:core/core.dart';

/// The device description the sign-in and registration requests carry for
/// the sessions list (`device.platform`, `device.device_label`), in place of
/// the `device_info_plus` and `package_info_plus` plugins, which answer
/// nothing in a widget test and would fail the request before it is sent.
class FakeDeviceInfoService implements DeviceInfoService {
  /// The model the label shows.
  String model = 'Test phone';

  @override
  Future<AppDeviceInfo> getDeviceInfo() async => AppDeviceInfo(
    deviceId: 'test-device',
    os: 'android',
    osVersion: '15',
    model: model,
    appInfo: await getAppInfo(),
  );

  @override
  Future<AppInfo> getAppInfo() async => const AppInfo(
    appName: 'Example App',
    packageName: 'example.app',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
    installerStore: null,
  );
}
