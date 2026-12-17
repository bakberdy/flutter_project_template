// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart';
import 'package:client_profile/src/features/public_profile/data/datasources/public_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/users/{user_id}` (`users_get_public_profile`): plays the
/// server's rules (BRQ-02 S1, A1, A2, A13): a guest gets 401 and no field,
/// the owner who blocked the viewer and an unknown id get 404
/// `PROFILE_NOT_AVAILABLE`, a deleted account 410 `USER_DELETED`.
class FakePublicProfileRemoteDataSource
    implements PublicProfileRemoteDataSource {
  FakePublicProfileRemoteDataSource(this._server, this._session);

  final FakeProfileServer _server;
  final ClientViewerSession _session;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'public_profile.get';

  @override
  Future<UserPublicProfileResponse> getPublicProfile(String userId) async {
    await FakeCallControl.instance.enter(getOp);
    final path = '/v1/users/$userId';
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final record = _server.publicRecord(userId);
    if (record == null || record.state == FakePublicProfileState.notFound) {
      throw fakeClientApiError(
        path: path,
        statusCode: 404,
        errorCode: 'PROFILE_NOT_AVAILABLE',
      );
    }
    switch (record.state) {
      case FakePublicProfileState.blockedViewer:
        throw fakeClientApiError(
          path: path,
          statusCode: 404,
          errorCode: 'PROFILE_NOT_AVAILABLE',
        );
      case FakePublicProfileState.deleted:
        throw fakeClientApiError(
          path: path,
          statusCode: 410,
          errorCode: 'USER_DELETED',
        );
      case FakePublicProfileState.visible:
      case FakePublicProfileState.notFound:
        return UserPublicProfileResponse.fromJson(_server.publicJson(record));
    }
  }
}
