import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:equatable/equatable.dart';

/// Where the user is signed in, the most recently active first.
class SessionList extends Equatable {
  const SessionList([this.all = const []]);

  final List<DeviceSession> all;

  bool get isEmpty => all.isEmpty;

  /// This device's session.
  List<DeviceSession> get current => [
    for (final session in all)
      if (session.isCurrent) session,
  ];

  /// The other devices; none means the empty state.
  List<DeviceSession> get others => [
    for (final session in all)
      if (!session.isCurrent) session,
  ];

  /// "Sign out all other devices" has something to do.
  bool get canRevokeOthers => others.isNotEmpty;

  /// Whether [sessionId] is this device's session.
  bool isCurrent(String sessionId) =>
      all.any((session) => session.id == sessionId && session.isCurrent);

  /// The list without the session [sessionId].
  SessionList without(String sessionId) => SessionList([
    for (final session in all)
      if (session.id != sessionId) session,
  ]);

  @override
  List<Object?> get props => [all];
}
