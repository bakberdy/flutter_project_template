import 'package:characters/characters.dart';
import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_delivery_failed_failure.dart';
import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/auth_harness.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockTokenStorage extends Mock implements TokenStorage {}

class _MockDeviceInfo extends Mock implements DeviceInfoService {}

const _appInfo = AppInfo(
  appName: 'Example App',
  packageName: 'example.app',
  version: '1.0.0',
  buildNumber: '1',
  buildSignature: '',
  installerStore: null,
);

DioException _dioError(int status, Map<String, dynamic> details) {
  final request = RequestOptions(path: '/v1/auth/sms-code/verify');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: {'message': 'Localized', 'code': status, 'details': details},
    ),
  );
}

void main() {
  late _MockRemote remote;
  late _MockTokenStorage tokens;
  late _MockDeviceInfo deviceInfo;
  late AuthRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(const AuthSmsCodeRequest(phone: '+77011234567'));
    registerFallbackValue(
      const AuthSmsCodeVerifyRequest(
        otpRequestId: 'otp',
        code: '000000',
        device: AuthDeviceInfo(platform: ClientPlatform.ios, deviceLabel: null),
      ),
    );
  });

  setUp(() {
    remote = _MockRemote();
    tokens = _MockTokenStorage();
    deviceInfo = _MockDeviceInfo();
    repository = AuthRepositoryImpl(remote, tokens, deviceInfo);
    when(() => tokens.saveAccessToken(any())).thenAnswer((_) async {});
    when(() => tokens.saveRefreshToken(any())).thenAnswer((_) async {});
    when(tokens.clearTokens).thenAnswer((_) async {});
    when(deviceInfo.getDeviceInfo).thenAnswer(
      (_) async => const AppDeviceInfo(
        deviceId: 'hardware-id',
        os: 'ios',
        osVersion: '18',
        model: 'iPhone 15',
        appInfo: _appInfo,
      ),
    );
  });

  const params = VerifySmsCodeParams(otpRequestId: 'otp-1', code: '000000');

  void stubSignedIn() => when(() => remote.verifySmsCode(any())).thenAnswer(
    (_) async => AuthSignInResponse.fromJson(const {
      'outcome': 'signed_in',
      'user_id': 'user-1',
      'tokens': {
        'access_token': 'access',
        'refresh_token': 'refresh',
        'token_type': 'bearer',
        'access_expires_at': '2026-11-27T10:15:00Z',
        'refresh_expires_at': '2026-12-27T10:00:00Z',
      },
      'consent_required': false,
      'session_scope': 'full',
      'account_restriction': null,
    }),
  );

  test('requests a code for the E.164 number', () async {
    when(() => remote.requestSmsCode(any())).thenAnswer(
      (_) async => AuthSmsCodeResponse.fromJson(const {
        'otp_request_id': 'otp-1',
        'code_length': 6,
        'expires_at': '2026-11-27T10:05:00Z',
        'resend_available_at': '2026-11-27T10:01:00Z',
      }),
    );

    final result = await repository.requestSmsCode(kzPhone);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      SmsCodeRequest(
        otpRequestId: 'otp-1',
        codeLength: 6,
        expiresAt: DateTime.utc(2026, 11, 27, 10, 5),
        resendAvailableAt: DateTime.utc(2026, 11, 27, 10, 1),
      ),
    );
    final body =
        verify(() => remote.requestSmsCode(captureAny())).captured.single
            as AuthSmsCodeRequest;
    expect(body.phone, '+77011234567');
  });

  test('maps a delivery failure by its error code', () async {
    when(() => remote.requestSmsCode(any())).thenThrow(
      _dioError(503, {
        'type': 'snackbar',
        'status_code': 503,
        'error_code': 'OTP_DELIVERY_FAILED',
        'offer': 'sign_in_with_provider',
      }),
    );

    final result = await repository.requestSmsCode(kzPhone);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<OtpDeliveryFailedFailure>(),
    );
  });

  test('signed_in stores the tokens', () async {
    when(() => remote.verifySmsCode(any())).thenAnswer(
      (_) async => AuthSignInResponse.fromJson(const {
        'outcome': 'signed_in',
        'user_id': 'user-1',
        'tokens': {
          'access_token': 'access',
          'refresh_token': 'refresh',
          'token_type': 'bearer',
          'access_expires_at': '2026-11-27T10:15:00Z',
          'refresh_expires_at': '2026-12-27T10:00:00Z',
        },
        'consent_required': false,
        'session_scope': 'full',
        'account_restriction': null,
      }),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const SignedIn(userId: 'user-1', consentRequired: false),
    );
    verify(() => tokens.saveAccessToken('access')).called(1);
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
    final body =
        verify(() => remote.verifySmsCode(captureAny())).captured.single
            as AuthSmsCodeVerifyRequest;
    expect(body.otpRequestId, 'otp-1');
    expect(body.code, '000000');
    // A label for the sessions list, never a device identifier.
    expect(body.device.toJson().keys, {'platform', 'device_label'});
    expect(body.device.deviceLabel, 'iPhone 15');
  });

  test('a restricted session carries its restriction (A19)', () async {
    when(() => remote.verifySmsCode(any())).thenAnswer(
      (_) async => AuthSignInResponse.fromJson(const {
        'outcome': 'signed_in',
        'user_id': 'user-1',
        'tokens': {
          'access_token': 'access',
          'refresh_token': 'refresh',
          'token_type': 'bearer',
          'access_expires_at': '2026-11-27T10:15:00Z',
          'refresh_expires_at': '2026-12-27T10:00:00Z',
        },
        'consent_required': false,
        'session_scope': 'account_restricted',
        'account_restriction': {
          'status': 'suspended',
          'blocked_until': '2026-12-12T00:00:00Z',
          'status_reason': 'Spam',
          'appeal_case_id': 'case-1',
        },
      }),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      SignedIn(
        userId: 'user-1',
        consentRequired: false,
        restriction: AccountRestriction(
          status: UserStatus.suspended,
          reason: 'Spam',
          blockedUntil: DateTime.utc(2026, 12, 12),
          appealCaseId: 'case-1',
        ),
      ),
    );
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
  });

  test('a ban has no end date and may have no appeal case', () async {
    when(() => remote.verifySmsCode(any())).thenAnswer(
      (_) async => AuthSignInResponse.fromJson(const {
        'outcome': 'signed_in',
        'user_id': 'user-1',
        'tokens': {
          'access_token': 'access',
          'refresh_token': 'refresh',
          'token_type': 'bearer',
          'access_expires_at': '2026-11-27T10:15:00Z',
          'refresh_expires_at': '2026-12-27T10:00:00Z',
        },
        'consent_required': false,
        'session_scope': 'account_restricted',
        'account_restriction': {
          'status': 'banned',
          'blocked_until': null,
          'status_reason': 'Fraud',
          'appeal_case_id': null,
        },
      }),
    );

    final result = await repository.verifySmsCode(params);

    final outcome = result.getOrElse(() => throw StateError('failed'));
    expect(
      (outcome as SignedIn).restriction,
      const AccountRestriction(status: UserStatus.banned, reason: 'Fraud'),
    );
  });

  test('writes the refresh token before the access token', () async {
    stubSignedIn();

    await repository.verifySmsCode(params);

    verifyInOrder([
      () => tokens.saveRefreshToken('refresh'),
      () => tokens.saveAccessToken('access'),
    ]);
  });

  test('a failed token write clears the tokens and fails', () async {
    stubSignedIn();
    when(() => tokens.saveAccessToken(any())).thenThrow(Exception('keychain'));

    final result = await repository.verifySmsCode(params);

    expect(result.isLeft(), isTrue);
    verify(tokens.clearTokens).called(1);
  });

  group('device info', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    Future<AuthDeviceInfo> sentDevice({String model = 'iPhone 15'}) async {
      when(deviceInfo.getDeviceInfo).thenAnswer(
        (_) async => AppDeviceInfo(
          deviceId: 'hardware-id',
          os: 'os',
          osVersion: '1',
          model: model,
          appInfo: _appInfo,
        ),
      );
      stubSignedIn();
      await repository.verifySmsCode(params);
      return (verify(() => remote.verifySmsCode(captureAny())).captured.single
              as AuthSmsCodeVerifyRequest)
          .device;
    }

    final platforms = {
      TargetPlatform.iOS: ClientPlatform.ios,
      TargetPlatform.android: ClientPlatform.android,
      TargetPlatform.macOS: ClientPlatform.web,
    };
    for (final MapEntry(key: target, value: expected) in platforms.entries) {
      test('sends $expected on $target', () async {
        debugDefaultTargetPlatformOverride = target;

        expect((await sentDevice()).platform, expected);
      });
    }

    test('an empty model sends no label', () async {
      expect((await sentDevice(model: '  ')).deviceLabel, isNull);
    });

    test(
      'a long model is cut to 128 characters, never mid-character',
      () async {
        final label = (await sentDevice(model: '📱' * 200)).deviceLabel;

        expect(label?.characters.length, 128);
        expect(label, '📱' * 128);
      },
    );
  });

  test('registration_required returns the token and stores nothing', () async {
    when(() => remote.verifySmsCode(any())).thenAnswer(
      (_) async => AuthSignInResponse.fromJson({
        'outcome': 'registration_required',
        'registration_token': 'r' * 40,
        'registration_expires_at': '2026-11-27T10:30:00Z',
        'identity_kind': 'phone',
      }),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      RegistrationRequired(
        token: RegistrationToken(
          value: 'r' * 40,
          expiresAt: DateTime.utc(2026, 11, 27, 10, 30),
        ),
      ),
    );
    verifyNever(() => tokens.saveAccessToken(any()));
  });

  test('a wrong code keeps the attempts left', () async {
    when(() => remote.verifySmsCode(any())).thenThrow(
      _dioError(400, {
        'type': 'inline',
        'status_code': 400,
        'error_code': 'OTP_CODE_INVALID',
        'attempts_left': 2,
      }),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<OtpCodeInvalidFailure>().having(
        (f) => f.attemptsLeft,
        'attemptsLeft',
        2,
      ),
    );
  });

  test('a response off the contract is an invalid response', () async {
    when(() => remote.verifySmsCode(any())).thenAnswer(
      (_) async => AuthSignInResponse.fromJson(const {'outcome': 'other'}),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<InvalidResponseFailure>(),
    );
  });
}
