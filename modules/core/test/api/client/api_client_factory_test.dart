import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  late _MockTokenStorage tokenStorage;
  late ApiClientFactory factory;

  setUp(() {
    tokenStorage = _MockTokenStorage();
    when(tokenStorage.getAccessToken).thenAnswer((_) async => 'access');
    when(tokenStorage.getRefreshToken).thenAnswer((_) async => 'refresh');
    when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
    when(tokenStorage.clearTokens).thenAnswer((_) async {});
    factory = ApiClientFactory(tokenStorage: tokenStorage, talker: Talker());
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
            'details': {'status_code': 401, 'error_code': errorCode},
          }),
        );
      await request.response.close();
    });
    final client = factory.createProtected(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    try {
      await client.get<void>('/v1/users/me');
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
            'details': {'status_code': status, ...?details},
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
      await client.get<void>('/v1/app-config');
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
          details: {'error_code': 'DEPENDENCY_UNAVAILABLE'},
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
                'status_code': 403,
                'error_code': 'ACCOUNT_SUSPENDED',
                'status_reason': 'Spam',
              },
            }),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );

      await expectLater(client.get<void>('/v1/events'), throwsA(isA<Object>()));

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
        final refresh = request.uri.path == '/v1/auth/refresh';
        final fresh = request.headers.value('authorization') == 'Bearer new';
        request.response
          ..statusCode = refresh || fresh ? 200 : 401
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode(
              refresh
                  ? {
                      'tokens': {
                        'access_token': 'new',
                        'refresh_token': 'new-refresh',
                      },
                      'consent_required': false,
                      'session_scope': 'account_restricted',
                      'account_restriction': {
                        'status': 'banned',
                        'blocked_until': null,
                        'status_reason': 'Fraud',
                        'appeal_case_id': 'case-9',
                      },
                    }
                  : fresh
                  ? <String, Object?>{}
                  : {
                      'message': 'Unauthorized',
                      'code': 401,
                      'details': {
                        'status_code': 401,
                        'error_code': 'TOKEN_EXPIRED',
                      },
                    },
            ),
          );
        await request.response.close();
      });
      final client = factory.createProtected(
        config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
      );

      await client.get<void>('/v1/events');

      expect(reports, [
        const AccountRestrictionReport(
          banned: true,
          statusReason: 'Fraud',
          appealCaseId: 'case-9',
        ),
      ]);
    },
  );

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

  test('a throwing handler still reaches the legacy handler', () async {
    var legacyCalls = 0;
    factory
      ..registerSessionEndHandler((_) async => throw StateError('boom'))
      ..registerUnauthorizedHandler(() async => legacyCalls++);

    await endSession('SESSION_EXPIRED');

    expect(legacyCalls, 1);
  });
}

class _MockTokenStorage extends Mock implements TokenStorage {}
