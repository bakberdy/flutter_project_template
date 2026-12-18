import 'package:core/domain/failures/field_failure.dart';
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({
    required this.source,
    this.details,
  });

  factory Failure.requestCancelled(String source) => RequestCancelledFailure(
    source: source,
    details: const FailureDetails(statusCode: 0, type: FailureType.silent),
  );

  final String source;
  final FailureDetails? details;

  @override
  List<Object?> get props => [source, details];
}

final class BackendFailure extends Failure {
  const BackendFailure({
    required super.source,
    required this.message,
    super.details,
  });

  final String message;

  @override
  List<Object?> get props => [...super.props, message];
}

final class NoConnectionFailure extends Failure {
  const NoConnectionFailure({
    required super.source,
    super.details,
  });
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure({
    required super.source,
    super.details,
  });
}

final class ServiceUnavailableFailure extends Failure {
  const ServiceUnavailableFailure({
    required super.source,
    super.details,
  });
}

final class SecureConnectionFailure extends Failure {
  const SecureConnectionFailure({
    required super.source,
    super.details,
  });
}

final class InvalidResponseFailure extends Failure {
  const InvalidResponseFailure({
    required super.source,
    super.details,
  });
}

final class RequestFailedFailure extends Failure {
  const RequestFailedFailure({
    required super.source,
    super.details,
  });
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    required super.source,
    super.details,
  });
}

final class RequestCancelledFailure extends Failure {
  const RequestCancelledFailure({
    required super.source,
    super.details,
  });
}

final class UnknownFailure extends Failure {
  const UnknownFailure({
    required super.source,
    super.details,
  });
}

/// What a backend error says about a failure, besides its message: how to
/// present it, the stable [errorCode] clients branch on (never on message
/// text) and the context values some errors carry. The app's
/// `ApiErrorInterpreter` fills it from the answer.
class FailureDetails extends Equatable {
  const FailureDetails({
    required this.statusCode,
    this.fieldErrors,
    this.type = FailureType.snackbar,
    this.errorCode,
    this.retryAt,
    this.blockedUntil,
    this.attemptsLeft,
    this.deletionDueOn,
    this.statusReason,
  });

  final int statusCode;
  final List<FieldFailure>? fieldErrors;
  final FailureType type;

  /// Stable domain error code, for example `OTP_CODE_INVALID`.
  final String? errorCode;

  /// When the action may be retried (OTP limits, rate limits, cooldowns).
  final DateTime? retryAt;

  /// End of a suspension or block.
  final DateTime? blockedUntil;

  /// Attempts left after a wrong code.
  final int? attemptsLeft;

  /// Date the account will be deleted (a calendar date, no time).
  final DateTime? deletionDueOn;

  /// The localized reason of a suspension or ban.
  final String? statusReason;

  @override
  List<Object?> get props => [
    statusCode,
    fieldErrors,
    type,
    errorCode,
    retryAt,
    blockedUntil,
    attemptsLeft,
    deletionDueOn,
    statusReason,
  ];
}

enum FailureType {
  //info
  snackbar,

  //warning
  banner,
  inline,

  //critical
  alert,
  fullScreen,

  //no need to show
  silent,
}
