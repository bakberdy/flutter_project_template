import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/constants/keycloak_config.dart';
import 'package:shared/src/common/data/support/keycloak_discovery_support.dart';
import 'package:shared/src/features/current_user/data/datasources/user_remote_data_source.dart';
import 'package:shared/src/features/current_user/data/models/account_model/account_model.dart';
import 'package:shared/src/features/current_user/data/models/keycloak_user_info_model/keycloak_user_info_model.dart';

/// The current user from the realm's user info endpoint, and signing out of
/// the realm.
@LazySingleton(as: UserRemoteDataSource)
class KeycloakUserRemoteDataSource implements UserRemoteDataSource {
  KeycloakUserRemoteDataSource(
    @Named('protectedApiClient') this._protectedClient,
    @Named('publicApiClient') this._publicClient,
    this._config,
    this._discovery,
    this._tokenStorage,
  );

  final ApiClient _protectedClient;
  final ApiClient _publicClient;
  final KeycloakConfig _config;
  final KeycloakDiscoverySupport _discovery;
  final TokenStorage _tokenStorage;

  @override
  Future<AccountModel> getCurrentUser({ApiCancelToken? cancelToken}) async {
    final server = await _discovery.server();
    final response = await _protectedClient.get<Map<String, dynamic>>(
      server.userinfoEndpoint,
      options: const ApiOptions(
        extra: {ApiConstants.sensitiveRequestExtra: true},
      ),
      cancelToken: cancelToken,
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('The user info is empty.');
    }
    return AccountModel.fromEntity(KeycloakUserInfoModel.fromJson(body));
  }

  /// Ends the session in the realm with the refresh token, so no ID token has
  /// to be kept, and the next sign-in asks for the password again.
  @override
  Future<void> logOut() async {
    if (!await _tokenStorage.containsRefreshToken()) return;
    final server = await _discovery.server();
    // Read last: a renewal may have replaced it while the addresses came.
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) return;
    await _publicClient.post<void>(
      server.endSessionEndpoint,
      data: {'client_id': _config.clientId, 'refresh_token': refreshToken},
      options: const ApiOptions(
        contentType: Headers.formUrlEncodedContentType,
        extra: {ApiConstants.sensitiveRequestExtra: true},
      ),
    );
  }
}
