// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:client_profile/src/features/profile/data/models/current_user_response_model.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// `GET /v1/users/me` and sign-out (`UserProfileRemoteDataSource` of
/// `client_profile`), answering for the viewer of the environment. This is
/// how the real `UserBloc`, `GetCurrentUserUseCase` and every screen that
/// reads the current user learn who the viewer is.
///
/// The real repository checks the token storage first (a refresh token means
/// a session), so a guest never reaches [getCurrentUser]; if it does anyway
/// (a test cleared the viewer but kept the tokens), it answers 401
/// `UNAUTHORIZED` like the server.
///
/// It lives under `client_auth` because the viewer is the concern of the
/// environment, although the contract belongs to `client_profile`.
class FakeUserProfileRemoteDataSource implements UserProfileRemoteDataSource {
  FakeUserProfileRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getCurrentUserOp = 'users.get_current_user';
  static const signOutOp = 'users.sign_out';

  @override
  Future<CurrentUserResponseModel> getCurrentUser({
    ApiCancelToken? cancelToken,
  }) async {
    await FakeCallControl.instance.enter(getCurrentUserOp);
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/users/me',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    return CurrentUserResponseModel(
      userId: viewer.userId ?? 'user-1',
      status: switch (viewer.status) {
        ClientAccountStatus.active => 'active',
        ClientAccountStatus.suspended => 'suspended',
        ClientAccountStatus.banned => 'banned',
        ClientAccountStatus.deletionPending => 'deletion_requested',
        ClientAccountStatus.deleted => 'deleted',
      },
      phoneVerified: viewer.phoneVerified,
      createdAt: DateTime.utc(2026, 1, 15),
    );
  }

  @override
  Future<void> logOut() async {
    await FakeCallControl.instance.enter(signOutOp);
    // The repository clears the tokens; the viewer is a guest from now on.
    _session.viewer = ClientViewer.guest;
  }
}
