import 'package:dio/dio.dart';
import 'package:shared/src/common/config/constants/keycloak_config.dart';
import 'package:shared/src/common/data/models/keycloak_server_model/keycloak_server_model.dart';

/// Reads the addresses of the realm from its discovery document and keeps them
/// for the life of the app, so no server path is written in the app.
class KeycloakDiscoverySupport {
  KeycloakDiscoverySupport(this._config, this._dio);

  final KeycloakConfig _config;

  /// A client of its own: the client of `core` needs the session refresher,
  /// which needs these addresses.
  final Dio _dio;

  KeycloakServerModel? _server;

  /// The addresses of the realm. Throws the [DioException] of a failed
  /// request and a [FormatException] for a document of another issuer.
  Future<KeycloakServerModel> server() async => _server ??= await _load();

  Future<KeycloakServerModel> _load() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_config.issuer}/.well-known/openid-configuration',
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('The discovery document is empty.');
    }
    final server = KeycloakServerModel.fromJson(body);
    if (server.issuer != _config.issuer) {
      throw FormatException(
        'The discovery document names the issuer "${server.issuer}", not '
        '"${_config.issuer}". Check OIDC_ISSUER and the hostname setting of '
        'the server.',
      );
    }
    return server;
  }
}
