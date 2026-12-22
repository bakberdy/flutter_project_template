import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/posting_session_refresher.dart';
import '../../support/sample_api_error_interpreter.dart';

void main() {
  late _MockTokenStorage tokenStorage;
  late ApiClientFactory factory;

  setUp(() {
    tokenStorage = _MockTokenStorage();
    when(tokenStorage.getAccessToken).thenAnswer((_) async => 'access');
    when(tokenStorage.getRefreshToken).thenAnswer((_) async => 'refresh');
    when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
    when(tokenStorage.clearTokens).thenAnswer((_) async {});
    factory = ApiClientFactory(
      tokenStorage: tokenStorage,
      talker: Talker(),
      refresher: const PostingSessionRefresher(),
      sessionLock: SessionLock(),
      errors: const SampleApiErrorInterpreter(),
    );
  });

  /// Ends the session: every call, the refresh included, answers 401 with
  /// [errorCode] from a local server.
  Future<void> endSession(String errorCode) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response
        ..statusCode = 401
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'message': 'Unauthorized',
            'code': 401,
            'details': {'statusCode': 401, 'errorCode': errorCode},
          }),
        );
      await request.response.close();
    });
    final client = factory.createProtected(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    try {
      await client.get<void>('/me');
    } on Object {
      // The failure itself is not under test.
    }
  }

  Future<int> callWithStatus(
    int status, {
    Map<String, Object?>? details,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'message': 'x',
            'code': status,
            'details': {'statusCode': status, ...?details},
          }),
        );
      await request.response.close();
    });
    var told = 0;
    factory.registerServiceUnavailableHandler(() => told++);
    final client = factory.createPublic(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    try {
      await client.get<void>('/config');
    } on Object {
      // The failure itself is not under test.
    }
    return told;
  }

  group('service unavailable', () {
    test('503, 502 and 504 are reported', () async {
      expect(await callWithStatus(503), 1);
      expect(await callWithStatus(502), 1);
      expect(await callWithStatus(504), 1);
    });

    test('a single dependency being down is not', () async {
      expect(
        await callWithStatus(
          503,
          details: {'errorCode': 'DEPENDENCY_UNAVAILABLE'},
        ),
        0,
      );
    });

    test('other errors are not', () async {
      expect(await callWithStatus(500), 0);
      expect(await callWithStatus(404), 0);
    });
  });

  test('delivers the reason to the session-end handler', () async {
    final reasons = <SessionEndReason>[];
    factory.registerSessionEndHandler((reason) async => reasons.add(reason));

    await endSession('SESSION_REVOKED');

    expect(reasons, [SessionEndReason.revoked]);
  });

  test(
    'delivers a refused restricted operation to the account handler',
    () async {
      final reports = <AccountStateReport>[];
      factory.registerAccountStateHandler(
        (report) async => reports.add(report),
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        await request.drain<void>();
        request.response
          ..statusCode = 403
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'message': 'Suspended',
              'code': 403,
              'details': {
                'statusCode': 403,
                'errorCode': 'ACCOUNT_SUSPENDED',
                'statusReason': 'Spam',
              },
            }),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );

      await expectLater(client.get<void>('/items'), throwsA(isA<Object>()));

      expect(reports, [
        const AccountRestrictionReport(
          banned: false,
          statusReason: 'Spam',
          blockedOperation: true,
        ),
      ]);
    },
  );

  test(
    'a refresh of a restricted account reaches the account handler',
    () async {
      var access = 'old';
      when(tokenStorage.getAccessToken).thenAnswer((_) async => access);
      when(() => tokenStorage.saveAccessToken(any()))
          .thenAnswer((invocation) async {
            access = invocation.positionalArguments.first as String;
          });
      when(() => tokenStorage.saveRefreshToken(any())).thenAnswer((_) async {});
      final reports = <AccountStateReport>[];
      factory.registerAccountStateHandler(
        (report) async => reports.add(report),
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      server.listen((request) async {
        await request.drain<void>();
        final refresh = request.uri.path == '/session/refresh';
        final fresh = request.headers.value('authorization') == 'Bearer new';
        request.response
          ..statusCode = refresh || fresh ? 200 : 401
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(
              refresh
                  ? {
                      'accessToken': 'new',
                      'refreshToken': 'new-refresh',
                      'accountRestriction': {
                        'status': 'banned',
                        'blockedUntil': null,
                        'statusReason': 'Fraud',
                      },
                    }
                  : fresh
                  ? <String, Object?>{}
                  : {
                      'message': 'Unauthorized',
                      'code': 401,
                      'details': {
                        'statusCode': 401,
                        'errorCode': 'TOKEN_EXPIRED',
                      },
                    },
            ),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );

      await client.get<void>('/items');

      expect(reports, [
        const AccountRestrictionReport(
          banned: true,
          statusReason: 'Fraud',
        ),
      ]);
    },
  );

  test('a request that carries secrets is not logged', () async {
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    final logged = ApiClientFactory(
      tokenStorage: tokenStorage,
      talker: talker,
      refresher: const PostingSessionRefresher(),
      sessionLock: SessionLock(),
      errors: const SampleApiErrorInterpreter(),
    );
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      await request.drain<void>();
      request.response.headers.contentType = ContentType.json;
      request.response.write('{"access_token":"fresh-secret"}');
      await request.response.close();
    });
    final client = logged.createPublic(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );

    await client.post<Map<String, dynamic>>(
      '/token',
      data: {'refresh_token': 'old-secret'},
      options: const ApiOptions(
        extra: {ApiConstants.sensitiveRequestExtra: true},
      ),
    );
    await client.get<Map<String, dynamic>>('/items');

    final log = talker.history
        .map((entry) => entry.generateTextMessage())
        .join('\n');
    expect(log, contains('/items'));
    expect(log, isNot(contains('/token')));
    expect(log, isNot(contains('old-secret')));
  });

  test('unregister removes only the identical handler', () async {
    final first = <SessionEndReason>[];
    final second = <SessionEndReason>[];
    Future<void> firstHandler(SessionEndReason reason) async =>
        first.add(reason);
    Future<void> secondHandler(SessionEndReason reason) async =>
        second.add(reason);
    factory
      ..registerSessionEndHandler(firstHandler)
      ..unregisterSessionEndHandler(secondHandler);

    await endSession('SESSION_REVOKED');
    expect(first, hasLength(1));

    factory.unregisterSessionEndHandler(firstHandler);
    await endSession('SESSION_REVOKED');
    expect(first, hasLength(1));
  });
}

class _MockTokenStorage extends Mock implements TokenStorage {}
