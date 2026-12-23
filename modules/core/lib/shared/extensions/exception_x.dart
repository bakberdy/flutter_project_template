import 'package:core/api/errors/api_error_interpreter.dart';
import 'package:core/api/errors/status_api_error_interpreter.dart';
import 'package:core/api/internal/extensions.dart';
import 'package:core/api/models/api_exception.dart';
import 'package:core/di/injection.dart';
import 'package:core/domain/failures/failure.dart';
import 'package:dio/dio.dart';

extension ExceptionX on Exception {
  /// The failure this exception stands for. An error answer is read by the
  /// [ApiErrorInterpreter] the app registered; without one only the status
  /// code is used.
  Future<Failure> toFailure({required String source}) async {
    // A data source may call Dio directly.
    final e = switch (this) {
      final DioException dio => dio.toApiException(),
      final other => other,
    };
    if (e is ApiException) {
      final clientFailure = _clientApiFailure(e, source);
      if (clientFailure != null) {
        return clientFailure;
      }

      final response = e.response;
      if (response != null) {
        final answered = _interpreter.failureOf(response, source: source);
        if (answered != null) return answered;
      }
      final statusCode = response?.statusCode ?? 0;
      if (statusCode == 503) {
        return ServiceUnavailableFailure(
          source: source,
          details: const FailureDetails(statusCode: 503),
        );
      }
      // The session is over, or the server does not accept it.
      if (statusCode == 401) {
        return UnauthorizedFailure(
          source: source,
          details: const FailureDetails(statusCode: 401),
        );
      }
      return RequestFailedFailure(
        source: source,
        details: FailureDetails(statusCode: statusCode),
      );
    }
    if (e is FormatException || e is TypeError) {
      return InvalidResponseFailure(source: source);
    }
    return UnknownFailure(source: source);
  }

  ApiErrorInterpreter get _interpreter => sl.isRegistered<ApiErrorInterpreter>()
      ? sl<ApiErrorInterpreter>()
      : const StatusApiErrorInterpreter();

  Failure? _clientApiFailure(ApiException e, String source) {
    return switch (e.type) {
      ApiExceptionType.connectionError when e.isNoConnection =>
        NoConnectionFailure(
          source: source,
          details: const FailureDetails(statusCode: 0),
        ),
      ApiExceptionType.connectionError when e.isServiceUnavailable =>
        ServiceUnavailableFailure(
          source: source,
          details: const FailureDetails(statusCode: 503),
        ),
      ApiExceptionType.connectionError when e.isSecureConnectionFailure =>
        SecureConnectionFailure(source: source),
      ApiExceptionType.connectionError => RequestFailedFailure(
        source: source,
        details: const FailureDetails(statusCode: 0),
      ),
      ApiExceptionType.connectionTimeout ||
      ApiExceptionType.receiveTimeout ||
      ApiExceptionType.sendTimeout => TimeoutFailure(
        source: source,
        details: const FailureDetails(statusCode: 503),
      ),
      ApiExceptionType.badCertificate => SecureConnectionFailure(
        source: source,
      ),
      ApiExceptionType.unknown => UnknownFailure(source: source),
      ApiExceptionType.cancel || ApiExceptionType.badResponse => null,
    };
  }
}

extension _ApiExceptionConnectionFailureX on ApiException {
  String get errorDescription => error.toString().toLowerCase();

  bool get isNoConnection {
    final description = errorDescription;
    return description.contains('network is unreachable') ||
        description.contains('network is down') ||
        description.contains('no route to host') ||
        // A phone without a connection cannot resolve the host: this is what
        // Android and iOS report when they are offline.
        description.contains('failed host lookup') ||
        description.contains('host not found') ||
        description.contains('name or service not known') ||
        description.contains('nodename nor servname provided') ||
        description.contains('not connected to the internet') ||
        description.contains('internet connection appears to be offline') ||
        description.contains('errno = 51') ||
        description.contains('errno = 101') ||
        description.contains('error 10050') ||
        description.contains('error 10051') ||
        description.contains('error 10065');
  }

  bool get isServiceUnavailable {
    final description = errorDescription;
    return description.contains('connection refused') ||
        description.contains('http status error [503]');
  }

  bool get isSecureConnectionFailure {
    final description = errorDescription;
    return description.contains('handshakeexception') ||
        description.contains('tls handshake') ||
        description.contains('certificate_verify_failed');
  }
}
