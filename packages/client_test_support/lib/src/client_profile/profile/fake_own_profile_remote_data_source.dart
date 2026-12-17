// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:client_profile/src/features/own_profile/data/datasources/own_profile_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/users/me/profile` (`users_get_own_profile`) of the own profile
/// screen, answering from the [FakeProfileServer].
class FakeOwnProfileRemoteDataSource implements OwnProfileRemoteDataSource {
  FakeOwnProfileRemoteDataSource(this._server, this._session);

  final FakeProfileServer _server;
  final ClientViewerSession _session;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'own_profile.get';

  @override
  Future<UserOwnProfileResponse> getOwnProfile() async {
    await FakeCallControl.instance.enter(getOp);
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/users/me/profile',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    return UserOwnProfileResponse.fromJson(_server.ownJson());
  }
}
