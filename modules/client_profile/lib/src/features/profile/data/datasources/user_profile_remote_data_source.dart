import 'package:client_profile/src/common/config/constants/client_profile_api_endpoints.dart';
import 'package:client_profile/src/features/profile/data/models/current_user_response_model.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

abstract class UserProfileRemoteDataSource {
  Future<CurrentUserResponseModel> getCurrentUser({
    ApiCancelToken? cancelToken,
  });

  Future<void> logOut();
}

@Singleton(as: UserProfileRemoteDataSource)
class UserProfileRemoteDataSourceImpl implements UserProfileRemoteDataSource {
  UserProfileRemoteDataSourceImpl(@Named('protectedApiClient') this._apiClient);
  final ApiClient _apiClient;

  @override
  Future<CurrentUserResponseModel> getCurrentUser({
    ApiCancelToken? cancelToken,
  }) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      ClientProfileApiEndpoints.currentUser,
      cancelToken: cancelToken,
    );
    return CurrentUserResponseModel.fromJson(_requireData(response.data));
  }

  @override
  Future<void> logOut() async {
    // `AuthSignOutRequest`: this device only. The request does not report a
    // session end to the app: the user is leaving anyway.
    await _apiClient.post<Map<String, dynamic>>(
      ClientProfileApiEndpoints.signOut,
      data: const {'scope': 'this_device'},
      options: const ApiOptions(
        extra: {ApiConstants.silentSessionEndExtra: true},
      ),
    );
  }

  Map<String, dynamic> _requireData(Map<String, dynamic>? data) =>
      data ?? (throw const FormatException('Missing user response data'));
}
