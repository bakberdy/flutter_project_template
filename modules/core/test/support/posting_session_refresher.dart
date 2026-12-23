import 'package:core/core.dart';
import 'package:dio/dio.dart';

/// A refresher for a backend that rotates the tokens with one POST: the
/// refresh token goes in the body, the new pair comes back as `accessToken`
/// and `refreshToken`, with the `accountRestriction` of a restricted account.
class PostingSessionRefresher implements SessionRefresher {
  const PostingSessionRefresher({this.accounts = const {}});

  /// The account of each access token; one that is missing cannot be read.
  final Map<String, String> accounts;

  @override
  String? accountOf(String accessToken) => accounts[accessToken];

  @override
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  }) async {
    final response = await dio.post<Map<String, dynamic>>(
      '/session/refresh',
      data: {'refreshToken': refreshToken},
    );
    final data = response.data;
    final access = data?['accessToken'];
    final refresh = data?['refreshToken'];
    if (access is! String || refresh is! String) {
      throw StateError('Missing tokens in the refresh response');
    }
    final restriction = data?['accountRestriction'];
    return RefreshedSession(
      accessToken: access,
      refreshToken: refresh,
      accountState: restriction is Map
          ? AccountRestrictionReport(
              banned: restriction['status'] == 'banned',
              blockedUntil: DateTime.tryParse('${restriction['blockedUntil']}'),
              statusReason: restriction['statusReason'] as String?,
            )
          : null,
    );
  }
}
