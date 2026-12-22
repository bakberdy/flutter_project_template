import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/session/session_lock.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/api/storage/token_storage.dart';
import 'package:dio/dio.dart';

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
  final SessionLock _lock;

  /// Told about the account state a successful refresh reported.
  final Future<void> Function(AccountStateReport report)? onAccountState;

  Future<void> refresh() async {
    final state = await _lock.run(_rotate);
    if (state != null) {
      try {
        await onAccountState?.call(state);
      } on Object {
        // A failing listener must not fail a refresh that succeeded.
      }
    }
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
