import 'dart:convert';
import 'dart:io';

import 'package:client_app/di/dummy_json_api_error_interpreter.dart';
import 'package:client_app/di/dummy_json_session_refresher.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

ApiResponse<dynamic> _answer(int status, [Object? data]) =>
    ApiResponse<dynamic>(statusCode: status, data: data);

void main() {
  group('DummyJsonApiErrorInterpreter', () {
    const interpreter = DummyJsonApiErrorInterpreter();

    test('a refused sign-in gets the INVALID_CREDENTIALS code', () {
      final failure = interpreter.failureOf(
        _answer(400, {'message': 'Invalid credentials'}),
        source: 'test',
      );

      expect(failure, isA<BackendFailure>());
      expect(failure?.details?.errorCode, 'INVALID_CREDENTIALS');
      expect(failure?.details?.statusCode, 400);
    });

    test('any other message is a backend failure without a code', () {
      final failure = interpreter.failureOf(
        _answer(401, {'message': 'Invalid/Expired Token!'}),
        source: 'test',
      );

      expect(failure, isA<BackendFailure>());
      expect(failure?.details?.errorCode, isNull);
      expect(failure?.details?.statusCode, 401);
    });

    test('an answer without a message is left to the status code', () {
      expect(
        interpreter.failureOf(_answer(400, {'x': 1}), source: 'test'),
        isNull,
      );
      expect(
        interpreter.failureOf(_answer(500, 'oops'), source: 'test'),
        isNull,
      );
    });

    test('502, 503 and 504 mean the service is unavailable', () {
      for (final status in [502, 503, 504]) {
        expect(interpreter.isServiceUnavailable(_answer(status)), isTrue);
        expect(
          interpreter.failureOf(_answer(status, {'message': 'x'}), source: 't'),
          isNull,
        );
      }
      expect(interpreter.isServiceUnavailable(_answer(500)), isFalse);
    });

    test('a refused session always expired, no account state is read', () {
      expect(interpreter.sessionEndReasonOf(null), SessionEndReason.expired);
      expect(interpreter.accountStateOf(_answer(403)), isNull);
    });
  });

  group('DummyJsonSessionRefresher', () {
    late HttpServer server;
    late Dio dio;
    late List<Map<String, dynamic>> bodies;
    var status = 200;
    Object answer = <String, dynamic>{};

    setUp(() async {
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      bodies = [];
      status = 200;
      answer = {'accessToken': 'new-access', 'refreshToken': 'new-refresh'};
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        final text = await utf8.decoder.bind(request).join();
        bodies.add({
          'path': request.uri.path,
          'body': jsonDecode(text),
        });
        request.response
          ..statusCode = status
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(answer));
        await request.response.close();
      });
      dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    });

    tearDown(() async {
      dio.close(force: true);
      await server.close(force: true);
    });

    test('posts the refresh token and returns the new pair', () async {
      final session = await const DummyJsonSessionRefresher().refresh(
        dio: dio,
        refreshToken: 'old-refresh',
      );

      expect(session.accessToken, 'new-access');
      expect(session.refreshToken, 'new-refresh');
      expect(bodies.single['path'], '/auth/refresh');
      expect(bodies.single['body'], {
        'refreshToken': 'old-refresh',
        'expiresInMins': 30,
      });
    });

    test('an answer without tokens is a format error', () async {
      answer = {'accessToken': 'only-access'};

      await expectLater(
        const DummyJsonSessionRefresher().refresh(
          dio: dio,
          refreshToken: 'old-refresh',
        ),
        throwsFormatException,
      );
    });

    test('a refused refresh throws the DioException of the call', () async {
      status = 401;
      answer = {'message': 'Invalid/Expired Token!'};

      await expectLater(
        const DummyJsonSessionRefresher().refresh(
          dio: dio,
          refreshToken: 'old-refresh',
        ),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'status',
            401,
          ),
        ),
      );
    });
  });
}
