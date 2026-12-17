import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:injectable/injectable.dart';

/// The bearer `auth` operations of the phone verification (BRQ-01 R6,
/// A12), on the signed-in API client.
abstract interface class PhoneVerificationRemoteDataSource {
  /// `auth_request_phone_verification_code`.
  Future<AuthSmsCodeResponse> requestCode(AuthSmsCodeRequest body);

  /// `auth_verify_phone`.
  Future<AuthPhoneVerificationResponse> verify(AuthPhoneVerifyRequest body);

  /// `auth_confirm_account_link`.
  Future<AuthTokensResponse> confirmLink(AuthConfirmLinkRequest body);
}

@Singleton(as: PhoneVerificationRemoteDataSource)
class PhoneVerificationRemoteDataSourceImpl
    implements PhoneVerificationRemoteDataSource {
  PhoneVerificationRemoteDataSourceImpl(@Named('protectedAuthApi') this._api);

  final AuthApi _api;

  @override
  Future<AuthSmsCodeResponse> requestCode(AuthSmsCodeRequest body) =>
      _api.auth.authRequestPhoneVerificationCode(body: body);

  @override
  Future<AuthPhoneVerificationResponse> verify(AuthPhoneVerifyRequest body) =>
      _api.auth.authVerifyPhone(body: body);

  @override
  Future<AuthTokensResponse> confirmLink(AuthConfirmLinkRequest body) =>
      _api.auth.authConfirmAccountLink(body: body);
}
