import 'package:client_profile/src/common/data/models/session_record.dart';
import 'package:client_profile/src/common/data/sample/sample_account_state.dart';
import 'package:client_profile/src/common/data/sample/sample_behavior.dart';
import 'package:client_profile/src/common/data/sample/sample_errors.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Answers from the sample account: three sessions, the first of this device.
/// Ending the session of this device is allowed; the app then signs out.
@Singleton(as: SessionsRemoteDataSource)
class SampleSessionsRemoteDataSource
    implements SessionsRemoteDataSource, SampleDataSource {
  SampleSessionsRemoteDataSource(this._account, this._behavior);

  /// The operations the switches of [SampleBehavior] name.
  static const listOp = 'sessions.list';
  static const revokeOp = 'sessions.revoke';

  final SampleAccountState _account;
  final SampleBehavior _behavior;

  @override
  Future<List<SessionRecord>> list() async {
    await _behavior.enter(listOp);
    return List.of(_account.sessions);
  }

  @override
  Future<void> revoke(String sessionId) async {
    await _behavior.enter(revokeOp);
    final known = _account.sessions.any((session) => session.id == sessionId);
    if (!known) {
      throw sampleServerError(statusCode: 404, errorCode: 'SESSION_NOT_FOUND');
    }
    _account.sessions = [
      for (final session in _account.sessions)
        if (session.id != sessionId) session,
    ];
  }
}
