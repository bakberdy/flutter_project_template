import 'package:core/core.dart';

/// No code is sent until [retryAt] (BRQ-01 R7, R8, A11, AC7).
sealed class OtpLimitFailure extends Failure {
  const OtpLimitFailure({
    required this.retryAt,
    required super.source,
    super.details,
  });

  /// The exact time a new code may be requested (`details.retry_at`).
  final DateTime retryAt;

  @override
  List<Object?> get props => [...super.props, retryAt];
}

/// `OTP_NUMBER_LIMIT_REACHED`: 5 codes for this number within an hour.
final class OtpNumberLimitReachedFailure extends OtpLimitFailure {
  const OtpNumberLimitReachedFailure({
    required super.retryAt,
    required super.source,
    super.details,
  });
}

/// `OTP_DEVICE_LIMIT_REACHED`: 10 code requests from this device within an
/// hour.
final class OtpDeviceLimitReachedFailure extends OtpLimitFailure {
  const OtpDeviceLimitReachedFailure({
    required super.retryAt,
    required super.source,
    super.details,
  });
}

/// `OTP_RESEND_TOO_EARLY`: a new code was asked for within 60 s.
final class OtpResendTooEarlyFailure extends OtpLimitFailure {
  const OtpResendTooEarlyFailure({
    required super.retryAt,
    required super.source,
    super.details,
  });
}
