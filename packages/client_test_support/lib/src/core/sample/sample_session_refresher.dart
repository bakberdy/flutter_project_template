import 'package:core/api/session/session_refresher.dart';
import 'package:dio/dio.dart';

/// Rotates the sample tokens without a request: the sample sign-in hands out
/// fixed tokens, so there is no server to ask. A backend app registers its
/// own [SessionRefresher] in place of this one.
final class SampleSessionRefresher implements SessionRefresher {
  SampleSessionRefresher();

  @override
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  }) async => const RefreshedSession(
    accessToken: 'sample-access-token',
    refreshToken: 'sample-refresh-token',
  );

  /// The sample tokens name no account, so each stands for one of its own.
  @override
  String? accountOf(String accessToken) => accessToken;
}
