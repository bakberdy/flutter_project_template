import 'dart:convert';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/common/data/datasources/keycloak_session_refresher.dart';

import '../../../support/stub_realm.dart';

void main() {
  late List<RealmRequest> requests;
  late RealmAnswer? document;
  late RealmAnswer token;
  late RealmAnswer Function(RealmRequest request) api;
  late String origin;
  late KeycloakSessionRefresher refresher;
  late Dio dio;

  setUp(() async {
    requests = [];
    document = null;
    token = (
      status: 200,
      body: {'access_token': 'access-2', 'refresh_token': 'refresh-2'},
    );
    api = (_) => (status: 404, body: null);
    origin = await startStubRealm(
      requests: requests,
      discovery: () => document,
      answer: (request) =>
          request.path == '/realms/app/token' ? token : api(request),
    );
    final config = KeycloakConfig(
      issuer: '$origin/realms/app',
      clientId: 'mobile-app',
      bundleId: 'com.example.app',
      isDevelopment: true,
    );
    refresher = KeycloakSessionRefresher(
      config,
      KeycloakDiscoverySupport(config, Dio()),
    );
    // The client of the API: its base address is not the one of the realm.
    dio = Dio(BaseOptions(baseUrl: '$origin/api'));
  });

  Future<RefreshedSession> refresh() =>
      refresher.refresh(dio: dio, refreshToken: 'refresh-1');

  Future<DioException> refused() async {
    try {
      await refresh();
    } on DioException catch (e) {
      return e;
    }
    fail('the renewal was not refused');
  }

  test('renews the tokens at the token address of the realm', () async {
    final session = await refresh();

    expect(session.accessToken, 'access-2');
    expect(session.refreshToken, 'refresh-2');
    final request = requests.last;
    expect(request.method, 'POST');
    expect(request.path, '/realms/app/token');
    expect(request.contentType, 'application/x-www-form-urlencoded');
    expect(request.form, {
      'grant_type': 'refresh_token',
      'client_id': 'mobile-app',
      'refresh_token': 'refresh-1',
    });
  });

  test('keeps the refresh token when the answer has no new one', () async {
    token = (status: 200, body: {'access_token': 'access-2'});

    expect((await refresh()).refreshToken, 'refresh-1');
  });

  test('an expired or revoked refresh token answers as a 401', () async {
    token = (
      status: 400,
      body: {'error': 'invalid_grant', 'error_description': 'Session ended'},
    );

    final error = await refused();

    expect(error.response?.statusCode, 401);
    expect(error.type, DioExceptionType.badResponse);
  });

  test('other refusals stay as they are', () async {
    token = (status: 400, body: {'error': 'invalid_client'});
    expect((await refused()).response?.statusCode, 400);

    token = (status: 503, body: null);
    expect((await refused()).response?.statusCode, 503);
  });

  test('a refused discovery request is no refused renewal', () async {
    document = (status: 403, body: null);

    final error = await refused();

    expect(error.response, isNull);
    expect(
      requests.map((request) => request.path),
      isNot(contains('/realms/app/token')),
    );
  });

  test('names the account of an access token, in any of its sessions', () {
    expect(refresher.accountOf(_accessToken('user-1', 'a')), 'user-1');
    expect(refresher.accountOf(_accessToken('user-1', 'b')), 'user-1');
    expect(refresher.accountOf(_accessToken('user-2', 'a')), 'user-2');
  });

  test('names no account for a token it cannot read', () {
    expect(refresher.accountOf('opaque-token'), isNull);
    expect(refresher.accountOf(_accessToken(null, 'a')), isNull);
  });

  group('in the protected client of the app', () {
    late _MockTokenStorage storage;
    late String access;
    late List<SessionEndReason> ended;
    late ApiClient client;

    setUp(() {
      storage = _MockTokenStorage();
      access = 'access-1';
      ended = [];
      when(storage.getAccessToken).thenAnswer((_) async => access);
      when(storage.getRefreshToken).thenAnswer((_) async => 'refresh-1');
      when(storage.containsRefreshToken).thenAnswer((_) async => true);
      when(storage.clearTokens).thenAnswer((_) async {});
      when(() => storage.saveAccessToken(any())).thenAnswer((call) async {
        access = call.positionalArguments.first as String;
      });
      when(() => storage.saveRefreshToken(any())).thenAnswer((_) async {});
      final factory = ApiClientFactory(
        tokenStorage: storage,
        talker: Talker(settings: TalkerSettings(useConsoleLogs: false)),
        refresher: refresher,
        sessionLock: Lock(),
        errors: _NoErrorBody(),
        headersProviders: () => const [],
      );
      client = factory.createProtected(
        config: ApiConfig(baseUrl: '$origin/api'),
      );
      client.reports.listen((report) {
        if (report is SessionEndedReport) ended.add(report.reason);
      });
      // The API takes the renewed token and refuses the old one.
      api = (request) => request.authorization == 'Bearer access-2'
          ? (status: 200, body: <String, Object?>{})
          : (status: 401, body: null);
    });

    test('a refused access token is renewed and the call repeated', () async {
      await client.get<Object?>('/items');

      expect(access, 'access-2');
      expect(ended, isEmpty);
      verify(() => storage.saveRefreshToken('refresh-2')).called(1);
    });

    test('a session ended in the realm ends the session here', () async {
      token = (status: 400, body: {'error': 'invalid_grant'});

      await expectLater(
        client.get<Object?>('/items'),
        throwsA(isA<ApiException>()),
      );

      expect(ended, [SessionEndReason.expired]);
      verify(storage.clearTokens).called(1);
    });

    test('a failing realm keeps the session', () async {
      token = (status: 503, body: null);

      await expectLater(
        client.get<Object?>('/items'),
        throwsA(isA<ApiException>()),
      );

      expect(ended, isEmpty);
      verifyNever(storage.clearTokens);
    });
  });
}

String _accessToken(String? account, String session) {
  final claims = jsonEncode({'sub': ?account, 'sid': session});
  return 'header.${base64Url.encode(utf8.encode(claims))}.signature';
}

class _MockTokenStorage extends Mock implements TokenStorage {}

/// A backend whose error answers carry nothing to read.
final class _NoErrorBody extends Fake implements ApiErrorInterpreter {
  @override
  Failure? failureOf(
    ApiResponse<dynamic> response, {
    required String source,
  }) => null;

  @override
  SessionEndReason sessionEndReasonOf(ApiResponse<dynamic>? response) =>
      SessionEndReason.expired;

  @override
  AccountStateReport? accountStateOf(ApiResponse<dynamic> response) => null;

  @override
  bool isServiceUnavailable(ApiResponse<dynamic> response) => false;
}
