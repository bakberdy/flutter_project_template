import 'package:client_profile/src/features/public_profile/data/api/public_profile_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_get_public_profile` operation of the generated `/v1` client.
abstract interface class PublicProfileRemoteDataSource {
  Future<UserPublicProfileResponse> getPublicProfile(String userId);
}

@Singleton(as: PublicProfileRemoteDataSource)
class PublicProfileRemoteDataSourceImpl
    implements PublicProfileRemoteDataSource {
  PublicProfileRemoteDataSourceImpl(this._api);

  final PublicProfileApi _api;

  @override
  Future<UserPublicProfileResponse> getPublicProfile(String userId) =>
      _api.users.usersGetPublicProfile(userId: userId);
}
