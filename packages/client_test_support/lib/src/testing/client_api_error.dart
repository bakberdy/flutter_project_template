import 'dart:io';

import 'package:core/core.dart' show FailureType;
import 'package:dio/dio.dart';

/// What the generated `/v1` clients and `ApiClient` throw for an error
/// status: a bad-response `DioException` whose body is the backend error
/// envelope (`message`, `code`, `details`). `ExceptionX.toFailure` of
/// `modules/core` turns it into a `BackendFailure` carrying [statusCode],
/// [errorCode] and the optional context values, which is what the screens
/// read (`failure.details?.errorCode`).
DioException fakeClientApiError({
  required String path,
  int statusCode = 500,
  String errorCode = 'INTERNAL_ERROR',
  String method = 'GET',
  String? message,
  FailureType type = FailureType.snackbar,
  DateTime? retryAt,
  DateTime? blockedUntil,
  int? attemptsLeft,
  String? offer,
  DateTime? deletionDueOn,
  String? statusReason,
  String? appealCaseId,
  List<({String field, String message})>? fieldErrors,
}) {
  final request = RequestOptions(path: path, method: method);
  final body = <String, Object?>{
    'message': message ?? errorCode,
    'code': statusCode,
    'details': <String, Object?>{
      'status_code': statusCode,
      'error_code': errorCode,
      'type': _typeValue(type),
      if (retryAt != null) 'retry_at': retryAt.toUtc().toIso8601String(),
      if (blockedUntil != null)
        'blocked_until': blockedUntil.toUtc().toIso8601String(),
      'attempts_left': ?attemptsLeft,
      'offer': ?offer,
      if (deletionDueOn != null)
        'deletion_due_on': deletionDueOn.toUtc().toIso8601String(),
      'status_reason': ?statusReason,
      'appeal_case_id': ?appealCaseId,
      if (fieldErrors != null)
        'field_errors': [
          for (final error in fieldErrors)
            {'field_name': error.field, 'message': error.message},
        ],
    },
  };
  return DioException.badResponse(
    statusCode: statusCode,
    requestOptions: request,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: statusCode,
      data: body,
    ),
  );
}

/// A connection error: there is no network. The failure mapping turns it
/// into a `NoConnectionFailure`, so a screen shows its offline state.
DioException fakeClientOfflineError({
  String path = '/fake/offline',
  String method = 'GET',
}) => DioException.connectionError(
  requestOptions: RequestOptions(path: path, method: method),
  reason: 'Network is unreachable',
  error: const SocketException('Network is unreachable'),
);

/// A receive timeout: the failure mapping turns it into a `TimeoutFailure`.
DioException fakeClientTimeoutError({
  String path = '/fake/timeout',
  String method = 'GET',
}) => DioException.receiveTimeout(
  timeout: const Duration(seconds: 30),
  requestOptions: RequestOptions(path: path, method: method),
);

String _typeValue(FailureType type) => switch (type) {
  FailureType.snackbar => 'snackbar',
  FailureType.banner => 'banner',
  FailureType.inline => 'inline',
  FailureType.alert => 'alert',
  FailureType.fullScreen => 'full_screen',
  FailureType.silent => 'silent',
};
