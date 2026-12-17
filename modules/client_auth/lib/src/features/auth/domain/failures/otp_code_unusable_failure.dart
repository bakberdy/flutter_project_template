import 'package:core/core.dart';

/// The code can no longer be verified; a new one has to be requested
/// (BRQ-01 A8, A9).
sealed class OtpCodeUnusableFailure extends Failure {
  const OtpCodeUnusableFailure({required super.source, super.details});
}

/// `OTP_CODE_INVALIDATED`: the third wrong attempt invalidated the code.
final class OtpCodeInvalidatedFailure extends OtpCodeUnusableFailure {
  const OtpCodeInvalidatedFailure({required super.source, super.details});
}

/// `OTP_CODE_EXPIRED`: the code's 5 minutes are over.
final class OtpCodeExpiredFailure extends OtpCodeUnusableFailure {
  const OtpCodeExpiredFailure({required super.source, super.details});
}

/// `OTP_REQUEST_NOT_FOUND`: the code request is unknown or already used.
final class OtpRequestNotFoundFailure extends OtpCodeUnusableFailure {
  const OtpRequestNotFoundFailure({required super.source, super.details});
}
