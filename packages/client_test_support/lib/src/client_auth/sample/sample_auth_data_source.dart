// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/account_restriction_model/account_restriction_model.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_result_model/sign_in_result_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';
import 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
import 'package:client_test_support/src/client_auth/sample/sample_otp.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:clock/clock.dart';
import 'package:shared/shared.dart';

/// [AuthRemoteDataSource] on memory, with the rules of [SampleOtp].
///
/// Any valid phone number (E.164) works, with the one code
/// [SampleOtp.validCode]. A number that registered signs in afterwards; the
/// special numbers of [SampleAccounts] play the restricted, blocked, expiring
/// and undeliverable cases. A wrong code costs one of three attempts; the
/// third wrong code invalidates the request. Apple and Google accept any
/// token: the first sign-in of an identity registers it, the next signs in.
/// A sign-in makes its account the one `SampleAccounts.current` holds.
///
/// [behavior] delays, holds and fails the calls named by the `...Op`
/// constants; [accounts] seeds more accounts.
class SampleAuthDataSource implements AuthRemoteDataSource {
  SampleAuthDataSource(this.accounts);

  static const requestSmsCodeOp = 'auth.request_sms_code';
  static const verifySmsCodeOp = 'auth.verify_sms_code';
  static const signInWithAppleOp = 'auth.sign_in_with_apple';
  static const signInWithGoogleOp = 'auth.sign_in_with_google';

  final SampleAccounts accounts;
  final SampleCalls behavior = SampleCalls();

  /// The codes sent by this data source.
  final SampleOtpDesk codes = SampleOtpDesk(idPrefix: 'otp');

  @override
  Future<SmsCodeRequestModel> requestSmsCode(String phone) async {
    await behavior.enter(requestSmsCodeOp);
    return codes.request(phone);
  }

  @override
  Future<SignInResultModel> verifySmsCode({
    required String otpRequestId,
    required String code,
    required DeviceDescriptionModel device,
  }) async {
    await behavior.enter(verifySmsCodeOp);
    final phone = codes.check(
      otpRequestId: otpRequestId,
      code: code,
    );
    return _outcome(
      accounts.accountOfPhone(phone),
      newIdentity: () => accounts.issueToken(phone: phone),
    );
  }

  @override
  Future<SignInResultModel> signInWithApple({
    required String identityToken,
    required String nonce,
    required DeviceDescriptionModel device,
  }) async {
    await behavior.enter(signInWithAppleOp);
    return _providerOutcome(SampleProvider.apple);
  }

  @override
  Future<SignInResultModel> signInWithGoogle({
    required String idToken,
    required DeviceDescriptionModel device,
  }) async {
    await behavior.enter(signInWithGoogleOp);
    return _providerOutcome(SampleProvider.google);
  }

  SignInResultModel _providerOutcome(SampleProvider provider) => _outcome(
    accounts.accountOfProvider(provider),
    newIdentity: () => accounts.issueToken(provider: provider),
  );

  SignInResultModel _outcome(
    SampleAccount? account, {
    required String Function() newIdentity,
  }) {
    final now = clock.now();
    if (account == null) {
      return RegistrationRequiredResultModel(
        registrationToken: newIdentity(),
        expiresAt: now.add(const Duration(minutes: 30)),
      );
    }
    if (account.status == SampleAccountStatus.deletionPending) {
      throw SampleCalls.backendError(
        statusCode: 403,
        errorCode: 'ACCOUNT_DELETION_PENDING',
        deletionDueOn: account.deletionDueOn,
      );
    }
    accounts.signIn(account);
    final restricted =
        account.status == SampleAccountStatus.suspended ||
        account.status == SampleAccountStatus.banned;
    return SignedInResultModel(
      userId: account.userId,
      tokens: const SessionTokensModel(
        accessToken: 'sample-access-token',
        refreshToken: 'sample-refresh-token',
      ),
      consentRequired: account.consentRequired,
      restriction: restricted
          ? AccountRestrictionModel(
              status: account.status == SampleAccountStatus.banned
                  ? UserStatus.banned
                  : UserStatus.suspended,
              reason: account.restrictionReason,
              blockedUntil: account.blockedUntil,
            )
          : null,
    );
  }
}
