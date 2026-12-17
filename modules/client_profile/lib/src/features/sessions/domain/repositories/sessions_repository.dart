import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The signed-in devices of the user (`auth_list_sessions`,
/// `auth_revoke_session`).
abstract interface class SessionsRepository {
  /// The active sessions, the current one marked.
  FutureEither<List<DeviceSession>> list();

  /// Revokes one session; that device is signed out (BRQ-01 A19).
  FutureEither<Unit> revoke(String sessionId);
}
