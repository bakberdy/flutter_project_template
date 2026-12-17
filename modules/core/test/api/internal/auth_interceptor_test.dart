import 'dart:async';
import 'dart:convert';

import 'package:core/api/internal/auth_interceptor.dart';
import 'package:core/api/internal/auth_token_refresher.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(RequestOptions(path: '/'));
  });

  test('clears tokens and notifies the app after a final 401', () async {
    final tokenStorage = _MockTokenStorage();
    _stubTokenStorage(tokenStorage, _TokenState());
    final adapter = _MockHttpClientAdapter();
    _stubUnauthorizedAdapter(adapter);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    var unauthorizedNotifications = 0;

    dio
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthInterceptor(
          dio,
          AuthTokenRefresher(refreshDio, tokenStorage),
          tokenStorage,
          onUnauthorized: (_) async => unauthorizedNotifications++,
        ),
      );

    await expectLater(
      dio.patch<void>('/users/me/profile'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status code',
          401,
        ),
      ),
    );
    verify(tokenStorage.clearTokens).called(1);
    expect(unauthorizedNotifications, 1);
  });

  test(
    'refreshes with POST /v1/auth/refresh and saves nested tokens',
    () async {
      final tokenStorage = _MockTokenStorage();
      final tokenState = _TokenState(
        accessToken: 'expired-access',
        refreshToken: 'valid-refresh',
      );
      _stubTokenStorage(tokenStorage, tokenState);
      final protectedAdapter = _MockHttpClientAdapter();
      final protectedState = _stubRetryAdapter(protectedAdapter);
      final refreshAdapter = _MockHttpClientAdapter();
      final refreshState = _stubRefreshAdapter(refreshAdapter, statusCode: 200);
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));

      dio
        ..httpClientAdapter = protectedAdapter
        ..interceptors.add(
          AuthInterceptor(
            dio,
            AuthTokenRefresher(refreshDio, tokenStorage),
            tokenStorage,
          ),
        );
      refreshDio.httpClientAdapter = refreshAdapter;

      final response = await dio.patch<void>('/users/me/profile');

      expect(response.statusCode, 200);
      expect(refreshState.path, '/v1/auth/refresh');
      expect(refreshState.method, 'POST');
      expect(refreshState.body, {'refresh_token': 'valid-refresh'});
      // The refresh token travels in the body only (contract security: []).
      expect(refreshState.authorization, isNull);
      expect(tokenState.accessToken, 'new-access');
      expect(tokenState.refreshToken, 'new-refresh');
      // The rotated refresh token is stored before the access token.
      verifyInOrder([
        () => tokenStorage.saveRefreshToken('new-refresh'),
        () => tokenStorage.saveAccessToken('new-access'),
      ]);
      expect(protectedState.requests, 2);
    },
  );

  test('notifies only once when refresh is rejected', () async {
    final tokenStorage = _MockTokenStorage();
    final tokenState = _TokenState(
      accessToken: 'expired-access',
      refreshToken: 'expired-refresh',
    );
    _stubTokenStorage(tokenStorage, tokenState);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final protectedAdapter = _MockHttpClientAdapter();
    _stubUnauthorizedAdapter(protectedAdapter);
    final refreshAdapter = _MockHttpClientAdapter();
    final refreshState = _stubRefreshAdapter(refreshAdapter, statusCode: 401);
    var unauthorizedNotifications = 0;

    dio
      ..httpClientAdapter = protectedAdapter
      ..interceptors.add(
        AuthInterceptor(
          dio,
          AuthTokenRefresher(refreshDio, tokenStorage),
          tokenStorage,
          onUnauthorized: (_) async => unauthorizedNotifications++,
        ),
      );
    refreshDio.httpClientAdapter = refreshAdapter;

    await expectLater(
      dio.patch<void>('/users/me/profile'),
      throwsA(isA<DioException>()),
    );

    expect(refreshState.body, {'refresh_token': 'expired-refresh'});
    verify(tokenStorage.clearTokens).called(1);
    expect(unauthorizedNotifications, 1);
  });

  test('deduplicates unauthorized cleanup for concurrent requests', () async {
    final tokenStorage = _MockTokenStorage();
    final tokenState = _TokenState(
      accessToken: 'expired-access',
      refreshToken: 'expired-refresh',
    );
    _stubTokenStorage(tokenStorage, tokenState);
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final notificationCompleter = Completer<void>();
    var unauthorizedNotifications = 0;

    final protectedAdapter = _MockHttpClientAdapter();
    _stubUnauthorizedAdapter(protectedAdapter);
    final refreshAdapter = _MockHttpClientAdapter();
    _stubRefreshAdapter(refreshAdapter, statusCode: 401);

    dio
      ..httpClientAdapter = protectedAdapter
      ..interceptors.add(
        AuthInterceptor(
          dio,
          AuthTokenRefresher(refreshDio, tokenStorage),
          tokenStorage,
          onUnauthorized: (_) async {
            unauthorizedNotifications++;
            await notificationCompleter.future;
          },
        ),
      );
    refreshDio.httpClientAdapter = refreshAdapter;

    final requests = Future.wait([
      dio.get<void>('/users/me'),
      dio.get<void>('/users/me/profile'),
    ]);
    unawaited(Future<void>.microtask(notificationCompleter.complete));

    await expectLater(requests, throwsA(isA<DioException>()));
    verify(tokenStorage.clearTokens).called(1);
    expect(unauthorizedNotifications, 1);
  });

  for (final (errorCode, reason) in [
    ('SESSION_EXPIRED', SessionEndReason.expired),
    ('REFRESH_TOKEN_INVALID', SessionEndReason.expired),
    ('SESSION_REVOKED', SessionEndReason.revoked),
    ('SOMETHING_ELSE', SessionEndReason.expired),
  ]) {
    test('reports $reason for the refresh error $errorCode', () async {
      final harness = _Harness(refreshStatus: 401, errorCode: errorCode);

      await expectLater(
        harness.dio.get<void>('/users/me'),
        throwsA(isA<DioException>()),
      );

      expect(harness.reasons, [reason]);
      verify(harness.tokenStorage.clearTokens).called(1);
    });
  }

  test('a silent request clears the tokens without reporting', () async {
    final harness = _Harness(refreshStatus: 401, errorCode: 'SESSION_REVOKED');

    await expectLater(
      harness.dio.post<void>(
        '/v1/auth/sign-out',
        options: Options(extra: {ApiConstants.silentSessionEndExtra: true}),
      ),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, isEmpty);
    verify(harness.tokenStorage.clearTokens).called(1);
  });

  test('reports expired when there is no refresh token', () async {
    final harness = _Harness(refreshStatus: 200, refreshToken: null);

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, [SessionEndReason.expired]);
    expect(harness.refreshState.calls, 0);
  });

  test('one refresh serves concurrent requests, each retried once', () async {
    final harness = _Harness(refreshStatus: 200);

    final responses = await Future.wait([
      harness.dio.get<void>('/users/me'),
      harness.dio.get<void>('/users/me/profile'),
      harness.dio.get<void>('/users/me/avatar'),
    ]);

    expect(responses.map((response) => response.statusCode), [200, 200, 200]);
    expect(harness.refreshState.calls, 1);
    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  test('a refresh network failure keeps the tokens and the session', () async {
    final harness = _Harness(refreshStatus: 200, connectionFails: true);

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(
        isA<DioException>().having(
          (error) => error.type,
          'type',
          DioExceptionType.connectionError,
        ),
      ),
    );

    expect(harness.reasons, isEmpty);
    expect(harness.tokenState.refreshToken, 'valid-refresh');
    verifyNever(harness.tokenStorage.clearTokens);
  });

  for (final status in [400, 404, 408, 429, 500]) {
    test('a refresh answering $status keeps the session', () async {
      final harness = _Harness(refreshStatus: status, errorCode: 'OTHER');

      await expectLater(
        harness.dio.get<void>('/users/me'),
        throwsA(isA<DioException>()),
      );

      expect(harness.reasons, isEmpty);
      expect(harness.tokenState.refreshToken, 'valid-refresh');
      verifyNever(harness.tokenStorage.clearTokens);
    });
  }

  test('a refresh answering 403 ends the session', () async {
    final harness = _Harness(refreshStatus: 403, errorCode: 'OTHER');

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, [SessionEndReason.expired]);
    expect(harness.reports, isEmpty);
    verify(harness.tokenStorage.clearTokens).called(1);
  });

  test(
    'a refresh refused for a pending deletion ends the session silently and '
    'reports the deletion date',
    () async {
      final harness = _Harness(
        refreshStatus: 403,
        errorCode: 'ACCOUNT_DELETION_PENDING',
        errorDetails: {'deletion_due_on': '2026-12-27'},
      );

      await expectLater(
        harness.dio.get<void>('/users/me'),
        throwsA(isA<DioException>()),
      );

      expect(harness.reasons, isEmpty);
      expect(harness.reports, [
        AccountDeletionPendingReport(dueOn: DateTime.parse('2026-12-27')),
      ]);
      verify(harness.tokenStorage.clearTokens).called(1);
    },
  );

  test('a refresh of a restricted account reports the restriction', () async {
    final harness = _Harness(
      refreshStatus: 200,
      restriction: {
        'status': 'suspended',
        'blocked_until': '2026-12-12T00:00:00Z',
        'status_reason': 'Spam',
        'appeal_case_id': 'case-1',
      },
    );

    await harness.dio.get<void>('/users/me');

    expect(harness.reports, [
      AccountRestrictionReport(
        banned: false,
        blockedUntil: DateTime.utc(2026, 12, 12),
        statusReason: 'Spam',
        appealCaseId: 'case-1',
      ),
    ]);
    expect(harness.reasons, isEmpty);
  });

  test('a refresh of a normal account reports nothing', () async {
    final harness = _Harness(refreshStatus: 200);

    await harness.dio.get<void>('/users/me');

    expect(harness.reports, isEmpty);
  });

  test('a refused operation of a restricted session is reported', () async {
    final harness = _Harness(
      refreshStatus: 200,
      protectedStatus: 403,
      protectedErrorCode: 'ACCOUNT_BANNED',
      protectedDetails: {'status_reason': 'Fraud', 'appeal_case_id': 'case-2'},
    );

    await expectLater(
      harness.dio.get<void>('/events'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status code',
          403,
        ),
      ),
    );

    expect(harness.reports, [
      const AccountRestrictionReport(
        banned: true,
        statusReason: 'Fraud',
        appealCaseId: 'case-2',
        blockedOperation: true,
      ),
    ]);
    // The session stays: no sign-in is asked for.
    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  test('a 403 on the current-user request is not reported', () async {
    final harness = _Harness(
      refreshStatus: 200,
      protectedStatus: 403,
      protectedErrorCode: 'ACCOUNT_SUSPENDED',
    );

    await expectLater(
      harness.dio.get<void>('/v1/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reports, isEmpty);
  });

  test('other 403 answers are not reported', () async {
    final harness = _Harness(
      refreshStatus: 200,
      protectedStatus: 403,
      protectedErrorCode: 'FORBIDDEN',
    );

    await expectLater(
      harness.dio.get<void>('/events'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reports, isEmpty);
  });

  test('a malformed refresh answer keeps the session', () async {
    final harness = _Harness(refreshStatus: 200, malformedRefresh: true);

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status code',
          401,
        ),
      ),
    );

    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  test('a 401 on the retry after the refresh ends the session', () async {
    final harness = _Harness(
      refreshStatus: 200,
      retryStatus: 401,
      retryErrorCode: 'SESSION_REVOKED',
    );

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, [SessionEndReason.revoked]);
    verify(harness.tokenStorage.clearTokens).called(1);
  });

  test('a refresh server failure keeps the tokens and the session', () async {
    final harness = _Harness(refreshStatus: 503, errorCode: 'DEPENDENCY');

    await expectLater(
      harness.dio.get<void>('/users/me'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'status code',
          503,
        ),
      ),
    );

    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  test(
    'a failing retry is not a session end and is not refreshed again',
    () async {
      final harness = _Harness(refreshStatus: 200, retryStatus: 500);

      await expectLater(
        harness.dio.get<void>('/users/me'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'status code',
            500,
          ),
        ),
      );

      expect(harness.refreshState.calls, 1);
      expect(harness.reasons, isEmpty);
      verifyNever(harness.tokenStorage.clearTokens);
    },
  );
}

/// An [AuthInterceptor] on a Dio whose protected calls first answer 401.
class _Harness {
  _Harness({
    required int refreshStatus,
    String errorCode = 'REFRESH_TOKEN_INVALID',
    bool connectionFails = false,
    String? refreshToken = 'valid-refresh',
    String? retryErrorCode,
    bool malformedRefresh = false,
    int retryStatus = 200,
    Map<String, Object?>? restriction,
    Map<String, Object?> errorDetails = const {},
    int protectedStatus = 401,
    String? protectedErrorCode,
    Map<String, Object?> protectedDetails = const {},
  }) {
    tokenState = _TokenState(
      accessToken: 'expired-access',
      refreshToken: refreshToken,
    );
    _stubTokenStorage(tokenStorage, tokenState);
    final refreshAdapter = _MockHttpClientAdapter();
    refreshState = _stubRefreshAdapter(
      refreshAdapter,
      statusCode: refreshStatus,
      errorCode: errorCode,
      connectionFails: connectionFails,
      malformed: malformedRefresh,
      restriction: restriction,
      errorDetails: errorDetails,
    );
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = refreshAdapter;
    final protectedAdapter = _MockHttpClientAdapter();
    when(() => protectedAdapter.fetch(any(), any(), any())).thenAnswer((
      invocation,
    ) async {
      final options = invocation.positionalArguments.first as RequestOptions;
      final fresh = options.headers['Authorization'] == 'Bearer new-access';
      return ResponseBody.fromString(
        fresh && retryErrorCode != null
            ? jsonEncode({
                'message': 'Unauthorized',
                'code': 401,
                'details': {'status_code': 401, 'error_code': retryErrorCode},
              })
            : !fresh && protectedErrorCode != null
            ? jsonEncode({
                'message': 'Forbidden',
                'code': protectedStatus,
                'details': {
                  'status_code': protectedStatus,
                  'error_code': protectedErrorCode,
                  ...protectedDetails,
                },
              })
            : '',
        fresh ? retryStatus : protectedStatus,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = protectedAdapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio,
        AuthTokenRefresher(
          refreshDio,
          tokenStorage,
          onAccountState: (report) async => reports.add(report),
        ),
        tokenStorage,
        onUnauthorized: (reason) async => reasons.add(reason),
        onAccountState: (report) async => reports.add(report),
      ),
    );
  }

  final tokenStorage = _MockTokenStorage();
  final reasons = <SessionEndReason>[];
  final reports = <AccountStateReport>[];
  late final _TokenState tokenState;
  late final _RefreshState refreshState;
  late final Dio dio;
}

void _stubUnauthorizedAdapter(_MockHttpClientAdapter adapter) {
  when(() => adapter.fetch(any(), any(), any())).thenAnswer(
    (_) async => ResponseBody.fromString(
      jsonEncode({'message': 'Unauthorized'}),
      401,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    ),
  );
}

_RetryState _stubRetryAdapter(_MockHttpClientAdapter adapter) {
  final state = _RetryState();
  when(() => adapter.fetch(any(), any(), any())).thenAnswer((_) async {
    state.requests++;
    return ResponseBody.fromString('', state.requests == 1 ? 401 : 200);
  });
  return state;
}

_RefreshState _stubRefreshAdapter(
  _MockHttpClientAdapter adapter, {
  required int statusCode,
  String errorCode = 'REFRESH_TOKEN_INVALID',
  bool connectionFails = false,
  bool malformed = false,
  Map<String, Object?>? restriction,
  Map<String, Object?> errorDetails = const {},
}) {
  final state = _RefreshState();
  when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
    final options = invocation.positionalArguments.first as RequestOptions;
    state.calls++;
    if (connectionFails) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    state
      ..authorization = options.headers['Authorization'] as String?
      ..path = options.path
      ..method = options.method
      ..body = options.data;
    return ResponseBody.fromString(
      jsonEncode(
        malformed
            ? {'tokens': 'not-a-map'}
            : statusCode == 200
            ? {
                'tokens': {
                  'access_token': 'new-access',
                  'refresh_token': 'new-refresh',
                  'token_type': 'bearer',
                  'access_expires_at': '2026-11-27T10:15:00Z',
                  'refresh_expires_at': '2026-12-27T10:00:00Z',
                },
                'consent_required': false,
                'session_scope': restriction == null
                    ? 'full'
                    : 'account_restricted',
                'account_restriction': restriction,
              }
            : {
                'message': 'Unauthorized',
                'code': 401,
                'details': {
                  'type': 'silent',
                  'status_code': 401,
                  'error_code': errorCode,
                  ...errorDetails,
                },
              },
      ),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  });
  return state;
}

void _stubTokenStorage(_MockTokenStorage storage, _TokenState state) {
  when(() => storage.clearTokens()).thenAnswer((_) async {
    state
      ..accessToken = null
      ..refreshToken = null;
  });
  when(
    () => storage.containsRefreshToken(),
  ).thenAnswer((_) async => state.refreshToken != null);
  when(
    () => storage.getAccessToken(),
  ).thenAnswer((_) async => state.accessToken);
  when(
    () => storage.getRefreshToken(),
  ).thenAnswer((_) async => state.refreshToken);
  when(() => storage.saveAccessToken(any())).thenAnswer((invocation) async {
    state.accessToken = invocation.positionalArguments.first as String;
  });
  when(() => storage.saveRefreshToken(any())).thenAnswer((invocation) async {
    state.refreshToken = invocation.positionalArguments.first as String;
  });
}

class _TokenState {
  _TokenState({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;
}

class _RetryState {
  int requests = 0;
}

class _RefreshState {
  int calls = 0;
  String? authorization;
  String? path;
  String? method;
  Object? body;
}

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class _MockTokenStorage extends Mock implements TokenStorage {}
