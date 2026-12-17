// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_attendance/src/common/data/datasources/attendance_remote_data_source.dart';
import 'package:client_test_support/src/client_attendance/fake_attendance_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_aware_get_it_helper.dart';
import 'package:get_it/get_it.dart';

export 'package:client_test_support/src/client_attendance/fake_app_settings.dart';
export 'package:client_test_support/src/client_attendance/fake_attendance_event.dart';
export 'package:client_test_support/src/client_attendance/fake_attendance_remote_data_source.dart';
export 'package:client_test_support/src/client_attendance/fake_scanner_camera.dart';
export 'package:client_test_support/src/client_attendance/fake_screen_brightness.dart';

/// Registers the fake of the `client_attendance` data source (the six
/// `attendances_*` operations) under the contract and under its own type for
/// seeding (`sl<FakeAttendanceRemoteDataSource>().seedEvent(...)`).
///
/// The plugins of the module (camera, brightness, app settings) are faked at
/// their channels by `FakeScannerCamera`, `FakeScreenBrightness` and
/// `FakeAppSettings`; a test installs the ones it needs.
///
/// Called by `ClientFakeEnvironment.create` BEFORE the modules start. Owned
/// by the client_attendance worker: edit only `lib/src/client_attendance/**`.
Future<void> registerClientAttendanceFakes(GetIt sl) async {
  final fake = FakeAttendanceRemoteDataSource(sl<ClientViewerSession>());
  sl.registerSingleton<FakeAttendanceRemoteDataSource>(fake);
  await registerFake<AttendanceRemoteDataSource>(sl, fake);
}
