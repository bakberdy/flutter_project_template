// The contract of the service lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/location/data/services/location_platform.dart';
import 'package:client_feed/src/common/location/domain/entities/device_location_permission.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The device's location plugins (`geolocator`, `app_settings`) at the
/// module's `LocationPlatform` contract (BRQ-03 S6, BRQ-01 S7): the plugins
/// are not mocked in the fake environment, this plays them.
///
/// The OS permission is [permissionNow]; the system dialog ([request])
/// answers with [dialogAnswer], which becomes the permission afterwards.
class FakeLocationPlatform implements LocationPlatform {
  /// The operations a test counts or holds with `FakeCallControl`.
  static const permissionOp = 'location.permission';
  static const requestOp = 'location.request';
  static const readOp = 'location.read';
  static const openSettingsOp = 'location.open_settings';

  /// What the OS says now.
  DeviceLocationPermission permissionNow = DeviceLocationPermission.askable;

  /// What the system dialog answers when it is shown.
  DeviceLocationPermission dialogAnswer = DeviceLocationPermission.granted;

  /// The position a reading returns.
  ({double latitude, double longitude}) position = (
    latitude: 43.2381,
    longitude: 76.9455,
  );

  /// A reading that fails (times out).
  bool readFails = false;

  @override
  Future<DeviceLocationPermission> permission() async {
    await FakeCallControl.instance.enter(permissionOp);
    return permissionNow;
  }

  @override
  Future<DeviceLocationPermission> request() async {
    await FakeCallControl.instance.enter(requestOp);
    return permissionNow = dialogAnswer;
  }

  @override
  Future<({double latitude, double longitude})> read({
    required Duration timeout,
  }) async {
    await FakeCallControl.instance.enter(readOp);
    if (readFails) throw StateError('no position');
    return position;
  }

  @override
  Future<void> openSettings() async {
    await FakeCallControl.instance.enter(openSettingsOp);
  }
}
