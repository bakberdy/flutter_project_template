import 'dart:io';

import 'package:dio/dio.dart';

/// The exception a refused request throws: a bad-response `DioException`
/// whose body is the error envelope `core` reads (`message`, `code`,
/// `details.error_code`). A sample data source throws it so the screens
/// meet the same failures a server would cause.
DioException sampleApiError({
  required String path,
  required int statusCode,
  required String errorCode,
  String method = 'POST',
  DateTime? retryAt,
  int? attemptsLeft,
  DateTime? deletionDueOn,
}) {
  final request = RequestOptions(path: path, method: method);
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: <String, Object?>{
        'message': errorCode,
        'code': statusCode,
        'details': <String, Object?>{
          'status_code': statusCode,
          'error_code': errorCode,
          'type': 'snackbar',
          if (retryAt != null) 'retry_at': retryAt.toUtc().toIso8601String(),
          'attempts_left': ?attemptsLeft,
          if (deletionDueOn != null)
            'deletion_due_on': deletionDueOn.toUtc().toIso8601String(),
        },
      },
    ),
  );
}

/// A connection error: the screens show their offline state.
DioException sampleOfflineError(String path) => DioException.connectionError(
  requestOptions: RequestOptions(path: path),
  reason: 'Network is unreachable',
  error: const SocketException('Network is unreachable'),
);

/// A receive timeout.
DioException sampleTimeoutError(String path) => DioException.receiveTimeout(
  timeout: const Duration(seconds: 30),
  requestOptions: RequestOptions(path: path),
);
