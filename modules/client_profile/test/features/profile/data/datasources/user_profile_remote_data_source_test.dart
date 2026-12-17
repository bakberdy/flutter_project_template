import 'package:client_profile/src/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  test('sign out posts this_device to /v1/auth/sign-out', () async {
    final apiClient = _MockApiClient();
    when(
      () => apiClient.post<Map<String, dynamic>>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => const ApiResponse<Map<String, dynamic>>(statusCode: 200),
    );

    await UserProfileRemoteDataSourceImpl(apiClient).logOut();

    final captured = verify(
      () => apiClient.post<Map<String, dynamic>>(
        captureAny(),
        data: captureAny(named: 'data'),
        options: captureAny(named: 'options'),
      ),
    ).captured;
    expect(captured[0], '/v1/auth/sign-out');
    expect(captured[1], {'scope': 'this_device'});
    // A sign-out never reports a session end to the app.
    expect(
      (captured[2] as ApiOptions).extra,
      {ApiConstants.silentSessionEndExtra: true},
    );
  });
}

class _MockApiClient extends Mock implements ApiClient {}
