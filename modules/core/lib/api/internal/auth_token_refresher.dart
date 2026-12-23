import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/api/storage/token_storage.dart';
import 'package:core/utils/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:synchronized/synchronized.dart';

/// Rotates the token pair with the app's [SessionRefresher] and keeps the
/// storage consistent.
class AuthTokenRefresher {
  AuthTokenRefresher(
    this._dio,
    this._tokenStorage,
    this._refresher, {
    required this._lock,
    this.onAccountState,
  });

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final SessionRefresher _refresher;

  /// Shared with everything else that replaces the pair.
  final Lock _lock;

  /// Told about the account state a successful refresh reported.
  final void Function(AccountStateReport report)? onAccountState;

  Future<void> refresh() async {
    final state = await _lock.synchronized(_rotate);
    if (state != null) onAccountState?.call(state);
  }

  /// Ends the session the refused [request] was sent in: clears the tokens.
  /// Returns false, and clears nothing, when that session is not the stored
  /// one any more: it was ended before, or a new pair was saved since.
  Future<bool> clear(RequestOptions request) => _lock.synchronized(() async {
    if (await wasRefreshedSince(request)) return false;
    if (request.headers.containsKey(ApiConstants.authorizationHeader) &&
        await _tokenStorage.getAccessToken() == null &&
        !await _tokenStorage.containsRefreshToken()) {
      return false;
    }
    await _tokenStorage.clearTokens();
    return true;
  });

  /// Whether the access token stored now differs from the one [request]
  /// was sent with.
  Future<bool> wasRefreshedSince(RequestOptions request) async {
    final sent = request.headers[ApiConstants.authorizationHeader];
    final current = await _tokenStorage.getAccessToken();
    return current != null && sent != '${ApiConstants.bearerPrefix} $current';
  }

  /// Exchanges the stored refresh token and saves the new pair. Returns the
  /// account state the answer reported.
  Future<AccountStateReport?> _rotate() async {
    final refreshToken = await _tokenStorage.getRefreshToken();
    if (refreshToken == null) {
      throw StateError('No refresh token');
    }

    final session = await _refresher.refresh(
      dio: _dio,
      refreshToken: refreshToken,
    );

    // The refresh token is single use and rotated: the new one is written
    // first, and a failed write clears both instead of keeping the
    // consumed one.
    try {
      await _tokenStorage.saveRefreshToken(session.refreshToken);
      await _tokenStorage.saveAccessToken(session.accessToken);
    } on Object {
      await _tokenStorage.clearTokens();
      rethrow;
    }
    return session.accountState;
  }
}
