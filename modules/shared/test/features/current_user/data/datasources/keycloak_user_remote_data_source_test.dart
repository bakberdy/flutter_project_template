import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/datasources/keycloak_user_remote_data_source.dart';

import '../../../../support/stub_realm.dart';

void main() {
  late List<RealmRequest> requests;
  late RealmAnswer logout;
  late RealmAnswer? Function() document;
  late _MockTokenStorage storage;
  late KeycloakUserRemoteDataSource source;

  setUp(() async {
    requests = [];
    logout = (status: 204, body: null);
    document = () => null;
    final origin = await startStubRealm(
      requests: requests,
      discovery: () => document(),
      answer: (request) => request.path == '/realms/app/logout'
          ? logout
          : (
              status: 200,
              body: {
                'sub': 'b3f1c0de',
                'name': 'Aru Test',
                'email': 'customer@example.com',
                'phone_number_verified': false,
                'created_at': 1767225600000,
              },
            ),
    );
    storage = _MockTokenStorage();
    when(storage.getAccessToken).thenAnswer((_) async => 'access-1');
    when(storage.getRefreshToken).thenAnswer((_) async => 'refresh-1');
    when(storage.containsRefreshToken).thenAnswer((_) async => true);
    final config = KeycloakConfig(
      issuer: '$origin/realms/app',
      clientId: 'mobile-app',
      bundleId: 'com.example.app',
      isDevelopment: true,
    );
    final discovery = KeycloakDiscoverySupport(config, Dio());
    final factory = ApiClientFactory(
      tokenStorage: storage,
      talker: Talker(settings: TalkerSettings(useConsoleLogs: false)),
      refresher: _NoRefresh(),
      sessionLock: Lock(),
      errors: _NoErrorBody(),
      headersProviders: () => const [],
    );
    final apiConfig = ApiConfig(baseUrl: '$origin/api');
    source = KeycloakUserRemoteDataSource(
      factory.createProtected(config: apiConfig),
      factory.createPublic(config: apiConfig),
      config,
      discovery,
      storage,
    );
  });

  test('loads the user from the user info with the access token', () async {
    final account = await source.getCurrentUser();

    expect(account.id, 'b3f1c0de');
    expect(account.displayName, 'Aru Test');
    expect(account.email, 'customer@example.com');
    expect(account.isVerified, isFalse);
    expect(account.createdAt, DateTime.utc(2026));
    expect(account.status, UserStatus.active);
    final request = requests.last;
    expect(request.path, '/realms/app/userinfo');
    expect(request.authorization, 'Bearer access-1');
  });

  test('ends the session at Keycloak with the refresh token', () async {
    await source.logOut();

    final request = requests.last;
    expect(request.method, 'POST');
    expect(request.path, '/realms/app/logout');
    expect(request.contentType, 'application/x-www-form-urlencoded');
    expect(request.form, {
      'client_id': 'mobile-app',
      'refresh_token': 'refresh-1',
    });
    expect(request.authorization, isNull);
  });

  test(
    'ends the session with the token of a renewal that finished meanwhile',
    () async {
      var token = 'refresh-1';
      when(storage.getRefreshToken).thenAnswer((_) async => token);
      document = () {
        token = 'refresh-2';
        return null;
      };

      await source.logOut();

      expect(requests.last.form['refresh_token'], 'refresh-2');
    },
  );

  test('asks nothing without a refresh token', () async {
    when(storage.containsRefreshToken).thenAnswer((_) async => false);

    await source.logOut();

    expect(requests, isEmpty);
  });

  test('a refused log-out is reported', () async {
    logout = (status: 500, body: null);

    await expectLater(source.logOut(), throwsA(isA<ApiException>()));
  });
}

class _MockTokenStorage extends Mock implements TokenStorage {}

final class _NoRefresh extends Fake implements SessionRefresher {}

/// A backend whose error answers carry nothing to read.
final class _NoErrorBody extends Fake implements ApiErrorInterpreter {
  @override
  Failure? failureOf(
    ApiResponse<dynamic> response, {
    required String source,
  }) => null;

  @override
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response) => null;

  @override
  bool isServiceUnavailable(ApiResponse<dynamic> response) => false;
}
