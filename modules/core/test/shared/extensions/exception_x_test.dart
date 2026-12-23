import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sample_api_error_interpreter.dart';

void main() {
  group('ExceptionX.toFailure', () {
    setUp(() {
      sl.registerSingleton<ApiErrorInterpreter>(
        const SampleApiErrorInterpreter(),
      );
    });
    tearDown(sl.reset);

    test('without an interpreter only the status code is used', () async {
      await sl.reset();
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {'message': 'Nope', 'code': 409},
          statusCode: 409,
        ),
      );

      final failure = await exception.toFailure(source: 'items.save');

      expect(failure, isA<RequestFailedFailure>());
      expect(failure.details?.statusCode, 409);
    });

    test('maps non-json bad responses without throwing', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<String>(
          data: '<html>301 Moved Permanently</html>',
          statusCode: 301,
          statusMessage: 'Moved Permanently',
        ),
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<RequestFailedFailure>());
      expect(failure.source, 'auth.login');
      expect(failure.details?.statusCode, 301);
      expect(failure.details?.type, FailureType.snackbar);
    });

    test('a 401 no interpreter reads says the session is refused', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<String>(data: '', statusCode: 401),
      );

      final failure = await exception.toFailure(source: 'users.me');

      expect(failure, isA<UnauthorizedFailure>());
      expect(failure.details?.statusCode, 401);
    });

    test('maps backend json error responses', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'Invalid credentials',
            'code': 401,
            'details': {
              'statusCode': 401,
              'type': 'inline',
              'fieldErrors': [
                {'field': 'email', 'message': 'Email is invalid'},
              ],
            },
          },
          statusCode: 401,
        ),
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<BackendFailure>());
      expect((failure as BackendFailure).message, 'Invalid credentials');
      expect(failure.details?.statusCode, 401);
      expect(failure.details?.type, FailureType.inline);
      expect(
        failure.details?.fieldErrors,
        const [
          BackendFieldFailure(
            fieldName: 'email',
            message: 'Email is invalid',
          ),
        ],
      );
    });

    test('keeps the error code and context values of the envelope', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'Too many codes',
            'code': 429,
            'details': {
              'type': 'alert',
              'statusCode': 429,
              'errorCode': 'OTP_NUMBER_LIMIT_REACHED',
              'fieldErrors': null,
              'retryAt': '2026-11-27T11:00:00Z',
              'blockedUntil': '2026-11-28T00:00:00Z',
              'attemptsLeft': 2,
              'deletionDueOn': '2026-12-27',
              'statusReason': null,
            },
          },
          statusCode: 429,
        ),
      );

      final failure = await exception.toFailure(source: 'auth.sms');

      expect(failure, isA<BackendFailure>());
      expect(
        failure.details,
        FailureDetails(
          statusCode: 429,
          type: FailureType.alert,
          errorCode: 'OTP_NUMBER_LIMIT_REACHED',
          retryAt: DateTime.utc(2026, 11, 27, 11),
          blockedUntil: DateTime.utc(2026, 11, 28),
          attemptsLeft: 2,
          deletionDueOn: DateTime(2026, 12, 27),
        ),
      );
    });

    test('keeps the reason of a restriction', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'Suspended',
            'code': 403,
            'details': {
              'statusCode': 403,
              'errorCode': 'ACCOUNT_SUSPENDED',
              'blockedUntil': '2026-12-12T00:00:00Z',
              'statusReason': 'Spam',
            },
          },
          statusCode: 403,
        ),
      );

      final failure = await exception.toFailure(source: 'users.me');

      expect(failure.details?.statusReason, 'Spam');
      expect(failure.details?.blockedUntil, DateTime.utc(2026, 12, 12));
    });

    test('ignores unknown presentation types', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'Later',
            'code': 400,
            'details': {
              'type': 'toast',
              'statusCode': 400,
              'errorCode': 'SOMETHING_NEW',
            },
          },
          statusCode: 400,
        ),
      );

      final failure = await exception.toFailure(source: 'auth.sms');

      expect(failure.details?.type, FailureType.snackbar);
      expect(failure.details?.errorCode, 'SOMETHING_NEW');
    });

    test('parses a 503 body before treating it as unavailable', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'We could not send the code',
            'code': 503,
            'details': {
              'type': 'snackbar',
              'statusCode': 503,
              'errorCode': 'OTP_DELIVERY_FAILED',
            },
          },
          statusCode: 503,
        ),
      );

      final failure = await exception.toFailure(source: 'auth.sms');

      expect(failure, isA<BackendFailure>());
      expect(failure.details?.statusCode, 503);
      expect(failure.details?.errorCode, 'OTP_DELIVERY_FAILED');
    });

    test('maps a 503 envelope without an error code to unavailable', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<Map<String, dynamic>>(
          data: {
            'message': 'Service unavailable',
            'code': 503,
            'details': {'type': 'snackbar', 'statusCode': 503},
          },
          statusCode: 503,
        ),
      );

      final failure = await exception.toFailure(source: 'auth.sms');

      expect(failure, isA<ServiceUnavailableFailure>());
      expect(failure.details?.statusCode, 503);
    });

    test('maps Dio errors of generated clients', () async {
      final request = RequestOptions(path: '/auth/code/verify');
      final exception = DioException(
        requestOptions: request,
        type: DioExceptionType.badResponse,
        response: Response<Map<String, dynamic>>(
          requestOptions: request,
          statusCode: 400,
          data: const {
            'message': 'Wrong code',
            'code': 400,
            'details': {
              'type': 'inline',
              'statusCode': 400,
              'errorCode': 'OTP_CODE_INVALID',
              'attemptsLeft': 1,
            },
          },
        ),
      );

      final failure = await exception.toFailure(source: 'auth.verify');

      expect(failure, isA<BackendFailure>());
      expect(failure.details?.errorCode, 'OTP_CODE_INVALID');
      expect(failure.details?.attemptsLeft, 1);
    });

    test('maps Dio connection timeouts to timeout failures', () async {
      final exception = DioException(
        requestOptions: RequestOptions(path: '/auth/code'),
        type: DioExceptionType.connectionTimeout,
      );

      final failure = await exception.toFailure(source: 'auth.sms');

      expect(failure, isA<TimeoutFailure>());
    });

    test('maps refused backend connections to service unavailable', () async {
      const exception = ApiException(
        type: ApiExceptionType.connectionError,
        error: 'SocketException: Connection refused',
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<ServiceUnavailableFailure>());
      expect(failure.details?.statusCode, 503);
      expect(failure.details?.type, FailureType.snackbar);
    });

    test('maps unreachable networks to no connection', () async {
      const exception = ApiException(
        type: ApiExceptionType.connectionError,
        error: 'SocketException: Network is unreachable (errno = 101)',
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<NoConnectionFailure>());
      expect(failure.details?.statusCode, 0);
      expect(failure.details?.type, FailureType.snackbar);
    });

    for (final (platform, message) in [
      ('Android', 'No address associated with hostname, errno = 7'),
      ('iOS', 'nodename nor servname provided, or not known, errno = 8'),
    ]) {
      test('maps the failed host lookup of an offline $platform phone to no '
          'connection', () async {
        final exception = ApiException(
          type: ApiExceptionType.connectionError,
          error:
              "SocketException: Failed host lookup: 'api.example.com' "
              '(OS Error: $message)',
        );

        final failure = await exception.toFailure(source: 'auth.login');

        expect(failure, isA<NoConnectionFailure>());
        expect(failure.details?.statusCode, 0);
      });
    }

    test('maps reset connections to request failed', () async {
      const exception = ApiException(
        type: ApiExceptionType.connectionError,
        error: 'SocketException: Connection reset by peer',
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<RequestFailedFailure>());
      expect(failure.details?.statusCode, 0);
    });

    test('maps TLS handshake errors to secure connection failure', () async {
      const exception = ApiException(
        type: ApiExceptionType.connectionError,
        error: 'HandshakeException: CERTIFICATE_VERIFY_FAILED',
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<SecureConnectionFailure>());
    });

    test('does not assume unknown connection errors mean offline', () async {
      const exception = ApiException(
        type: ApiExceptionType.connectionError,
        error: 'XMLHttpRequest error',
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<RequestFailedFailure>());
      expect(failure.details?.statusCode, 0);
    });

    test('maps http 503 responses to service unavailable', () async {
      const exception = ApiException(
        type: ApiExceptionType.badResponse,
        response: ApiResponse<String>(
          data: '<html>503 Service Unavailable</html>',
          statusCode: 503,
          statusMessage: 'Service Unavailable',
        ),
      );

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<ServiceUnavailableFailure>());
      expect(failure.details?.statusCode, 503);
      expect(failure.details?.type, FailureType.snackbar);
    });

    test('maps format exceptions to invalid response failures', () async {
      const exception = FormatException('Invalid response');

      final failure = await exception.toFailure(source: 'auth.login');

      expect(failure, isA<InvalidResponseFailure>());
      expect(failure.source, 'auth.login');
    });

    test('maps unclassified exceptions to unknown failures', () async {
      final failure = await Exception(
        'Unexpected error',
      ).toFailure(source: 'auth.login');

      expect(failure, isA<UnknownFailure>());
      expect(failure.source, 'auth.login');
    });

    test('creates silent typed cancellation failures', () {
      final failure = Failure.requestCancelled('auth.login');

      expect(failure, isA<RequestCancelledFailure>());
      expect(failure.source, 'auth.login');
      expect(failure.details?.type, FailureType.silent);
    });
  });
}
