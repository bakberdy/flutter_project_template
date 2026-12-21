// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_profile/src/features/sessions/data/models/device_session_model/device_session_model.dart';
import 'package:client_test_support/src/client_profile/sample/sample_account_state.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// Answers from the sample account: three sessions, the first of this device.
/// Ending the session of this device is allowed; the app then signs out.
class SampleSessionsRemoteDataSource implements SessionsRemoteDataSource {
  SampleSessionsRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleCalls] name.
  static const listOp = 'sessions.list';
  static const revokeOp = 'sessions.revoke';

  final SampleAccountState _account;
  final SampleCalls _behavior;

  @override
  Future<List<DeviceSessionModel>> list() async {
    await _behavior.enter(listOp);
    return List.of(_account.sessions);
  }

  @override
  Future<void> revoke(String sessionId) async {
    await _behavior.enter(revokeOp);
    final known = _account.sessions.any((session) => session.id == sessionId);
    if (!known) {
      throw SampleCalls.backendError(
        statusCode: 404,
        errorCode: 'SESSION_NOT_FOUND',
      );
    }
    _account.sessions = [
      for (final session in _account.sessions)
        if (session.id != sessionId) session,
    ];
  }
}
