import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/src/common/config/constants/keycloak_config.dart';
import 'package:shared/src/common/config/di/keycloak_environment.dart';
import 'package:shared/src/common/data/models/keycloak_server_model/keycloak_server_model.dart';
import 'package:shared/src/common/data/models/keycloak_token_model/keycloak_token_model.dart';
import 'package:shared/src/common/data/support/keycloak_discovery_support.dart';

/// Renews the tokens at the token endpoint of the realm (RFC 6749, section 6).
///
/// Registered first in the package: the user repository is built while the
/// package is initialized, and the API client it needs needs this.
@keycloakSignIn
@LazySingleton(as: SessionRefresher, order: -1)
class KeycloakSessionRefresher implements SessionRefresher {
  KeycloakSessionRefresher(this._config, this._discovery);

  final KeycloakConfig _config;
  final KeycloakDiscoverySupport _discovery;

  @override
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  }) async {
    final server = await _server();
    try {
      final response = await dio.post<Map<String, dynamic>>(
        server.tokenEndpoint,
        data: {
          'grant_type': 'refresh_token',
          'client_id': _config.clientId,
          'refresh_token': refreshToken,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          extra: const {ApiConstants.sensitiveRequestExtra: true},
        ),
      );
      final body = response.data;
      if (body == null) {
        throw const FormatException('The token answer is empty.');
      }
      final tokens = KeycloakTokenModel.fromJson(body);
      return RefreshedSession(
        accessToken: tokens.accessToken,
        refreshToken: tokens.refreshToken ?? refreshToken,
      );
    } on DioException catch (e) {
      if (!_isInvalidGrant(e)) rethrow;
      // Keycloak refuses an expired or revoked refresh token with 400
      // `invalid_grant` (RFC 6749, section 5.2); `core` ends a session on 401.
      throw DioException(
        requestOptions: e.requestOptions,
        response: Response<dynamic>(
          requestOptions: e.requestOptions,
          statusCode: 401,
          data: e.response?.data,
        ),
        type: DioExceptionType.badResponse,
      );
    }
  }

  /// Only the token endpoint may end a session: a refused discovery request
  /// must not look like a refused refresh.
  Future<KeycloakServerModel> _server() async {
    try {
      return await _discovery.server();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != 401 && status != 403) rethrow;
      throw DioException(requestOptions: e.requestOptions, error: e);
    }
  }

  bool _isInvalidGrant(DioException error) {
    final response = error.response;
    final body = response?.data;
    return response?.statusCode == 400 &&
        body is Map &&
        body['error'] == 'invalid_grant';
  }
}
