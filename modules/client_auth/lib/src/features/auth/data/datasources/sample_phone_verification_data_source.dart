import 'package:client_auth/src/common/data/models/device_description.dart';
import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_otp.dart';
import 'package:client_auth/src/features/auth/data/models/linked_account_model.dart';
import 'package:client_auth/src/features/auth/data/models/phone_verification_result.dart';
import 'package:client_auth/src/features/auth/data/models/sms_code_challenge.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// [PhoneVerificationRemoteDataSource] on memory, for the account in
/// `SampleAccounts.current` (without one, every call fails with status 401).
/// The code rules are those of [SampleOtp]; the code is
/// [SampleOtp.validCode].
///
/// Verifying a number gives the account a verified phone, unless it has one
/// already (`PHONE_ALREADY_VERIFIED`) or the number belongs to another
/// account: `SampleAccounts.ownedPhone`, or one given with
/// `SampleAccounts.seedPhone`. Then the answer offers to link that account,
/// and [confirmLink] signs it in.
@Singleton(as: PhoneVerificationRemoteDataSource)
class SamplePhoneVerificationDataSource
    implements PhoneVerificationRemoteDataSource, SampleDataSource {
  SamplePhoneVerificationDataSource(this.accounts);

  static const requestCodeOp = 'phone_verification.request_code';
  static const verifyOp = 'phone_verification.verify';
  static const confirmLinkOp = 'phone_verification.confirm_link';

  static const _linkPrefix = 'link-token-';

  final SampleAccounts accounts;
  final SampleBehavior behavior = SampleBehavior();
  final SampleOtpDesk codes = SampleOtpDesk(idPrefix: 'phone-otp');

  /// The link tokens confirmed, oldest first.
  final List<String> confirmedLinks = [];

  void _requireSignedIn(String path) {
    if (accounts.current != null) return;
    throw sampleApiError(
      path: path,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<SmsCodeChallenge> requestCode(String phone) async {
    await behavior.enter(requestCodeOp);
    const path = '/sample/auth/phone-verification/codes';
    _requireSignedIn(path);
    return codes.request(phone, path: path);
  }

  @override
  Future<PhoneVerificationResult> verify({
    required String otpRequestId,
    required String code,
  }) async {
    await behavior.enter(verifyOp);
    const path = '/sample/auth/phone-verification/verify';
    _requireSignedIn(path);
    final phone = codes.check(
      otpRequestId: otpRequestId,
      code: code,
      path: path,
    );
    final current = accounts.current;
    if (current == null) {
      throw sampleApiError(
        path: path,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (current.phoneVerified) {
      throw sampleApiError(
        path: path,
        statusCode: 409,
        errorCode: 'PHONE_ALREADY_VERIFIED',
      );
    }
    final owner = accounts.accountOfPhone(phone);
    if (owner != null && owner != current) {
      return PhoneLinkRequiredResult(
        linkToken: '$_linkPrefix$phone',
        linkExpiresAt: clock.now().add(const Duration(minutes: 10)),
        existingAccount: LinkedAccountModel(
          userId: owner.userId,
          displayName: owner.displayName,
          isDeleted: owner.status == SampleAccountStatus.deleted,
        ),
      );
    }
    current.phoneVerified = true;
    accounts
      ..seedPhone(phone, current)
      ..currentChanged();
    return const PhoneVerifiedResult();
  }

  @override
  Future<SessionTokens> confirmLink({
    required String linkToken,
    required DeviceDescription device,
  }) async {
    await behavior.enter(confirmLinkOp);
    const path = '/sample/auth/phone-verification/links/confirm';
    _requireSignedIn(path);
    final phone = linkToken.replaceFirst(_linkPrefix, '');
    final owner = linkToken.startsWith(_linkPrefix)
        ? accounts.accountOfPhone(phone)
        : null;
    if (owner == null) {
      throw sampleApiError(
        path: path,
        statusCode: 422,
        errorCode: 'LINK_TOKEN_INVALID',
      );
    }
    confirmedLinks.add(linkToken);
    owner.phoneVerified = true;
    accounts.signIn(owner);
    return const SessionTokens(
      accessToken: 'sample-access-token',
      refreshToken: 'sample-refresh-token',
    );
  }
}
