import 'dart:convert';
import 'dart:io';

import 'package:client_auth/client_auth.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_password_auth_data_source.dart';
import 'package:client_auth/src/features/auth/data/repositories/password_auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/repositories/password_auth_repository.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockDeviceInfo extends Mock implements DeviceInfoService {}

class _MockSampleWorld extends Mock implements SampleWorld {}

/// The HTTP data source against a stub server on the loopback address, and
/// the sample one that stands in for it offline.
void main() {
  group('HttpPasswordAuthRemoteDataSource', () {
    late HttpServer server;
    late GetIt container;
    late List<String> requested;
    late Map<String, dynamic>? sentBody;
    var answer = <String, dynamic>{};
    var status = 200;

    setUp(() async {
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      requested = [];
      sentBody = null;
      status = 200;
      answer = {};
      final bound = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server = bound;
      bound.listen((request) async {
        final body = await utf8.decoder.bind(request).join();
        requested.add('${request.method} ${request.uri.path}');
        sentBody = body.isEmpty
            ? null
            : jsonDecode(body) as Map<String, dynamic>;
        request.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(answer));
        await request.response.close();
      });
      final factory = ApiClientFactory(
        tokenStorage: _MockTokenStorage(),
        talker: Talker(),
        refresher: SampleSessionRefresher(),
        errors: const StatusApiErrorInterpreter(),
      );
      final storage = _MockTokenStorage();
      final sample = SamplePasswordAuthDataSource(
        SampleAccounts(_MockSampleWorld()),
      );
      container = GetIt.asNewInstance()
        ..registerSingleton<ApiClient>(
          factory.createPublic(
            config: ApiConfig(baseUrl: 'http://127.0.0.1:${server.port}'),
          ),
          instanceName: 'publicApiClient',
        )
        ..registerSingleton<TokenStorage>(storage)
        ..registerSingleton<DeviceInfoService>(_MockDeviceInfo())
        ..registerSingleton<PasswordAuthRemoteDataSource>(sample)
        ..registerSingleton<PasswordAuthRepository>(
          PasswordAuthRepositoryImpl(sample, storage, _MockDeviceInfo()),
        );
      await useHttpPasswordAuth(container);
    });

    tearDown(() async {
      await server.close(force: true);
      await container.reset();
    });

    test('it takes the place of the sample, repository included', () {
      expect(
        container<PasswordAuthRemoteDataSource>(),
        isA<HttpPasswordAuthRemoteDataSource>(),
      );
      expect(
        container<PasswordAuthRepository>(),
        isA<PasswordAuthRepositoryImpl>(),
      );
    });

    test('posts the credentials and reads the tokens and the id', () async {
      answer = {
        'accessToken': 'access',
        'refreshToken': 'refresh',
        'id': 1,
        'username': 'emilys',
      };

      final result = await container<PasswordAuthRemoteDataSource>().signIn(
        username: 'emilys',
        password: 'emilyspass',
      );

      expect(requested, ['POST /auth/login']);
      expect(sentBody, {
        'username': 'emilys',
        'password': 'emilyspass',
        'expiresInMins': 30,
      });
      expect(result.userId, '1');
      expect(
        result.tokens,
        const SessionTokens(accessToken: 'access', refreshToken: 'refresh'),
      );
    });

    test('an answer without tokens is a format error', () async {
      answer = {'id': 1};

      await expectLater(
        container<PasswordAuthRemoteDataSource>().signIn(
          username: 'emilys',
          password: 'emilyspass',
        ),
        throwsFormatException,
      );
    });

    test('a refused sign-in is an API exception', () async {
      status = 400;
      answer = {'message': 'Invalid credentials'};

      await expectLater(
        container<PasswordAuthRemoteDataSource>().signIn(
          username: 'emilys',
          password: 'wrong',
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('SamplePasswordAuthDataSource', () {
    late SamplePasswordAuthDataSource source;

    setUp(() {
      final world = _MockSampleWorld();
      when(() => world.current).thenReturn(null);
      source = SamplePasswordAuthDataSource(SampleAccounts(world));
    });

    test('the sample pair signs in to the active account', () async {
      final result = await source.signIn(
        username: SamplePasswordAuthDataSource.username,
        password: SamplePasswordAuthDataSource.password,
      );

      expect(result.userId, 'user-active');
      expect(result.tokens.accessToken, isNotEmpty);
    });

    test('any other pair is refused with INVALID_CREDENTIALS', () async {
      await expectLater(
        source.signIn(username: 'sample', password: 'wrong'),
        throwsA(
          isA<ApiException>().having(
            (error) => (error.response?.data as Map)['details'],
            'details',
            containsPair('errorCode', 'INVALID_CREDENTIALS'),
          ),
        ),
      );
    });
  });
}
