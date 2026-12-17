import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';

final thisDevice = DeviceSession(
  id: 's-1',
  platform: 'ios',
  deviceLabel: 'iPhone 17',
  appVersion: '1.4.0',
  lastActiveAt: DateTime.utc(2026, 11, 29, 10),
  isCurrent: true,
);

final tablet = DeviceSession(
  id: 's-2',
  platform: 'android',
  deviceLabel: 'Pixel Tablet',
  appVersion: '1.3.0',
  lastActiveAt: DateTime.utc(2026, 11, 28, 18),
  isCurrent: false,
);

final browser = DeviceSession(
  id: 's-3',
  platform: 'web',
  lastActiveAt: DateTime.utc(2026, 11, 20, 9),
  isCurrent: false,
);
