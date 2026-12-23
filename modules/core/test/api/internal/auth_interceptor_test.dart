import 'dart:async';
import 'dart:convert';

import 'package:core/api/internal/auth_interceptor.dart';
import 'package:core/api/internal/auth_token_refresher.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/posting_session_refresher.dart';
import '../../support/sample_api_error_interpreter.dart';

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
          AuthTokenRefresher(
            refreshDio,
            tokenStorage,
            const PostingSessionRefresher(),
            lock: Lock(),
          ),
          tokenStorage,
          const SampleApiErrorInterpreter(),
          onUnauthorized: (_) => unauthorizedNotifications++,
        ),
      );

    await expectLater(
      dio.patch<void>('/account/profile'),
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
    'rotates the tokens through the refresher and saves them',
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
            AuthTokenRefresher(
              refreshDio,
              tokenStorage,
              const PostingSessionRefresher(),
              lock: Lock(),
            ),
            tokenStorage,
            const SampleApiErrorInterpreter(),
          ),
        );
      refreshDio.httpClientAdapter = refreshAdapter;

      final response = await dio.patch<void>('/account/profile');

      expect(response.statusCode, 200);
      expect(refreshState.path, '/session/refresh');
      expect(refreshState.method, 'POST');
      expect(refreshState.body, {'refreshToken': 'valid-refresh'});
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
          AuthTokenRefresher(
            refreshDio,
            tokenStorage,
            const PostingSessionRefresher(),
            lock: Lock(),
          ),
          tokenStorage,
          const SampleApiErrorInterpreter(),
          onUnauthorized: (_) => unauthorizedNotifications++,
        ),
      );
    refreshDio.httpClientAdapter = refreshAdapter;

    await expectLater(
      dio.patch<void>('/account/profile'),
      throwsA(isA<DioException>()),
    );

    expect(refreshState.body, {'refreshToken': 'expired-refresh'});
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
          AuthTokenRefresher(
            refreshDio,
            tokenStorage,
            const PostingSessionRefresher(),
            lock: Lock(),
          ),
          tokenStorage,
          const SampleApiErrorInterpreter(),
          onUnauthorized: (_) => unauthorizedNotifications++,
        ),
      );
    refreshDio.httpClientAdapter = refreshAdapter;

    final requests = Future.wait([
      dio.get<void>('/account'),
      dio.get<void>('/account/profile'),
    ]);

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
        harness.dio.get<void>('/account'),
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
        '/session/end',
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
      harness.dio.get<void>('/account'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, [SessionEndReason.expired]);
    expect(harness.refreshState.calls, 0);
  });

  test('one refresh serves concurrent requests, each retried once', () async {
    final harness = _Harness(refreshStatus: 200);

    final responses = await Future.wait([
      harness.dio.get<void>('/account'),
      harness.dio.get<void>('/account/profile'),
      harness.dio.get<void>('/account/avatar'),
    ]);

    expect(responses.map((response) => response.statusCode), [200, 200, 200]);
    expect(harness.refreshState.calls, 1);
    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  group('a refused request', () {
    void savePair(_Harness harness, String name) => harness.tokenState
      ..accessToken = '$name-access'
      ..refreshToken = '$name-refresh';

    void logOut(_Harness harness) => harness.tokenState
      ..accessToken = null
      ..refreshToken = null;

    Future<void> failsWithItsOwn401(Future<Response<void>> request) =>
        expectLater(
          request,
          throwsA(
            isA<DioException>()
                .having((error) => error.response?.statusCode, 'status', 401)
                .having(
                  (error) => error.requestOptions.headers['Authorization'],
                  'token',
                  isNot('Bearer other-access'),
                ),
          ),
        );

    void expectPairKept(_Harness harness, String name) {
      expect(harness.tokenState.accessToken, '$name-access');
      expect(harness.tokenState.refreshToken, '$name-refresh');
      expect(harness.reasons, isEmpty);
      verifyNever(harness.tokenStorage.clearTokens);
    }

    test('waits for the pair another operation is saving and is sent again '
        'with it', () async {
      final harness = _Harness(refreshStatus: 200);
      final saved = Completer<void>();
      final replacing = harness.lock.synchronized(() async {
        await saved.future;
        savePair(harness, 'browser');
      });

      final request = harness.dio.get<void>('/account');
      await pumpEventQueue();
      expect(harness.sent, ['Bearer expired-access']);

      saved.complete();
      await replacing;
      expect((await request).statusCode, 200);

      expect(harness.sent.last, 'Bearer browser-access');
      expect(harness.refreshState.calls, 0);
      expectPairKept(harness, 'browser');
    });

    test('is sent again with a pair of its account that was saved before the '
        'answer', () async {
      final harness = _Harness(refreshStatus: 200)
        ..beforeAnswer = (harness) => savePair(harness, 'browser');

      expect((await harness.dio.get<void>('/account')).statusCode, 200);

      expect(harness.sent, ['Bearer expired-access', 'Bearer browser-access']);
      expect(harness.refreshState.calls, 0);
      expectPairKept(harness, 'browser');
    });

    for (final (reason, name) in [
      ('of another account', 'other'),
      ('of an account that cannot be read', 'opaque'),
    ]) {
      test('is not sent with a pair $reason that was saved before the '
          'answer', () async {
        final harness = _Harness(refreshStatus: 200)
          ..beforeAnswer = (harness) => savePair(harness, name);

        await failsWithItsOwn401(harness.dio.patch<void>('/account/profile'));

        expect(harness.sent, ['Bearer expired-access']);
        expect(harness.refreshState.calls, 0);
        expectPairKept(harness, name);
      });
    }

    test('is not sent with a pair of another account that was saved while it '
        'waited', () async {
      final harness = _Harness(refreshStatus: 200);
      final saved = Completer<void>();
      final replacing = harness.lock.synchronized(() async {
        await saved.future;
        savePair(harness, 'other');
      });

      final refused = failsWithItsOwn401(
        harness.dio.patch<void>('/account/profile'),
      );
      await pumpEventQueue();
      saved.complete();
      await replacing;
      await refused;

      expect(harness.sent, ['Bearer expired-access']);
      expect(harness.refreshState.calls, 0);
      expectPairKept(harness, 'other');
    });

    for (final retryStatus in [200, 401]) {
      test('keeps the pair of its own renewal when another account signs in '
          'right after it (the answer is $retryStatus)', () async {
        final harness = _Harness(refreshStatus: 200, retryStatus: retryStatus);
        when(harness.tokenStorage.getRefreshToken).thenAnswer((_) async {
          // The renewal holds the lock now, so this one is the next in line.
          unawaited(
            harness.lock.synchronized(() => savePair(harness, 'other')),
          );
          return 'valid-refresh';
        });

        final request = harness.dio.patch<void>('/account/profile');
        if (retryStatus == 401) {
          await failsWithItsOwn401(request);
        } else {
          expect((await request).statusCode, retryStatus);
        }

        expect(harness.sent, ['Bearer expired-access', 'Bearer new-access']);
        expectPairKept(harness, 'other');
      });
    }

    test('of a guest is not sent with the pair of a sign-in', () async {
      final harness = _Harness(
        refreshStatus: 200,
        accessToken: null,
        refreshToken: null,
      )..beforeAnswer = (harness) => savePair(harness, 'other');

      await failsWithItsOwn401(harness.dio.get<void>('/account'));

      expect(harness.sent, [null]);
      expect(harness.refreshState.calls, 0);
      expectPairKept(harness, 'other');
    });

    test('is not sent again after a log-out it waited for', () async {
      final harness = _Harness(refreshStatus: 200);
      final cleared = Completer<void>();
      final leaving = harness.lock.synchronized(() async {
        await cleared.future;
        harness.tokenState
          ..accessToken = null
          ..refreshToken = null;
      });

      final refused = failsWithItsOwn401(harness.dio.get<void>('/account'));
      await pumpEventQueue();
      cleared.complete();
      await leaving;
      await refused;

      expect(harness.sent, ['Bearer expired-access']);
      expect(harness.refreshState.calls, 0);
      expect(harness.reasons, isEmpty);
    });

    test(
      'reports no pending deletion once another account signed in',
      () async {
        final harness = _Harness(
          refreshStatus: 403,
          errorCode: 'ACCOUNT_DELETION_PENDING',
          errorDetails: {'deletionDueOn': '2026-12-27'},
        );
        when(harness.tokenStorage.getRefreshToken).thenAnswer((_) async {
          unawaited(
            harness.lock.synchronized(() => savePair(harness, 'other')),
          );
          return 'valid-refresh';
        });

        await failsWithItsOwn401(harness.dio.get<void>('/account'));

        expect(harness.reports, isEmpty);
        expectPairKept(harness, 'other');
      },
    );

    group('whose new token expired while it waited for its turn', () {
      /// The first request is done with the new token. Then the app is
      /// suspended, and the token has expired when the next one is sent.
      void expireAfterFirstUse(_Harness harness) {
        final uses = harness.sent.where((sent) => sent == 'Bearer new-access');
        if (uses.length == 2) harness.expired.add('Bearer new-access');
      }

      /// What happens to the second of two requests: [change] runs when it is
      /// sent with the expired token.
      Future<_Harness> sendTwo({
        required Future<void> Function(Future<Response<void>> second) expects,
        void Function(_Harness harness)? change,
        Options? options,
        String errorCode = 'REFRESH_TOKEN_INVALID',
      }) async {
        final harness = _Harness(refreshStatus: 200, errorCode: errorCode)
          ..beforeAnswer = (harness) {
            expireAfterFirstUse(harness);
            if (harness.sent.length == 4) change?.call(harness);
          };

        final first = harness.dio.get<void>('/account');
        final second = expects(
          harness.dio.get<void>('/account/profile', options: options),
        );
        expect((await first).statusCode, 200);
        await second;

        expect(harness.sent.take(4), [
          'Bearer expired-access',
          'Bearer expired-access',
          'Bearer new-access',
          'Bearer new-access',
        ]);
        return harness;
      }

      test('is sent a third time with a renewed one, which serves the requests '
          'after it', () async {
        final harness = _Harness(refreshStatus: 200)
          ..beforeAnswer = expireAfterFirstUse;

        final responses = await Future.wait([
          harness.dio.get<void>('/account'),
          harness.dio.get<void>('/account/profile'),
          harness.dio.get<void>('/account/avatar'),
        ]);

        expect(responses.map((answer) => answer.statusCode), [200, 200, 200]);
        expect(harness.sent.skip(3), [
          'Bearer new-access',
          'Bearer new-access',
          'Bearer newer-access',
          'Bearer newer-access',
        ]);
        expect(harness.refreshState.calls, 2);
        expectPairKept(harness, 'newer');
      });

      test('ends the session when that renewal is refused', () async {
        final harness = await sendTwo(
          errorCode: 'SESSION_REVOKED',
          change: (harness) => harness.refreshState.statusCode = 401,
          expects: failsWithItsOwn401,
        );

        expect(harness.sent, hasLength(4));
        expect(harness.refreshState.calls, 2);
        expect(harness.reasons, [SessionEndReason.revoked]);
        verify(harness.tokenStorage.clearTokens).called(1);
      });

      test('ends it without a report when the request is silent', () async {
        final harness = await sendTwo(
          options: Options(extra: {ApiConstants.silentSessionEndExtra: true}),
          change: (harness) => harness.refreshState.statusCode = 401,
          expects: failsWithItsOwn401,
        );

        expect(harness.refreshState.calls, 2);
        expect(harness.reasons, isEmpty);
        verify(harness.tokenStorage.clearTokens).called(1);
      });

      for (final status in [null, 503]) {
        test('keeps the session when that renewal fails with '
            '${status ?? 'a connection problem'}', () async {
          final harness = await sendTwo(
            change: (harness) => harness.refreshState
              ..statusCode = status ?? 200
              ..connectionFails = status == null,
            expects: (second) => expectLater(
              second,
              throwsA(
                isA<DioException>().having(
                  (error) => error.response?.statusCode,
                  'status',
                  status,
                ),
              ),
            ),
          );

          expect(harness.sent, hasLength(4));
          expect(harness.refreshState.calls, 2);
          expectPairKept(harness, 'new');
        });
      }

      test('is not sent again with a pair of another account', () async {
        final harness = await sendTwo(
          change: (harness) => savePair(harness, 'other'),
          expects: failsWithItsOwn401,
        );

        expect(harness.sent, hasLength(4));
        expect(harness.refreshState.calls, 1);
        expectPairKept(harness, 'other');
      });

      test('is not sent again after a log-out', () async {
        final harness = await sendTwo(
          change: logOut,
          expects: failsWithItsOwn401,
        );

        expect(harness.sent, hasLength(4));
        expect(harness.refreshState.calls, 1);
        expect(harness.reasons, isEmpty);
      });

      test('keeps the pair another operation saved since, even when it is '
          'refused too', () async {
        final harness = await sendTwo(
          change: (harness) {
            savePair(harness, 'browser');
            harness.expired.add('Bearer browser-access');
          },
          expects: failsWithItsOwn401,
        );

        expect(harness.sent.skip(4), ['Bearer browser-access']);
        expect(harness.refreshState.calls, 1);
        expectPairKept(harness, 'browser');
      });
    });

    test('is renewed once more when the token of its own renewal has expired '
        'before it was sent', () async {
      final harness = _Harness(refreshStatus: 200)
        ..expired.add('Bearer new-access');

      expect((await harness.dio.get<void>('/account')).statusCode, 200);

      expect(harness.sent, [
        'Bearer expired-access',
        'Bearer new-access',
        'Bearer newer-access',
      ]);
      expect(harness.refreshState.calls, 2);
      expectPairKept(harness, 'newer');
    });

    test('is sent three times at most, then its session ends', () async {
      final harness = _Harness(refreshStatus: 200, retryStatus: 401);

      await failsWithItsOwn401(harness.dio.get<void>('/account'));

      expect(harness.sent, [
        'Bearer expired-access',
        'Bearer new-access',
        'Bearer newer-access',
      ]);
      expect(harness.refreshState.calls, 2);
      expect(harness.reasons, [SessionEndReason.expired]);
      verify(harness.tokenStorage.clearTokens).called(1);
    });

    group('of a restricted account', () {
      const restriction = AccountRestrictionReport(
        banned: true,
        blockedOperation: true,
      );

      /// Sends a request with the access token of [sent] and answers it with
      /// the restriction, after [change].
      Future<_Harness> refuse(
        void Function(_Harness harness) change, {
        String sent = 'expired',
      }) async {
        final harness =
            _Harness(
                refreshStatus: 200,
                accessToken: '$sent-access',
                protectedStatus: 403,
                protectedErrorCode: 'ACCOUNT_BANNED',
              )
              ..expired.add('Bearer $sent-access')
              ..beforeAnswer = change;

        await expectLater(
          harness.dio.get<void>('/items'),
          throwsA(
            isA<DioException>().having(
              (error) => error.response?.statusCode,
              'status',
              403,
            ),
          ),
        );
        expect(harness.sent, ['Bearer $sent-access']);
        expect(harness.reasons, isEmpty);
        return harness;
      }

      for (final (moment, change) in <(String, void Function(_Harness))>[
        (
          'after its tokens were renewed',
          (harness) => savePair(harness, 'new'),
        ),
        ('after a log-out', logOut),
        (
          'when the stored account cannot be read',
          (harness) => savePair(harness, 'opaque'),
        ),
        (
          'when the storage fails',
          (harness) => when(
            harness.tokenStorage.getAccessToken,
          ).thenThrow(Exception('storage')),
        ),
      ]) {
        test('is reported $moment', () async {
          expect((await refuse(change)).reports, [restriction]);
        });
      }

      test('is reported when its own account cannot be read', () async {
        final harness = await refuse(
          (harness) => savePair(harness, 'other'),
          sent: 'opaque',
        );

        expect(harness.reports, [restriction]);
      });

      test('is not reported when another account is signed in', () async {
        final harness = await refuse((harness) => savePair(harness, 'other'));

        expect(harness.reports, isEmpty);
        expectPairKept(harness, 'other');
      });
    });
  });

  test('a request goes out at once while a renewal runs', () async {
    final harness = _Harness(refreshStatus: 200, accessToken: 'new-access');
    final renewed = Completer<void>();
    final renewal = harness.lock.synchronized(() => renewed.future);

    expect((await harness.dio.get<void>('/account')).statusCode, 200);

    expect(harness.sent, ['Bearer new-access']);
    renewed.complete();
    await renewal;
  });

  group('a new pair is not cleared for a request of the session before', () {
    void saveNewPair(_Harness harness) => harness.tokenState
      ..accessToken = 'access-from-the-browser'
      ..refreshToken = 'refresh-from-the-browser';

    test('when it is saved right after a refused refresh', () async {
      final harness = _Harness(refreshStatus: 401);
      when(harness.tokenStorage.getRefreshToken).thenAnswer((_) async {
        // The refresh holds the lock now, so this one is the next in line.
        unawaited(harness.lock.synchronized(() => saveNewPair(harness)));
        return 'valid-refresh';
      });

      await expectLater(
        harness.dio.get<void>('/account'),
        throwsA(isA<DioException>()),
      );

      expect(harness.refreshState.calls, 1);
      expect(harness.tokenState.accessToken, 'access-from-the-browser');
      expect(harness.tokenState.refreshToken, 'refresh-from-the-browser');
      expect(harness.reasons, isEmpty);
    });

    test('when a sign-in saves it while a guest is refused', () async {
      final harness = _Harness(
        refreshStatus: 200,
        accessToken: null,
        refreshToken: null,
      );
      final signedIn = Completer<void>();
      final signIn = harness.lock.synchronized(() async {
        await signedIn.future;
        saveNewPair(harness);
      });

      final refused = expectLater(
        harness.dio.get<void>('/account'),
        throwsA(isA<DioException>()),
      );
      await pumpEventQueue();
      signedIn.complete();
      await signIn;
      await refused;

      expect(harness.tokenState.accessToken, 'access-from-the-browser');
      expect(harness.tokenState.refreshToken, 'refresh-from-the-browser');
      expect(harness.reasons, isEmpty);
    });
  });

  test('a renewed pair that cannot be saved is cleared, and the next request '
      'reports the ended session once', () async {
    final harness = _Harness(refreshStatus: 200);
    when(
      () => harness.tokenStorage.saveAccessToken(any()),
    ).thenThrow(Exception('storage'));
    Future<void> isRefused(String path) => expectLater(
      harness.dio.get<void>(path),
      throwsA(isA<DioException>()),
    );

    await Future.wait([isRefused('/account'), isRefused('/account/profile')]);

    expect(harness.refreshState.calls, 1);
    expect(harness.tokenState.accessToken, isNull);
    expect(harness.tokenState.refreshToken, isNull);
    expect(harness.reasons, isEmpty);

    await isRefused('/account/avatar');

    expect(harness.reasons, [SessionEndReason.expired]);
  });

  for (final (status, answer, reasons) in [
    (200, 200, <SessionEndReason>[]),
    (401, 401, [SessionEndReason.expired]),
  ]) {
    test(
      'a request cancelled while the refresh waits does not disturb the next '
      'one (the refresh answers $status)',
      () async {
        final harness = _Harness(refreshStatus: status);
        final released = Completer<void>();
        final holding = harness.lock.synchronized(() => released.future);
        final cancelToken = CancelToken();
        Future<int?> statusOf(Future<Response<void>> request) => request.then(
          (response) => response.statusCode,
          onError: (Object error) =>
              (error as DioException).response?.statusCode,
        );
        final cancelled = statusOf(
          harness.dio.get<void>('/account', cancelToken: cancelToken),
        );
        final next = statusOf(harness.dio.get<void>('/account/profile'));

        await pumpEventQueue();
        cancelToken.cancel();
        await pumpEventQueue();
        released.complete();
        await holding;

        expect(await cancelled, isNull);
        expect(await next, answer);
        expect(harness.reasons, reasons);
      },
    );
  }

  test('a request without a token is reported every time', () async {
    final harness = _Harness(
      refreshStatus: 200,
      accessToken: null,
      refreshToken: null,
    );

    for (final path in ['/account', '/account/profile']) {
      await expectLater(
        harness.dio.get<void>(path),
        throwsA(isA<DioException>()),
      );
    }

    expect(harness.reasons, [
      SessionEndReason.expired,
      SessionEndReason.expired,
    ]);
  });

  test('a refresh network failure keeps the tokens and the session', () async {
    final harness = _Harness(refreshStatus: 200, connectionFails: true);

    await expectLater(
      harness.dio.get<void>('/account'),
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
        harness.dio.get<void>('/account'),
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
      harness.dio.get<void>('/account'),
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
        errorDetails: {'deletionDueOn': '2026-12-27'},
      );

      await expectLater(
        harness.dio.get<void>('/account'),
        throwsA(isA<DioException>()),
      );

      expect(harness.reasons, isEmpty);
      expect(harness.reports, [
        AccountDeletionPendingReport(dueOn: DateTime.parse('2026-12-27')),
      ]);
      // The reload this report starts has to find a guest.
      expect(harness.refreshTokensAtReport, [null]);
      verify(harness.tokenStorage.clearTokens).called(1);
    },
  );

  test('a refresh of a restricted account reports the restriction', () async {
    final harness = _Harness(
      refreshStatus: 200,
      restriction: {
        'status': 'suspended',
        'blockedUntil': '2026-12-12T00:00:00Z',
        'statusReason': 'Spam',
      },
    );

    await harness.dio.get<void>('/account');

    expect(harness.reports, [
      AccountRestrictionReport(
        banned: false,
        blockedUntil: DateTime.utc(2026, 12, 12),
        statusReason: 'Spam',
      ),
    ]);
    expect(harness.reasons, isEmpty);
  });

  test('a refresh of a normal account reports nothing', () async {
    final harness = _Harness(refreshStatus: 200);

    await harness.dio.get<void>('/account');

    expect(harness.reports, isEmpty);
  });

  test('a refused operation of a restricted session is reported', () async {
    final harness = _Harness(
      refreshStatus: 200,
      protectedStatus: 403,
      protectedErrorCode: 'ACCOUNT_BANNED',
      protectedDetails: {'statusReason': 'Fraud'},
    );

    await expectLater(
      harness.dio.get<void>('/items'),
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
        blockedOperation: true,
      ),
    ]);
    // The session stays: no sign-in is asked for.
    expect(harness.reasons, isEmpty);
    verifyNever(harness.tokenStorage.clearTokens);
  });

  test('other 403 answers are not reported', () async {
    final harness = _Harness(
      refreshStatus: 200,
      protectedStatus: 403,
      protectedErrorCode: 'FORBIDDEN',
    );

    await expectLater(
      harness.dio.get<void>('/items'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reports, isEmpty);
  });

  test('a malformed refresh answer keeps the session', () async {
    final harness = _Harness(refreshStatus: 200, malformedRefresh: true);

    await expectLater(
      harness.dio.get<void>('/account'),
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
      harness.dio.get<void>('/account'),
      throwsA(isA<DioException>()),
    );

    expect(harness.reasons, [SessionEndReason.revoked]);
    verify(harness.tokenStorage.clearTokens).called(1);
  });

  test('a refresh server failure keeps the tokens and the session', () async {
    final harness = _Harness(refreshStatus: 503, errorCode: 'DEPENDENCY');

    await expectLater(
      harness.dio.get<void>('/account'),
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
        harness.dio.get<void>('/account'),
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
    String? accessToken = 'expired-access',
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
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    _stubTokenStorage(tokenStorage, tokenState);
    void report(AccountStateReport report) {
      reports.add(report);
      refreshTokensAtReport.add(tokenState.refreshToken);
    }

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
      final token = options.headers['Authorization'] as String?;
      sent.add(token);
      beforeAnswer?.call(this);
      final fresh =
          !expired.contains(token) &&
          const {
            'Bearer new-access',
            'Bearer newer-access',
            'Bearer browser-access',
            'Bearer other-access',
            'Bearer opaque-access',
          }.contains(token);
      return ResponseBody.fromString(
        fresh && retryErrorCode != null
            ? jsonEncode({
                'message': 'Unauthorized',
                'code': 401,
                'details': {'statusCode': 401, 'errorCode': retryErrorCode},
              })
            : !fresh && protectedErrorCode != null
            ? jsonEncode({
                'message': 'Forbidden',
                'code': protectedStatus,
                'details': {
                  'statusCode': protectedStatus,
                  'errorCode': protectedErrorCode,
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
          const PostingSessionRefresher(
            accounts: {
              'expired-access': 'user-1',
              'new-access': 'user-1',
              'newer-access': 'user-1',
              'browser-access': 'user-1',
              'other-access': 'user-2',
            },
          ),
          lock: lock,
          onAccountState: report,
        ),
        tokenStorage,
        const SampleApiErrorInterpreter(),
        onUnauthorized: reasons.add,
        onAccountState: report,
      ),
    );
  }

  final lock = Lock();
  final tokenStorage = _MockTokenStorage();
  final reasons = <SessionEndReason>[];
  final reports = <AccountStateReport>[];

  /// The authorization of each protected request, in the order they were sent.
  final sent = <String?>[];

  /// The authorizations whose token has expired since it was handed out.
  final expired = <String>{};

  /// Runs when a protected request was received, before its answer.
  void Function(_Harness harness)? beforeAnswer;

  /// The refresh token that was stored when each of the [reports] came.
  final refreshTokensAtReport = <String?>[];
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
  final state = _RefreshState()
    ..statusCode = statusCode
    ..connectionFails = connectionFails;
  when(() => adapter.fetch(any(), any(), any())).thenAnswer((invocation) async {
    final options = invocation.positionalArguments.first as RequestOptions;
    state.calls++;
    if (state.connectionFails) {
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
    final name = state.calls == 1 ? 'new' : 'newer';
    return ResponseBody.fromString(
      jsonEncode(
        malformed
            ? {'accessToken': 1}
            : state.statusCode == 200
            ? {
                'accessToken': '$name-access',
                'refreshToken': '$name-refresh',
                'accountRestriction': restriction,
              }
            : {
                'message': 'Unauthorized',
                'code': 401,
                'details': {
                  'type': 'silent',
                  'statusCode': 401,
                  'errorCode': errorCode,
                  ...errorDetails,
                },
              },
      ),
      state.statusCode,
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
  /// The answer of the next renewal.
  int statusCode = 200;
  bool connectionFails = false;

  int calls = 0;
  String? authorization;
  String? path;
  String? method;
  Object? body;
}

class _MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class _MockTokenStorage extends Mock implements TokenStorage {}
