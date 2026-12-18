import 'package:core/core.dart';

/// The phone number is incomplete or not a valid E.164 number:
/// found before sending, or `INVALID_PHONE_NUMBER` from the backend.
final class InvalidPhoneNumberFailure extends Failure {
  const InvalidPhoneNumberFailure({required super.source, super.details});
}
