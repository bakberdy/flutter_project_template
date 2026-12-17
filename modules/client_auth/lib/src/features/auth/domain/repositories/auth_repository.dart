import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:core/core.dart';

/// Sign-in by phone number and SMS code (BRQ-01 S3) or by an Apple /
/// Google identity (S4). A sign-in stores the tokens before it returns.
abstract interface class AuthRepository {
  /// Sends a sign-in code to [phone] (`auth_request_sms_code`).
  FutureEither<SmsCodeRequest> requestSmsCode(PhoneNumber phone);

  /// Verifies the code (`auth_verify_sms_code`).
  FutureEither<SignInOutcome> verifySmsCode(VerifySmsCodeParams params);

  /// Exchanges an Apple identity token (`auth_sign_in_with_apple`).
  FutureEither<SignInOutcome> signInWithApple(AppleCredential credential);

  /// Exchanges a Google ID token (`auth_sign_in_with_google`).
  FutureEither<SignInOutcome> signInWithGoogle(String idToken);
}
