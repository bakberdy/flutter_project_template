import 'dart:io';

import 'package:core/core.dart';

/// The error of a request that found no network.
ApiException sampleOfflineError() => const ApiException(
  type: ApiExceptionType.connectionError,
  error: SocketException('Network is unreachable'),
);

/// The error of a request that got no answer in time.
ApiException sampleTimeoutError() =>
    const ApiException(type: ApiExceptionType.receiveTimeout);

/// The error of a request the server refused: [statusCode] with the stable
/// [errorCode] a screen branches on, in the error body core reads
/// (`message`, `code`, `details.status_code`, `details.error_code`).
ApiException sampleServerError({
  int statusCode = 500,
  String errorCode = 'INTERNAL_ERROR',
}) => ApiException(
  type: ApiExceptionType.badResponse,
  response: ApiResponse<Map<String, Object?>>(
    statusCode: statusCode,
    data: {
      'message': errorCode,
      'code': statusCode,
      'details': {
        'status_code': statusCode,
        'error_code': errorCode,
      },
    },
  ),
);
