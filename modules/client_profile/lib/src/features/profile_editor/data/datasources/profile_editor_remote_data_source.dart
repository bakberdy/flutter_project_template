import 'package:client_profile/src/features/profile_editor/data/api/profile_editor_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_get_own_profile` and `users_update_own_profile` operations of
/// the generated `/v1` client.
abstract interface class ProfileEditorRemoteDataSource {
  Future<UserOwnProfileResponse> getOwnProfile();

  Future<UserOwnProfileResponse> update(UserProfileUpdateRequest request);
}

@Singleton(as: ProfileEditorRemoteDataSource)
class ProfileEditorRemoteDataSourceImpl
    implements ProfileEditorRemoteDataSource {
  ProfileEditorRemoteDataSourceImpl(this._api);

  final ProfileEditorApi _api;

  @override
  Future<UserOwnProfileResponse> getOwnProfile() =>
      _api.users.usersGetOwnProfile();

  @override
  Future<UserOwnProfileResponse> update(UserProfileUpdateRequest request) =>
      _api.users.usersUpdateOwnProfile(body: request);
}
