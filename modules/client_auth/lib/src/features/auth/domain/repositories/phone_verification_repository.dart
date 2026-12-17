import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// Verifying the phone of a signed-in Apple / Google account before its
/// first join or publication (BRQ-01 R6, A12).
abstract interface class PhoneVerificationRepository {
  /// Sends a code to [phone] (`auth_request_phone_verification_code`).
  FutureEither<SmsCodeRequest> requestCode(PhoneNumber phone);

  /// Verifies the code (`auth_verify_phone`).
  FutureEither<PhoneVerificationOutcome> verify(VerifySmsCodeParams params);

  /// Moves this identity to the owner of the number
  /// (`auth_confirm_account_link`) and stores that account's tokens
  /// before it returns.
  FutureEither<Unit> confirmLink(String linkToken);
}
