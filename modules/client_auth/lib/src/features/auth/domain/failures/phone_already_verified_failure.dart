import 'package:core/core.dart';

/// `PHONE_ALREADY_VERIFIED`: the account has a verified phone already;
/// the gate treats it as verified.
final class PhoneAlreadyVerifiedFailure extends Failure {
  const PhoneAlreadyVerifiedFailure({required super.source, super.details});
}
