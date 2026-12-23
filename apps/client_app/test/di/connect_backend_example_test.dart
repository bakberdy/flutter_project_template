import 'dart:convert';
import 'dart:io';

import 'package:client_app/di/connect_backend_example.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_test_support/src/core/sample/sample_session_refresher.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokens extends Mock implements TokenStorage {}

/// The sample data source the example replaces; never asked.
class _MockAppConfigSource extends Mock implements AppConfigRemoteDataSource {}

/// No user is signed in: no token is stored.
TokenStorage _noTokens() {
  final tokens = _MockTokens();
  when(tokens.getAccessToken).thenAnswer((_) async => null);
  when(tokens.getRefreshToken).thenAnswer((_) async => null);
  when(tokens.containsRefreshToken).thenAnswer((_) async => false);
  return tokens;
}

/// The worked example of "Connect your backend": the app configuration read
/// from a server. The server here is a stub on the loopback address.
void main() {
  late HttpServer server;
  late GetIt container;
  late List<String> requested;
  var answer = <String, dynamic>{};
  var status = 200;

  setUp(() async {
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);
    requested = [];
    status = 200;
    answer = {};
    server = (await HttpServer.bind(InternetAddress.loopbackIPv4, 0))
      ..listen((request) async {
        await request.drain<void>();
        requested.add('${request.method} ${request.uri.path}');
        request.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(answer));
        await request.response.close();
      });
    final factory = ApiClientFactory(
      tokenStorage: _noTokens(),
      talker: Talker(),
      refresher: SampleSessionRefresher(),
      sessionLock: Lock(),
      errors: const StatusApiErrorInterpreter(),
      headersProviders: () => const [],
    );
    container = GetIt.asNewInstance()
      ..registerSingleton<ApiClient>(
        factory.createPublic(
          config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
        ),
        instanceName: 'publicApiClient',
      )
      ..registerSingleton<AppConfigRemoteDataSource>(_MockAppConfigSource());
    await useHttpAppConfig(container);
  });

  tearDown(() async {
    await server.close(force: true);
    await container.reset();
  });

  test('the HTTP data source takes the place of the sample', () {
    expect(
      container<AppConfigRemoteDataSource>(),
      isA<HttpAppConfigRemoteDataSource>(),
    );
  });

  test('it reads the version gate and the maintenance notice', () async {
    answer = {
      'version_gate': {
        'kind': 'required',
        'latest_version': '2.0.0',
        'store_url': 'https://store.example/app',
      },
      'maintenance': {
        'starts_at': '2026-03-01T10:00:00Z',
        'ends_at': '2026-03-01T12:00:00Z',
      },
    };

    final config = await _read(container);

    expect(requested, ['GET /app-config']);
    expect(config.versionGate?.kind, AppUpdateKind.mandatory);
    expect(config.versionGate?.latestVersion, '2.0.0');
    expect(config.versionGate?.storeUrl, 'https://store.example/app');
    expect(config.maintenance?.startsAt, DateTime.utc(2026, 3, 1, 10));
    expect(config.maintenance?.endsAt, DateTime.utc(2026, 3, 1, 12));
  });

  test('both blocks are optional', () async {
    final config = await _read(container);

    expect(config.versionGate, isNull);
    expect(config.maintenance, isNull);
  });

  test('an answer that cannot be read is a format error', () async {
    answer = {
      'version_gate': {'kind': 'sometimes', 'latest_version': '2.0.0'},
    };

    await expectLater(_read(container), throwsFormatException);
  });

  test('a refused request is an API exception', () async {
    status = 500;

    await expectLater(_read(container), throwsA(isA<ApiException>()));
  });
}

Future<AppConfigModel> _read(GetIt container) =>
    container<AppConfigRemoteDataSource>().getConfig();
