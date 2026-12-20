import 'package:client_profile/src/features/sessions/data/models/device_session_model/device_session_model.dart';

/// Where the account is signed in.
///
/// Both operations need a signed-in session. A failure is an exception the
/// repository maps with `toFailure`: an `ApiException` for a refused or lost
/// request.
abstract interface class SessionsRemoteDataSource {
  /// Every active session of the account, the one of this device marked with
  /// `isCurrent`. Most accounts have a handful, so one page is enough; the
  /// repository sorts them. Throws when the request fails.
  Future<List<DeviceSessionModel>> list();

  /// Ends the session [sessionId]; that device is signed out. Throws an
  /// `ApiException` carrying the error code `SESSION_NOT_FOUND` when the
  /// session is already gone (the use case treats that as done) and any other
  /// `ApiException` when the request fails.
  Future<void> revoke(String sessionId);
}
