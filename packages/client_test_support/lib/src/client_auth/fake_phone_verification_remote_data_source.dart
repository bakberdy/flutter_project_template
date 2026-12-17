// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The bearer `auth` operations of the phone verification (BRQ-01 R6, A12):
/// the same code rules as the sign-in ([validCode], 3 attempts, 5 minutes,
/// 60 s resend, hourly limits per number), for a signed-in viewer only (a
/// guest gets 401).
///
/// A verified code makes the viewer's phone verified, unless the viewer's
/// phone is verified already (`PHONE_ALREADY_VERIFIED`) or the number
/// belongs to another account ([ownedPhones]): then the answer is
/// `link_confirmation_required` and [confirmLink] signs that account in
/// (AC8).
class FakePhoneVerificationRemoteDataSource
    implements PhoneVerificationRemoteDataSource {
  FakePhoneVerificationRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const requestCodeOp = 'phone_verification.request_code';
  static const verifyOp = 'phone_verification.verify';
  static const confirmLinkOp = 'phone_verification.confirm_link';

  static const validCode = '000000';
  static const numberLimitPerHour = 5;
  static const attemptsPerCode = 3;

  /// Numbers that belong to another account: the account's display name,
  /// whether it is deleted, and the viewer that signs in once linked.
  final Map<String, ({String displayName, bool isDeleted, ClientViewer viewer})>
  ownedPhones = {};

  final Map<String, _Code> _codes = {};
  final Map<String, _Code> _latestCode = {};
  final Map<String, List<DateTime>> _sentByPhone = {};

  /// The numbers a code was requested for, oldest first.
  final List<String> requestedPhones = [];

  /// The link tokens confirmed, oldest first.
  final List<String> confirmedLinks = [];

  /// A number owned by another account.
  void seedOwnedPhone(
    String phone, {
    String displayName = 'Aigerim',
    bool isDeleted = false,
    ClientViewer viewer = const ClientViewer.signedIn(userId: 'user-other'),
  }) => ownedPhones[phone] = (
    displayName: displayName,
    isDeleted: isDeleted,
    viewer: viewer,
  );

  DateTime get _now => _session.now();

  static final RegExp _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  void _requireSignedIn(String path) {
    if (_session.viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: path,
      method: 'POST',
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<AuthSmsCodeResponse> requestCode(AuthSmsCodeRequest body) async {
    await FakeCallControl.instance.enter(requestCodeOp);
    const path = '/v1/auth/phone-verification/codes';
    _requireSignedIn(path);
    final phone = body.phone;
    if (!_e164.hasMatch(phone)) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'INVALID_PHONE_NUMBER',
      );
    }
    final now = _now;
    final sent = (_sentByPhone[phone] ??= [])
      ..removeWhere(
        (at) => at.isBefore(now.subtract(const Duration(hours: 1))),
      );
    final latest = _latestCode[phone];
    if (sent.isNotEmpty &&
        (latest?.attemptsLeft ?? 1) > 0 &&
        now.isBefore(sent.last.add(const Duration(seconds: 60)))) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 429,
        errorCode: 'OTP_RESEND_TOO_EARLY',
        retryAt: sent.last.add(const Duration(seconds: 60)),
      );
    }
    if (sent.length >= numberLimitPerHour) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 429,
        errorCode: 'OTP_NUMBER_LIMIT_REACHED',
        retryAt: sent.first.add(const Duration(hours: 1)),
      );
    }
    sent.add(now);
    requestedPhones.add(phone);
    final id = 'phone-otp-${requestedPhones.length}';
    _latestCode[phone] = _codes[id] = _Code(
      phone: phone,
      expiresAt: now.add(const Duration(minutes: 5)),
    );
    return AuthSmsCodeResponse(
      otpRequestId: id,
      codeLength: AuthSmsCodeResponseCodeLength.field6,
      expiresAt: now.add(const Duration(minutes: 5)),
      resendAvailableAt: now.add(const Duration(seconds: 60)),
    );
  }

  @override
  Future<AuthPhoneVerificationResponse> verify(
    AuthPhoneVerifyRequest body,
  ) async {
    await FakeCallControl.instance.enter(verifyOp);
    const path = '/v1/auth/phone-verification/verify';
    _requireSignedIn(path);
    final code = _codes[body.otpRequestId];
    if (code == null) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 404,
        errorCode: 'OTP_REQUEST_NOT_FOUND',
      );
    }
    if (code.attemptsLeft <= 0) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'OTP_CODE_INVALIDATED',
      );
    }
    if (!_now.isBefore(code.expiresAt)) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'OTP_CODE_EXPIRED',
      );
    }
    if (body.code != validCode) {
      code.attemptsLeft -= 1;
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: code.attemptsLeft <= 0
            ? 'OTP_CODE_INVALIDATED'
            : 'OTP_CODE_INVALID',
        attemptsLeft: code.attemptsLeft,
      );
    }
    code.attemptsLeft = 0;
    if (_session.viewer.phoneVerified) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'PHONE_ALREADY_VERIFIED',
      );
    }
    final owner = ownedPhones[code.phone];
    if (owner != null) {
      return AuthPhoneLinkRequired(
        linkToken: 'link-token-${code.phone}',
        linkExpiresAt: _now.add(const Duration(minutes: 10)),
        existingAccount: PersonRef(
          userId: owner.viewer.userId ?? 'user-other',
          displayName: owner.displayName,
          avatar: null,
          isDeleted: owner.isDeleted,
        ),
      );
    }
    _session.viewer = _session.viewer.copyWith(phoneVerified: true);
    return AuthPhoneVerified(phoneVerifiedAt: _now);
  }

  @override
  Future<AuthTokensResponse> confirmLink(AuthConfirmLinkRequest body) async {
    await FakeCallControl.instance.enter(confirmLinkOp);
    const path = '/v1/auth/phone-verification/links/confirm';
    _requireSignedIn(path);
    final phone = body.linkToken.replaceFirst('link-token-', '');
    final owner = ownedPhones[phone];
    if (owner == null) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'LINK_TOKEN_INVALID',
      );
    }
    confirmedLinks.add(body.linkToken);
    final now = _now;
    _session.viewer = owner.viewer.copyWith(phoneVerified: true);
    return AuthTokensResponse(
      userId: owner.viewer.userId ?? 'user-other',
      tokens: AuthTokens(
        accessToken: 'fake-access-token',
        refreshToken: 'fake-refresh-token',
        tokenType: AuthTokensTokenType.bearer,
        accessExpiresAt: now.add(const Duration(minutes: 15)),
        refreshExpiresAt: now.add(const Duration(days: 30)),
      ),
      consentRequired: false,
      sessionScope: AuthSessionScope.full,
      accountRestriction: null,
    );
  }
}

class _Code {
  _Code({required this.phone, required this.expiresAt});

  final String phone;
  final DateTime expiresAt;
  int attemptsLeft = FakePhoneVerificationRemoteDataSource.attemptsPerCode;
}
