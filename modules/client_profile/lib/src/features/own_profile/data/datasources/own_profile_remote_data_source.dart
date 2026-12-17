import 'package:client_profile/src/features/own_profile/data/api/own_profile_api.dart';
import 'package:injectable/injectable.dart';

/// The `users_get_own_profile` operation of the generated `/v1` client.
abstract interface class OwnProfileRemoteDataSource {
  Future<UserOwnProfileResponse> getOwnProfile();
}

@Singleton(as: OwnProfileRemoteDataSource)
class OwnProfileRemoteDataSourceImpl implements OwnProfileRemoteDataSource {
  OwnProfileRemoteDataSourceImpl(this._api);

  final OwnProfileApi _api;

  @override
  Future<UserOwnProfileResponse> getOwnProfile() =>
      _api.users.usersGetOwnProfile();
}
