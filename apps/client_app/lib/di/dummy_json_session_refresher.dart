import 'package:core/core.dart';
import 'package:dio/dio.dart';

/// Renews the tokens with `POST /auth/refresh` of the DummyJSON server, which
/// answers a new pair:
///
/// ```json
/// {"accessToken": "...", "refreshToken": "..."}
/// ```
///
/// A refused call throws its `DioException`, which `core` reads: a 401 or 403
/// ends the session, any other failure keeps it. An answer without both
/// tokens is a [FormatException].
final class DummyJsonSessionRefresher implements SessionRefresher {
  const DummyJsonSessionRefresher({this.expiresInMinutes = 30});

  /// How long the new access token lives.
  final int expiresInMinutes;

  @override
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {'refreshToken': refreshToken, 'expiresInMins': expiresInMinutes},
    );
    final body = response.data;
    final access = body?['accessToken'];
    final refresh = body?['refreshToken'];
    if (access is! String || refresh is! String) {
      throw const FormatException('The refresh answer has no tokens.');
    }
    return RefreshedSession(accessToken: access, refreshToken: refresh);
  }
}
