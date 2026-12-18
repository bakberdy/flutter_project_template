import 'package:client_auth/src/common/data/models/device_description.dart';
import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_otp.dart';
import 'package:client_auth/src/features/auth/data/models/account_restriction_model.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:client_auth/src/features/auth/data/models/sms_code_challenge.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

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
@Singleton(as: AuthRemoteDataSource)
class SampleAuthDataSource implements AuthRemoteDataSource, SampleDataSource {
  SampleAuthDataSource(this.accounts);

  static const requestSmsCodeOp = 'auth.request_sms_code';
  static const verifySmsCodeOp = 'auth.verify_sms_code';
  static const signInWithAppleOp = 'auth.sign_in_with_apple';
  static const signInWithGoogleOp = 'auth.sign_in_with_google';

  final SampleAccounts accounts;
  final SampleBehavior behavior = SampleBehavior();

  /// The codes sent by this data source.
  final SampleOtpDesk codes = SampleOtpDesk(idPrefix: 'otp');

  @override
  Future<SmsCodeChallenge> requestSmsCode(String phone) async {
    await behavior.enter(requestSmsCodeOp);
    return codes.request(phone, path: '/sample/auth/sms-codes');
  }

  @override
  Future<SignInResult> verifySmsCode({
    required String otpRequestId,
    required String code,
    required DeviceDescription device,
  }) async {
    await behavior.enter(verifySmsCodeOp);
    const path = '/sample/auth/sms-codes/verify';
    final phone = codes.check(
      otpRequestId: otpRequestId,
      code: code,
      path: path,
    );
    return _outcome(
      accounts.accountOfPhone(phone),
      path: path,
      newIdentity: () => accounts.issueToken(phone: phone),
    );
  }

  @override
  Future<SignInResult> signInWithApple({
    required String identityToken,
    required String nonce,
    required DeviceDescription device,
  }) async {
    await behavior.enter(signInWithAppleOp);
    return _providerOutcome(SampleProvider.apple, '/sample/auth/apple');
  }

  @override
  Future<SignInResult> signInWithGoogle({
    required String idToken,
    required DeviceDescription device,
  }) async {
    await behavior.enter(signInWithGoogleOp);
    return _providerOutcome(SampleProvider.google, '/sample/auth/google');
  }

  SignInResult _providerOutcome(SampleProvider provider, String path) =>
      _outcome(
        accounts.accountOfProvider(provider),
        path: path,
        newIdentity: () => accounts.issueToken(provider: provider),
      );

  SignInResult _outcome(
    SampleAccount? account, {
    required String path,
    required String Function() newIdentity,
  }) {
    final now = clock.now();
    if (account == null) {
      return RegistrationRequiredResult(
        registrationToken: newIdentity(),
        expiresAt: now.add(const Duration(minutes: 30)),
      );
    }
    if (account.status == SampleAccountStatus.deletionPending) {
      throw sampleApiError(
        path: path,
        statusCode: 403,
        errorCode: 'ACCOUNT_DELETION_PENDING',
        deletionDueOn: account.deletionDueOn,
      );
    }
    accounts.signIn(account);
    final restricted =
        account.status == SampleAccountStatus.suspended ||
        account.status == SampleAccountStatus.banned;
    return SignedInResult(
      userId: account.userId,
      tokens: const SessionTokens(
        accessToken: 'sample-access-token',
        refreshToken: 'sample-refresh-token',
      ),
      consentRequired: account.consentRequired,
      restriction: restricted
          ? AccountRestrictionModel(
              kind: account.status == SampleAccountStatus.banned
                  ? RestrictionKind.banned
                  : RestrictionKind.suspended,
              reason: account.restrictionReason,
              blockedUntil: account.blockedUntil,
              appealCaseId: account.appealCaseId,
            )
          : null,
    );
  }
}
