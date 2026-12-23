import 'package:core/api/models/account_state_report.dart';
import 'package:core/api/session/session_refresher.dart';
import 'package:core/api/storage/token_storage.dart';
import 'package:core/utils/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:synchronized/synchronized.dart';

/// The access token to send a refused request again with. One that was not
/// `renewed` for it was only read from the storage and can have expired.
typedef RetryToken = ({String accessToken, bool renewed});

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

  /// The access token to send the refused [request] again with: the stored one
  /// when another operation replaced it since, otherwise that of a renewal.
  /// Null when it belongs to another account than the request, or when that
  /// cannot be told. That includes a request that went out without a token
  /// while one is stored now.
  ///
  /// The caller sends this token and does not read the storage again: the
  /// check holds for this token only.
  Future<RetryToken?> accessTokenFor(RequestOptions request) async {
    final (token, state) = await _lock.synchronized(() async {
      final stored = await _tokenStorage.getAccessToken();
      if (stored != null && !_wasSentWith(request, stored)) {
        final isOwn = _isOfSameAccount(request, stored);
        return (isOwn ? (accessToken: stored, renewed: false) : null, null);
      }
      final session = await _rotate();
      // Without a stored access token nothing says yet whose session it is.
      final isOwn =
          stored != null ||
          _sentToken(request) == null ||
          _isOfSameAccount(request, session.accessToken);
      return (
        isOwn ? (accessToken: session.accessToken, renewed: true) : null,
        session.accountState,
      );
    });
    if (state != null) onAccountState?.call(state);
    return token;
  }

  /// Ends the session the refused [request] was sent in: clears the tokens.
  /// Returns false, and clears nothing, when that session is not the stored
  /// one any more: it was ended before, or a new pair was saved since.
  Future<bool> clear(RequestOptions request) => _lock.synchronized(() async {
    final stored = await _tokenStorage.getAccessToken();
    if (stored != null && !_wasSentWith(request, stored)) return false;
    if (_sentToken(request) != null &&
        stored == null &&
        !await _tokenStorage.containsRefreshToken()) {
      return false;
    }
    await _tokenStorage.clearTokens();
    return true;
  });

  /// Whether the stored access token is of another account than the one
  /// [request] was sent with. False when that cannot be told: one of the two
  /// accounts cannot be read, or the storage fails.
  Future<bool> isOfAnotherAccount(RequestOptions request) async {
    try {
      final sent = _accountOf(_sentToken(request));
      final stored = _accountOf(await _tokenStorage.getAccessToken());
      return sent != null && stored != null && sent != stored;
    } on Object {
      return false;
    }
  }

  static bool _wasSentWith(RequestOptions request, String accessToken) =>
      _sentToken(request) == accessToken;

  /// The access token [request] was sent with, null for a guest's request.
  static String? _sentToken(RequestOptions request) {
    const prefix = '${ApiConstants.bearerPrefix} ';
    final sent = request.headers[ApiConstants.authorizationHeader];
    return sent is String && sent.startsWith(prefix)
        ? sent.substring(prefix.length)
        : null;
  }

  bool _isOfSameAccount(RequestOptions request, String accessToken) {
    final sent = _accountOf(_sentToken(request));
    return sent != null && sent == _accountOf(accessToken);
  }

  String? _accountOf(String? accessToken) =>
      accessToken == null ? null : _refresher.accountOf(accessToken);

  /// Exchanges the stored refresh token and saves the new pair.
  Future<RefreshedSession> _rotate() async {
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
    return session;
  }
}
