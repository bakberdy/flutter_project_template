// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/profile_editor/data/api/profile_editor_api.dart';
import 'package:client_profile/src/features/profile_editor/data/datasources/profile_editor_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/profile/fake_profile_server.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `users_get_own_profile` and `users_update_own_profile` of the profile
/// editor. Plays the server's rules: the name is 2-40 characters
/// (`INVALID_DISPLAY_NAME`, 422), a name in [notAllowedNames] breaks the
/// community rules (`DISPLAY_NAME_NOT_ALLOWED`, 422). A saved edit is what
/// the own profile loads next.
class FakeProfileEditorRemoteDataSource
    implements ProfileEditorRemoteDataSource {
  FakeProfileEditorRemoteDataSource(this._server, this._session);

  final FakeProfileServer _server;
  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'profile_editor.get';
  static const updateOp = 'profile_editor.update';

  /// Display names the server refuses under the community rules.
  final Set<String> notAllowedNames = {'admin'};

  /// The last request the server accepted.
  UserProfileUpdateRequest? lastUpdate;

  void _requireUser(String path) {
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
  }

  @override
  Future<UserOwnProfileResponse> getOwnProfile() async {
    await FakeCallControl.instance.enter(getOp);
    _requireUser('/v1/users/me/profile');
    return UserOwnProfileResponse.fromJson(_server.ownJson());
  }

  @override
  Future<UserOwnProfileResponse> update(
    UserProfileUpdateRequest request,
  ) async {
    await FakeCallControl.instance.enter(updateOp);
    const path = '/v1/users/me/profile';
    _requireUser(path);
    final name = request.displayName ?? '';
    final length = name.runes.length;
    if (length < 2 || length > 40) {
      throw fakeClientApiError(
        method: 'PATCH',
        path: path,
        statusCode: 422,
        errorCode: 'INVALID_DISPLAY_NAME',
      );
    }
    if (notAllowedNames.contains(name.toLowerCase())) {
      throw fakeClientApiError(
        method: 'PATCH',
        path: path,
        statusCode: 422,
        errorCode: 'DISPLAY_NAME_NOT_ALLOWED',
      );
    }
    _server.own.displayName = name;
    lastUpdate = request;
    return UserOwnProfileResponse.fromJson(_server.ownJson());
  }
}
