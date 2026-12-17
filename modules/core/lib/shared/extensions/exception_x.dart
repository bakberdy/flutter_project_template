import 'package:core/api/internal/extensions.dart';
import 'package:core/api/models/api_exception.dart';
import 'package:core/domain/failures/failure.dart';
import 'package:core/shared/mappers/http_error_mapper.dart';
import 'package:core/shared/models/http_error_model.dart';
import 'package:core/utils/typedef.dart';
import 'package:dio/dio.dart';

extension ExceptionX on Exception {
  Future<Failure> toFailure({required String source}) async {
    // Generated `/v1` clients call Dio directly.
    final e = switch (this) {
      final DioException dio => dio.toApiException(),
      final other => other,
    };
    if (e is ApiException) {
      final clientFailure = _clientApiFailure(e, source);
      if (clientFailure != null) {
        return clientFailure;
      }

      // The body goes first: a 503 with a domain error code (for example
      // OTP_DELIVERY_FAILED) keeps it; any other 503 is unavailability.
      final error = _errorModel(e);
      final statusCode = e.response?.statusCode ?? 0;
      if (error != null &&
          (statusCode != 503 || error.details?.errorCode != null)) {
        return error.toFailure(source);
      }
      if (statusCode == 503) {
        return ServiceUnavailableFailure(
          source: source,
          details: const FailureDetails(statusCode: 503),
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

  HttpErrorModel? _errorModel(ApiException e) {
    final responseData = e.response?.data;
    if (responseData is! DataMap) {
      return null;
    }
    try {
      return HttpErrorModel.fromJson(responseData);
    } on Object catch (_) {
      return null;
    }
  }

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
        description.contains('failed host lookup') ||
        description.contains('host not found') ||
        description.contains('name or service not known') ||
        description.contains('nodename nor servname provided') ||
        description.contains('http status error [503]');
  }

  bool get isSecureConnectionFailure {
    final description = errorDescription;
    return description.contains('handshakeexception') ||
        description.contains('tls handshake') ||
        description.contains('certificate_verify_failed');
  }
}
