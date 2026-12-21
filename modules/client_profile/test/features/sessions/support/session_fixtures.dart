import 'package:client_profile/src/features/sessions/data/models/device_session_model/device_session_model.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:core/core.dart' show sl;

final thisDevice = DeviceSession(
  id: 's-1',
  platform: DevicePlatform.ios,
  deviceLabel: 'iPhone 17',
  appVersion: '1.4.0',
  lastActiveAt: DateTime.utc(2026, 11, 29, 10),
  isCurrent: true,
);

final tablet = DeviceSession(
  id: 's-2',
  platform: DevicePlatform.android,
  deviceLabel: 'Pixel Tablet',
  appVersion: '1.3.0',
  lastActiveAt: DateTime.utc(2026, 11, 28, 18),
  isCurrent: false,
);

final browser = DeviceSession(
  id: 's-3',
  platform: DevicePlatform.other,
  lastActiveAt: DateTime.utc(2026, 11, 20, 9),
  isCurrent: false,
);

/// A session record of the sample account.
DeviceSessionModel sessionRecord({
  required String id,
  bool current = false,
  String? label,
  String? appVersion,
  DevicePlatform platform = DevicePlatform.android,
  DateTime? lastActiveAt,
}) => DeviceSessionModel(
  id: id,
  platform: platform,
  deviceLabel: label,
  appVersion: appVersion,
  lastActiveAt: lastActiveAt ?? DateTime.now(),
  isCurrent: current,
);

/// Replaces the sessions of the sample account.
void seedSessions(List<DeviceSessionModel> sessions) {
  sl<SampleAccountState>().sessions = sessions;
}
