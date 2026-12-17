import 'package:core/core.dart';

/// `OTP_DELIVERY_FAILED`: the SMS provider could not send the code
/// (BRQ-01 A10).
final class OtpDeliveryFailedFailure extends Failure {
  const OtpDeliveryFailedFailure({required super.source, super.details});
}
