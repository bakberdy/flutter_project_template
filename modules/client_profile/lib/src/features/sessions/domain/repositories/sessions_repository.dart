import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The signed-in devices of the user.
abstract interface class SessionsRepository {
  /// The active sessions, the current one marked.
  FutureEither<List<DeviceSession>> list();

  /// Revokes one session; that device is signed out.
  FutureEither<Unit> revoke(String sessionId);
}
