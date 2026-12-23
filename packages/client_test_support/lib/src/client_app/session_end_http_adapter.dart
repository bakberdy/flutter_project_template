import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// An HTTP adapter that refuses every request with [status] (401 by default)
/// and the backend error
/// envelope of [errorCode] (`SESSION_EXPIRED`, `SESSION_REVOKED`,
/// `REFRESH_TOKEN_INVALID`), so the real `AuthInterceptor` of the app ends the
/// session the way a server does.
class SessionEndHttpAdapter implements HttpClientAdapter {
  SessionEndHttpAdapter(
    this.errorCode, {
    this.status = 401,
    this.details = const {},
  });

  final String errorCode;

  /// The HTTP status of every answer.
  final int status;

  /// What the `details` of the envelope hold beside the error code (for
  /// example `statusReason`, `blockedUntil`, `deletionDueOn`).
  final Map<String, Object?> details;

  /// How many requests reached the adapter.
  int requests = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    final body = jsonEncode({
      'message': errorCode,
      'code': status,
      'details': {
        'statusCode': status,
        'errorCode': errorCode,
        'type': 'none',
        ...details,
      },
    });
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
