import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/phone_verification_result_model/phone_verification_result_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';

/// The operations of verifying the phone number of a signed-in person. A
/// real implementation sends the person's session with each request; without
/// one it throws a failure with status 401.
///
/// A refused request throws an `Exception` (an `ApiException` or a
/// `DioException`) that carries the error code in the error envelope read by
/// `core` (`details.error_code`). The codes are those of
/// `AuthRemoteDataSource.requestSmsCode` and
/// `AuthRemoteDataSource.verifySmsCode`, plus `PHONE_ALREADY_VERIFIED` for
/// [verify] and `LINK_TOKEN_INVALID` or `ACCOUNT_LINK_NOT_ALLOWED` for
/// [confirmLink].
abstract interface class PhoneVerificationRemoteDataSource {
  /// Sends a code by SMS to [phone] (E.164).
  Future<SmsCodeRequestModel> requestCode(String phone);

  /// Checks the code. A number that belongs to another account is not
  /// verified; the answer offers to link that account instead.
  Future<PhoneVerificationResultModel> verify({
    required String otpRequestId,
    required String code,
  });

  /// Joins the current sign-in to the account that owns the number and
  /// returns the session of that account.
  Future<SessionTokensModel> confirmLink({
    required String linkToken,
    required DeviceDescriptionModel device,
  });
}
