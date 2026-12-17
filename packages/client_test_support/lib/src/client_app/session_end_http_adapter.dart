import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// An HTTP adapter that refuses every request with [status] (401 by default)
/// and the backend error
/// envelope of [errorCode] (`SESSION_EXPIRED`, `SESSION_REVOKED`,
/// `REFRESH_TOKEN_INVALID`), so the real `AuthInterceptor` of the app ends the
/// session the way a server does (BRQ-01 A18, A19; Story 101.5).
class SessionEndHttpAdapter implements HttpClientAdapter {
  SessionEndHttpAdapter(this.errorCode, {this.status = 401});

  final String errorCode;

  /// The HTTP status of every answer.
  final int status;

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
        'status_code': status,
        'error_code': errorCode,
        'type': 'none',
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
