// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The guest-callable `auth` operations (SMS code, Apple, Google) with the
/// rules of the server (BRQ-01 R7, R8, S3, S4):
///
/// - a number is valid when it is E.164 (`INVALID_PHONE_NUMBER`);
/// - a code is 6 digits, valid 5 minutes, resend after 60 s
///   (`OTP_RESEND_TOO_EARLY`); per number at most [numberLimitPerHour] codes
///   an hour (`OTP_NUMBER_LIMIT_REACHED`), per device [deviceLimitPerHour]
///   (`OTP_DEVICE_LIMIT_REACHED`);
/// - the right code is [validCode]; a wrong one answers `OTP_CODE_INVALID`
///   with the attempts left and the third wrong one `OTP_CODE_INVALIDATED`
///   (R8, A8, AC7); an old one `OTP_CODE_EXPIRED` (A9);
/// - a verified number that has a seeded account ([seedAccount]) signs it
///   in (`signed_in`, with the restricted session of a suspended or banned
///   account, A19), a pending deletion answers `ACCOUNT_DELETION_PENDING`;
///   any other number answers `registration_required`;
/// - Apple and Google sign in a linked identity ([linkProvider]) and answer
///   `registration_required` for a new one (S4.2).
///
/// A signed-in outcome makes the account the viewer of the session.
/// Failures the rules do not play (`OTP_DELIVERY_FAILED`, provider errors,
/// a server error) come from `FakeCallControl.failNext`.
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  FakeAuthRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const requestSmsCodeOp = 'auth.request_sms_code';
  static const verifySmsCodeOp = 'auth.verify_sms_code';
  static const signInWithAppleOp = 'auth.sign_in_with_apple';
  static const signInWithGoogleOp = 'auth.sign_in_with_google';

  /// The one code the server accepts (the `DEV_OTP_CODE` of the dev backend).
  static const validCode = '000000';

  /// R8: codes per number and hour, and requests per device and hour.
  static const numberLimitPerHour = 5;
  static const deviceLimitPerHour = 10;

  /// R8: wrong attempts before a code is invalidated.
  static const attemptsPerCode = 3;

  final Map<String, ClientViewer> _accounts = {};
  final Map<IdentityProvider, ClientViewer> _linkedProviders = {};
  final Map<String, _SentCode> _codes = {};
  final Map<String, _SentCode> _latestCode = {};
  final Map<String, List<DateTime>> _sentByPhone = {};
  final List<DateTime> _sentByDevice = [];
  int _registrationTokens = 0;

  /// The numbers a code was requested for, oldest first.
  final List<String> requestedPhones = [];

  /// The registration tokens handed out, oldest first.
  final List<String> issuedRegistrationTokens = [];

  /// An account that owns [phone]: [viewer] is who signs in (a signed-in
  /// viewer for an active account, [ClientViewer.suspended],
  /// [ClientViewer.banned] or [ClientViewer.deletionPending]). With
  /// [consentRequired] the sign-in reports a new document version (A22).
  void seedAccount(
    String phone, {
    ClientViewer viewer = const ClientViewer.signedIn(),
    bool consentRequired = false,
  }) {
    _accounts[phone] = viewer;
    if (consentRequired) _consentRequired.add(phone);
  }

  final Set<String> _consentRequired = {};

  /// Makes the identity of [provider] a linked one: it signs in [viewer].
  void linkProvider(
    IdentityProvider provider, {
    ClientViewer viewer = const ClientViewer.signedIn(),
  }) => _linkedProviders[provider] = viewer;

  DateTime get _now => _session.now();

  static final RegExp _e164 = RegExp(r'^\+[1-9]\d{7,14}$');

  @override
  Future<AuthSmsCodeResponse> requestSmsCode(AuthSmsCodeRequest body) async {
    await FakeCallControl.instance.enter(requestSmsCodeOp);
    const path = '/v1/auth/sms-codes';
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
    final hourAgo = now.subtract(const Duration(hours: 1));
    final sent = (_sentByPhone[phone] ??= [])
      ..removeWhere((at) => at.isBefore(hourAgo));
    _sentByDevice.removeWhere((at) => at.isBefore(hourAgo));
    // A code that cannot be used any more (3 wrong attempts) may be
    // replaced at once; a usable one only after 60 s (R7).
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
    if (_sentByDevice.length >= deviceLimitPerHour) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 429,
        errorCode: 'OTP_DEVICE_LIMIT_REACHED',
        retryAt: _sentByDevice.first.add(const Duration(hours: 1)),
      );
    }
    sent.add(now);
    _sentByDevice.add(now);
    requestedPhones.add(phone);
    final id = 'otp-${requestedPhones.length}';
    _latestCode[phone] = _codes[id] = _SentCode(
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
  Future<AuthSignInResponse> verifySmsCode(
    AuthSmsCodeVerifyRequest body,
  ) async {
    await FakeCallControl.instance.enter(verifySmsCodeOp);
    const path = '/v1/auth/sms-codes/verify';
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
    // Single use.
    code.attemptsLeft = 0;
    return _outcome(
      _accounts[code.phone],
      path: path,
      identity: AuthIdentityProvider.phone,
      consentRequired: _consentRequired.contains(code.phone),
    );
  }

  @override
  Future<AuthSignInResponse> signInWithApple(
    AuthAppleSignInRequest body,
  ) async {
    await FakeCallControl.instance.enter(signInWithAppleOp);
    return _outcome(
      _linkedProviders[IdentityProvider.apple],
      path: '/v1/auth/apple',
      identity: AuthIdentityProvider.apple,
    );
  }

  @override
  Future<AuthSignInResponse> signInWithGoogle(
    AuthGoogleSignInRequest body,
  ) async {
    await FakeCallControl.instance.enter(signInWithGoogleOp);
    return _outcome(
      _linkedProviders[IdentityProvider.google],
      path: '/v1/auth/google',
      identity: AuthIdentityProvider.google,
    );
  }

  AuthSignInResponse _outcome(
    ClientViewer? account, {
    required String path,
    required AuthIdentityProvider identity,
    bool consentRequired = false,
  }) {
    final now = _now;
    if (account == null) {
      _registrationTokens += 1;
      final token = 'registration-token-$_registrationTokens';
      issuedRegistrationTokens.add(token);
      return AuthRegistrationRequired(
        registrationToken: token,
        registrationExpiresAt: now.add(const Duration(minutes: 30)),
        identityKind: identity,
      );
    }
    if (account.status == ClientAccountStatus.deletionPending) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 403,
        errorCode: 'ACCOUNT_DELETION_PENDING',
        deletionDueOn: account.deletionDueOn,
      );
    }
    _session.viewer = account;
    final restricted = account.isRestricted;
    return AuthSignedIn(
      userId: account.userId ?? 'user-1',
      tokens: AuthTokens(
        accessToken: 'fake-access-token',
        refreshToken: 'fake-refresh-token',
        tokenType: AuthTokensTokenType.bearer,
        accessExpiresAt: now.add(const Duration(minutes: 15)),
        refreshExpiresAt: now.add(const Duration(days: 30)),
      ),
      consentRequired: consentRequired,
      sessionScope: restricted
          ? AuthSessionScope.accountRestricted
          : AuthSessionScope.full,
      accountRestriction: restricted
          ? AuthAccountRestriction(
              status: account.status == ClientAccountStatus.banned
                  ? AuthAccountRestrictionStatus.banned
                  : AuthAccountRestrictionStatus.suspended,
              blockedUntil: account.blockedUntil,
              statusReason: account.restrictionReason ?? 'Rules violation',
              appealCaseId: account.appealCaseId,
            )
          : null,
    );
  }
}

class _SentCode {
  _SentCode({required this.phone, required this.expiresAt});

  final String phone;
  final DateTime expiresAt;
  int attemptsLeft = FakeAuthRemoteDataSource.attemptsPerCode;
}
