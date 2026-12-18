import 'package:core/api/session/session_refresher.dart';
import 'package:core/data/sample_data_source.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Rotates the sample tokens without a request: the sample sign-in hands out
/// fixed tokens, so there is no server to ask. A backend app registers its
/// own [SessionRefresher] in place of this one.
@Singleton(as: SessionRefresher)
final class SampleSessionRefresher
    implements SessionRefresher, SampleDataSource {
  SampleSessionRefresher();

  @override
  Future<RefreshedSession> refresh({
    required Dio dio,
    required String refreshToken,
  }) async => const RefreshedSession(
    accessToken: 'sample-access-token',
    refreshToken: 'sample-refresh-token',
  );
}
