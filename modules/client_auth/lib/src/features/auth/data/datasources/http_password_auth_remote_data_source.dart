import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/features/auth/data/datasources/password_auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:core/core.dart';

/// [PasswordAuthRemoteDataSource] over HTTP, with the public client of `core`
/// (no session is needed to sign in). The contract is the one of
/// <https://dummyjson.com/docs/auth>:
///
/// ```text
/// POST /auth/login
/// {"username": "emilys", "password": "emilyspass", "expiresInMins": 30}
/// ```
///
/// answered with
///
/// ```json
/// {"accessToken": "...", "refreshToken": "...", "id": 1, "username": "emilys"}
/// ```
///
/// A refused request (a wrong username or password is a 400) throws an
/// [ApiException]; the app's `ApiErrorInterpreter` words it. An answer that
/// cannot be read throws a [FormatException].
class HttpPasswordAuthRemoteDataSource implements PasswordAuthRemoteDataSource {
  HttpPasswordAuthRemoteDataSource(
    this._client, {
    this.path = '/auth/login',
    this.accessTokenLifetime = const Duration(minutes: 30),
  });

  /// A client that needs no session (the public client of `core`).
  final ApiClient _client;

  /// The path of the sign-in on the server.
  final String path;

  /// How long the server keeps the access token valid.
  final Duration accessTokenLifetime;

  @override
  Future<SignedInResult> signIn({
    required String username,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      path,
      data: {
        'username': username,
        'password': password,
        'expiresInMins': accessTokenLifetime.inMinutes,
      },
    );
    final body = response.data;
    if (body == null) {
      throw const FormatException('The sign-in answer has no body.');
    }
    return fromJson(body);
  }

  /// Reads the JSON of the contract above.
  static SignedInResult fromJson(Map<String, dynamic> json) {
    final accessToken = json['accessToken'];
    final refreshToken = json['refreshToken'];
    final id = json['id'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty ||
        (id is! int && id is! String)) {
      throw const FormatException('The sign-in answer cannot be read.');
    }
    return SignedInResult(
      userId: '$id',
      tokens: SessionTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      ),
    );
  }
}
