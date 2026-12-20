// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/common/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/linked_account_model/linked_account_model.dart';
import 'package:client_auth/src/common/data/models/phone_verification_result_model/phone_verification_result_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';
import 'package:client_test_support/src/client_auth/sample/sample_accounts.dart';
import 'package:client_test_support/src/client_auth/sample/sample_otp.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:clock/clock.dart';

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
class SamplePhoneVerificationDataSource
    implements PhoneVerificationRemoteDataSource {
  SamplePhoneVerificationDataSource(this.accounts);

  static const requestCodeOp = 'phone_verification.request_code';
  static const verifyOp = 'phone_verification.verify';
  static const confirmLinkOp = 'phone_verification.confirm_link';

  static const _linkPrefix = 'link-token-';

  final SampleAccounts accounts;
  final SampleCalls behavior = SampleCalls();
  final SampleOtpDesk codes = SampleOtpDesk(idPrefix: 'phone-otp');

  /// The link tokens confirmed, oldest first.
  final List<String> confirmedLinks = [];

  void _requireSignedIn() {
    if (accounts.current != null) return;
    throw SampleCalls.backendError(
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<SmsCodeRequestModel> requestCode(String phone) async {
    await behavior.enter(requestCodeOp);
    _requireSignedIn();
    return codes.request(phone);
  }

  @override
  Future<PhoneVerificationResultModel> verify({
    required String otpRequestId,
    required String code,
  }) async {
    await behavior.enter(verifyOp);
    _requireSignedIn();
    final phone = codes.check(
      otpRequestId: otpRequestId,
      code: code,
    );
    final current = accounts.current;
    if (current == null) {
      throw SampleCalls.backendError(
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (current.phoneVerified) {
      throw SampleCalls.backendError(
        statusCode: 409,
        errorCode: 'PHONE_ALREADY_VERIFIED',
      );
    }
    final owner = accounts.accountOfPhone(phone);
    if (owner != null && owner != current) {
      return PhoneLinkRequiredResultModel(
        linkToken: '$_linkPrefix$phone',
        linkExpiresAt: clock.now().add(const Duration(minutes: 10)),
        existingAccount: LinkedAccountModel(
          userId: owner.userId,
          displayName: owner.displayName,
          isDeleted: owner.status == SampleAccountStatus.deleted,
        ),
      );
    }
    current
      ..phoneVerified = true
      ..identity.phone = phone;
    accounts
      ..seedPhone(phone, current)
      ..currentChanged();
    return PhoneVerifiedResultModel();
  }

  @override
  Future<SessionTokensModel> confirmLink({
    required String linkToken,
    required DeviceDescriptionModel device,
  }) async {
    await behavior.enter(confirmLinkOp);
    _requireSignedIn();
    final phone = linkToken.replaceFirst(_linkPrefix, '');
    final owner = linkToken.startsWith(_linkPrefix)
        ? accounts.accountOfPhone(phone)
        : null;
    if (owner == null) {
      throw SampleCalls.backendError(
        statusCode: 422,
        errorCode: 'LINK_TOKEN_INVALID',
      );
    }
    confirmedLinks.add(linkToken);
    owner.phoneVerified = true;
    accounts.signIn(owner);
    return const SessionTokensModel(
      accessToken: 'sample-access-token',
      refreshToken: 'sample-refresh-token',
    );
  }
}
