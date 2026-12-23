import 'package:core/api/models/account_state_report.dart';
import 'package:dio/dio.dart';

/// The tokens a refresh returned, and what the answer said about the account.
class RefreshedSession {
  const RefreshedSession({
    required this.accessToken,
    required this.refreshToken,
    this.accountState,
  });

  final String accessToken;
  final String refreshToken;

  /// Set when the answer shows the account is restricted.
  final AccountStateReport? accountState;
}

/// Exchanges the refresh token for a new token pair. The call, its path and
/// the shape of its answer belong to the backend, so the app supplies the
/// implementation and registers it in dependency injection.
///
/// Throw the `DioException` of a refused call: a 401 or 403 ends the session,
/// any other failure keeps it. `core` writes the rotated tokens.
abstract interface class SessionRefresher {
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  });

  /// The id of the account [accessToken] belongs to, null when it cannot be
  /// read. Two tokens of one account answer the same id, also when they are of
  /// different sessions. `core` sends a request again with another token only
  /// when both answer the same id, and reports the restriction of a refused
  /// request unless they answer different ids.
  String? accountOf(String accessToken);
}
