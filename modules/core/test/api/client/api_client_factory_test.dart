import 'dart:async';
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
      sessionLock: Lock(),
      errors: const SampleApiErrorInterpreter(),
      headersProviders: () => const [],
    );
  });

  /// Ends the session: every call, the refresh included, answers 401 with
  /// [errorCode] from a local server. [listen] starts to listen to the client
  /// before the call.
  Future<void> endSession(
    String errorCode, {
    required FutureOr<void> Function(ApiClient client) listen,
  }) async {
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
    await listen(client);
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
    final client = factory.createPublic(
      config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    client.reports.listen((report) {
      if (report is ServiceUnavailableReport) told++;
    });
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

  test('reports the end of the session with its reason', () async {
    final reports = <ApiReport>[];

    await endSession(
      'SESSION_REVOKED',
      listen: (client) => client.reports.listen(reports.add),
    );

    expect(reports, const [SessionEndedReport(SessionEndReason.revoked)]);
  });

  test(
    'reports a refused operation of a restricted account',
    () async {
      final reports = <AccountStateReport>[];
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
      client.reports.listen((report) {
        if (report is AccountStateApiReport) reports.add(report.report);
      });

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
      client.reports.listen((report) {
        if (report is AccountStateApiReport) reports.add(report.report);
      });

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
      sessionLock: Lock(),
      errors: const SampleApiErrorInterpreter(),
      headersProviders: () => const [],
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

  test('everyone who listens hears a report, until they cancel', () async {
    final first = <ApiReport>[];
    final second = <ApiReport>[];
    late int interceptors;

    await endSession(
      'SESSION_REVOKED',
      listen: (client) async {
        interceptors = client.dio.interceptors.length;
        client.reports.listen(first.add);
        final cancelled = client.reports.listen(second.add);
        expect(client.dio.interceptors, hasLength(interceptors + 2));
        await cancelled.cancel();
        expect(client.dio.interceptors, hasLength(interceptors + 1));
      },
    );

    expect(first, const [SessionEndedReport(SessionEndReason.revoked)]);
    expect(second, isEmpty);
  });

  test(
    'a listener that fails disturbs neither the request nor the others',
    () async {
      final uncaught = <Object>[];
      final heard = <ApiReport>[];

      await runZonedGuarded(
        () => endSession(
          'SESSION_REVOKED',
          listen: (client) {
            client.reports.listen((_) => throw StateError('listener'));
            client.reports.listen(heard.add);
          },
        ),
        (error, _) => uncaught.add(error),
      );

      expect(uncaught, [isA<StateError>()]);
      expect(heard, const [SessionEndedReport(SessionEndReason.revoked)]);
    },
  );

  test('every request reads the header providers anew', () async {
    final providers = <ApiRequestHeadersProvider>[];
    final language = _MockHeadersProvider();
    when(language.headers).thenAnswer((_) async => {'x-language': 'kk'});
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final languages = <String?>[];
    server.listen((request) async {
      languages.add(request.headers.value('x-language'));
      await request.response.close();
    });
    final client =
        ApiClientFactory(
          tokenStorage: tokenStorage,
          talker: Talker(settings: TalkerSettings(enabled: false)),
          refresher: const PostingSessionRefresher(),
          sessionLock: Lock(),
          errors: const SampleApiErrorInterpreter(),
          headersProviders: () => providers,
        ).createPublic(
          config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
        );

    await client.get<void>('/config');
    providers.add(language);
    await client.get<void>('/config');

    expect(languages, [null, 'kk']);
  });
}

class _MockHeadersProvider extends Mock implements ApiRequestHeadersProvider {}

class _MockTokenStorage extends Mock implements TokenStorage {}
