import 'package:equatable/equatable.dart';

/// The platform of a device an account is signed in on.
enum SessionPlatform { ios, android, other }

/// One signed-in device as the data source reports it.
class SessionRecord extends Equatable {
  const SessionRecord({
    required this.id,
    required this.platform,
    required this.lastActiveAt,
    required this.isCurrent,
    this.deviceLabel,
    this.appVersion,
  });

  final String id;
  final SessionPlatform platform;
  final String? deviceLabel;
  final String? appVersion;
  final DateTime lastActiveAt;

  /// True for the session of this device.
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
