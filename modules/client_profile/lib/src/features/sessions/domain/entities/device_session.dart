import 'package:equatable/equatable.dart';

/// The platform of a device the user is signed in on.
enum DevicePlatform { ios, android, other }

/// Where the user is signed in: the platform, an optional device label, the
/// app version and the last activity. No install or device identifier is
/// returned or stored.
class DeviceSession extends Equatable {
  const DeviceSession({
    required this.id,
    required this.platform,
    required this.lastActiveAt,
    required this.isCurrent,
    this.deviceLabel,
    this.appVersion,
  });

  final String id;

  final DevicePlatform platform;
  final String? deviceLabel;
  final String? appVersion;
  final DateTime lastActiveAt;

  /// This device: "This device" in the list.
  final bool isCurrent;

  @override
  List<Object?> get props => [
    id,
    platform,
    deviceLabel,
    appVersion,
    lastActiveAt,
    isCurrent,
  ];
}
