import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_result_model/sign_in_result_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';

/// The operations of signing in, which need no session.
///
/// A real implementation calls the server and returns what it answers. A
/// refused request throws an `Exception` (an `ApiException` or a
/// `DioException`) that carries the server's error code in the error
/// envelope read by `core` (`details.error_code`). The sign-in repositories
/// map these codes to typed failures:
///
/// - [requestSmsCode]: `INVALID_PHONE_NUMBER`, `OTP_RESEND_TOO_EARLY`,
///   `OTP_NUMBER_LIMIT_REACHED`, `OTP_DEVICE_LIMIT_REACHED` (the last three
///   with the time the request may be repeated) and `OTP_DELIVERY_FAILED`;
/// - [verifySmsCode]: `OTP_REQUEST_NOT_FOUND`, `OTP_CODE_INVALID` (with the
///   attempts left), `OTP_CODE_INVALIDATED`, `OTP_CODE_EXPIRED` and
///   `ACCOUNT_DELETION_PENDING` (with the deletion date);
/// - the provider sign-ins: `PROVIDER_UNAVAILABLE`, `PROVIDER_TOKEN_INVALID`
///   and `ACCOUNT_DELETION_PENDING`.
///
/// A restricted (suspended or banned) account still signs in: the answer
/// carries the restriction.
abstract interface class AuthRemoteDataSource {
  /// Sends a code by SMS to [phone] (E.164, for example `+15550000000`).
  Future<SmsCodeRequestModel> requestSmsCode(String phone);

  /// Checks the code of the request [otpRequestId]. A phone with an account
  /// signs in; any other starts a registration. A code is used once.
  Future<SignInResultModel> verifySmsCode({
    required String otpRequestId,
    required String code,
    required DeviceDescriptionModel device,
  });

  /// Signs in with the identity token of Apple and the raw [nonce] it was
  /// requested with. An identity without an account starts a registration.
  Future<SignInResultModel> signInWithApple({
    required String identityToken,
    required String nonce,
    required DeviceDescriptionModel device,
  });

  /// Signs in with a Google ID token.
  Future<SignInResultModel> signInWithGoogle({
    required String idToken,
    required DeviceDescriptionModel device,
  });
}
