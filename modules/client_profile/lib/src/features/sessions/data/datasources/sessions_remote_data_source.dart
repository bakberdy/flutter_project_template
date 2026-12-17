import 'package:client_profile/src/features/sessions/data/api/sessions_api.dart';
import 'package:injectable/injectable.dart';

/// The sessions operations of the generated `/v1` client.
abstract interface class SessionsRemoteDataSource {
  Future<AuthSessionPageResponse> list();

  Future<void> revoke(String sessionId);
}

@Singleton(as: SessionsRemoteDataSource)
class SessionsRemoteDataSourceImpl implements SessionsRemoteDataSource {
  SessionsRemoteDataSourceImpl(this._api);

  /// Most people have a handful of devices; one page of this size holds them.
  static const pageSize = 100;

  final SessionsApi _api;

  @override
  Future<AuthSessionPageResponse> list() =>
      _api.auth.authListSessions(pageNumber: 1, limit: pageSize);

  @override
  Future<void> revoke(String sessionId) async {
    await _api.auth.authRevokeSession(sessionId: sessionId);
  }
}
