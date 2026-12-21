import 'package:characters/characters.dart';
import 'package:client_auth/src/common/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/account_restriction_model/account_restriction_model.dart';
import 'package:client_auth/src/common/data/models/device_description_model/device_description_model.dart';
import 'package:client_auth/src/common/data/models/session_tokens_model/session_tokens_model.dart';
import 'package:client_auth/src/common/data/models/sign_in_result_model/sign_in_result_model.dart';
import 'package:client_auth/src/common/data/models/sms_code_request_model/sms_code_request_model.dart';
import 'package:client_auth/src/common/data/repositories/auth_repository_impl.dart';
import 'package:client_auth/src/common/domain/entities/apple_credential.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_delivery_failed_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_limit_failure.dart';
import 'package:client_test_support/client_test_support.dart';
import 'package:client_test_support/src/core/sample/sample_world.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../support/auth_harness.dart';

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
  final request = RequestOptions(path: '/auth/code/verify');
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
  setUp(useSampleApiErrors);
  setUpAll(
    () => registerFallbackValue(
      const DeviceDescriptionModel(platform: DevicePlatform.other),
    ),
  );

  late _MockRemote remote;
  late _MockTokenStorage tokens;
  late _MockDeviceInfo deviceInfo;
  late AuthRepositoryImpl repository;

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

  const params = VerifySmsCodeParams(
    otpRequestId: 'otp-1',
    code: SampleOtp.validCode,
  );

  const tokenPair = SessionTokensModel(
    accessToken: 'access',
    refreshToken: 'refresh',
  );

  void stubResult(SignInResultModel result) => when(
    () => remote.verifySmsCode(
      otpRequestId: any(named: 'otpRequestId'),
      code: any(named: 'code'),
      device: any(named: 'device'),
    ),
  ).thenAnswer((_) async => result);

  void stubSignedIn() => stubResult(
    const SignedInResultModel(userId: 'user-1', tokens: tokenPair),
  );

  DeviceDescriptionModel sentDeviceOf() =>
      verify(
            () => remote.verifySmsCode(
              otpRequestId: any(named: 'otpRequestId'),
              code: any(named: 'code'),
              device: captureAny(named: 'device'),
            ),
          ).captured.single
          as DeviceDescriptionModel;

  test('requests a code for the E.164 number', () async {
    when(() => remote.requestSmsCode(any())).thenAnswer(
      (_) async => SmsCodeRequestModel(
        otpRequestId: 'otp-1',
        codeLength: 6,
        expiresAt: DateTime.utc(2026, 11, 27, 10, 5),
        resendAvailableAt: DateTime.utc(2026, 11, 27, 10, 1),
      ),
    );

    final result = await repository.requestSmsCode(kzPhone);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      SmsCodeRequestModel(
        otpRequestId: 'otp-1',
        codeLength: 6,
        expiresAt: DateTime.utc(2026, 11, 27, 10, 5),
        resendAvailableAt: DateTime.utc(2026, 11, 27, 10, 1),
      ),
    );
    verify(() => remote.requestSmsCode('+12025550143')).called(1);
  });

  test('maps a delivery failure by its error code', () async {
    when(() => remote.requestSmsCode(any())).thenThrow(
      _dioError(503, {
        'type': 'snackbar',
        'statusCode': 503,
        'errorCode': 'OTP_DELIVERY_FAILED',
        'offer': 'sign_in_with_provider',
      }),
    );

    final result = await repository.requestSmsCode(kzPhone);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<OtpDeliveryFailedFailure>(),
    );
  });

  test('a signed-in answer stores the tokens', () async {
    stubSignedIn();

    final result = await repository.verifySmsCode(params);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      const SignedIn(userId: 'user-1', consentRequired: false),
    );
    verify(() => tokens.saveAccessToken('access')).called(1);
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
    final device = sentDeviceOf();
    // A label for the sessions list, never a device identifier.
    expect(device.label, 'iPhone 15');
  });

  test('a restricted session carries its restriction', () async {
    stubResult(
      SignedInResultModel(
        userId: 'user-1',
        tokens: tokenPair,
        restriction: AccountRestrictionModel(
          status: UserStatus.suspended,
          reason: 'Spam',
          blockedUntil: DateTime.utc(2026, 12, 12),
        ),
      ),
    );

    final result = await repository.verifySmsCode(params);

    expect(
      result.getOrElse(() => throw StateError('failed')),
      SignedIn(
        userId: 'user-1',
        consentRequired: false,
        restriction: AccountRestrictionModel(
          status: UserStatus.suspended,
          reason: 'Spam',
          blockedUntil: DateTime.utc(2026, 12, 12),
        ),
      ),
    );
    verify(() => tokens.saveRefreshToken('refresh')).called(1);
  });

  test('a ban has no end date', () async {
    stubResult(
      const SignedInResultModel(
        userId: 'user-1',
        tokens: tokenPair,
        restriction: AccountRestrictionModel(
          status: UserStatus.banned,
          reason: 'Fraud',
        ),
      ),
    );

    final result = await repository.verifySmsCode(params);

    final outcome = result.getOrElse(() => throw StateError('failed'));
    expect(
      (outcome as SignedIn).restriction,
      const AccountRestrictionModel(status: UserStatus.banned, reason: 'Fraud'),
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

    Future<DeviceDescriptionModel> sentDevice({
      String model = 'iPhone 15',
    }) async {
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
      return sentDeviceOf();
    }

    final platforms = {
      TargetPlatform.iOS: DevicePlatform.ios,
      TargetPlatform.android: DevicePlatform.android,
      TargetPlatform.macOS: DevicePlatform.other,
    };
    for (final MapEntry(key: target, value: expected) in platforms.entries) {
      test('sends $expected on $target', () async {
        debugDefaultTargetPlatformOverride = target;

        expect((await sentDevice()).platform, expected);
      });
    }

    test('an empty model sends no label', () async {
      expect((await sentDevice(model: '  ')).label, isNull);
    });

    test(
      'a long model is cut to 128 characters, never mid-character',
      () async {
        final label = (await sentDevice(model: '📱' * 200)).label;

        expect(label?.characters.length, 128);
        expect(label, '📱' * 128);
      },
    );
  });

  test('a registration answer returns the token, stores nothing', () async {
    stubResult(
      RegistrationRequiredResultModel(
        registrationToken: 'r' * 40,
        expiresAt: DateTime.utc(2026, 11, 27, 10, 30),
      ),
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
    when(
      () => remote.verifySmsCode(
        otpRequestId: any(named: 'otpRequestId'),
        code: any(named: 'code'),
        device: any(named: 'device'),
      ),
    ).thenThrow(
      _dioError(400, {
        'type': 'inline',
        'statusCode': 400,
        'errorCode': 'OTP_CODE_INVALID',
        'attemptsLeft': 2,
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

  group('on the sample data source', () {
    late SampleAccounts accounts;
    late SampleAuthDataSource sample;
    late AuthRepositoryImpl onSample;

    setUp(() {
      accounts = SampleAccounts(SampleWorld());
      sample = SampleAuthDataSource(accounts);
      onSample = AuthRepositoryImpl(sample, tokens, deviceInfo);
    });

    PhoneNumber phone(String e164) => PhoneNumber(
      dialCode: '+1',
      nationalNumber: e164.substring(2),
      nationalLength: e164.length - 2,
    );

    Future<SmsCodeRequest> request(String e164) async =>
        (await onSample.requestSmsCode(phone(e164)))
            .getOrElse(() => throw StateError('failed'));

    Future<Either<Failure, SignInOutcome>> verify_(
      SmsCodeRequest sent,
      String code,
    ) => onSample.verifySmsCode(
      VerifySmsCodeParams(otpRequestId: sent.otpRequestId, code: code),
    );

    test('a new number has to register first', () async {
      const number = '+15551234567';

      final first = await verify_(await request(number), SampleOtp.validCode);

      expect(
        first.getOrElse(() => throw StateError('failed')),
        isA<RegistrationRequired>(),
      );
      verifyNever(() => tokens.saveAccessToken(any()));
    });

    test('the active number signs in', () async {
      final outcome = await verify_(
        await request(SampleAccounts.activePhone),
        SampleOtp.validCode,
      );

      expect(
        outcome.getOrElse(() => throw StateError('failed')),
        const SignedIn(userId: 'user-active', consentRequired: false),
      );
      expect(accounts.current?.userId, 'user-active');
    });

    test('the consent number asks for the new consent', () async {
      final outcome = await verify_(
        await request(SampleAccounts.consentPhone),
        SampleOtp.validCode,
      );

      expect(
        (outcome.getOrElse(
          () => throw StateError('failed'),
        ) as SignedIn).consentRequired,
        isTrue,
      );
    });

    test('the suspended number signs in with a restriction', () async {
      final outcome = await verify_(
        await request(SampleAccounts.suspendedPhone),
        SampleOtp.validCode,
      );

      final restriction = (outcome.getOrElse(
        () => throw StateError('failed'),
      ) as SignedIn).restriction;
      expect(restriction?.status, UserStatus.suspended);
      expect(restriction?.blockedUntil, isNotNull);
    });

    test('the banned number signs in with a ban', () async {
      final outcome = await verify_(
        await request(SampleAccounts.bannedPhone),
        SampleOtp.validCode,
      );

      final restriction = (outcome.getOrElse(
        () => throw StateError('failed'),
      ) as SignedIn).restriction;
      expect(restriction?.status, UserStatus.banned);
      expect(restriction?.blockedUntil, isNull);
    });

    test('a wrong code counts down, the third invalidates', () async {
      final sent = await request(SampleAccounts.activePhone);

      final first = await verify_(sent, '000000');
      final second = await verify_(sent, '000000');
      final third = await verify_(sent, '000000');
      final after = await verify_(sent, SampleOtp.validCode);

      expect(
        first.swap().getOrElse(() => throw StateError('right')),
        isA<OtpCodeInvalidFailure>().having(
          (f) => f.attemptsLeft,
          'attemptsLeft',
          2,
        ),
      );
      expect(
        second.swap().getOrElse(() => throw StateError('right')),
        isA<OtpCodeInvalidFailure>().having(
          (f) => f.attemptsLeft,
          'attemptsLeft',
          1,
        ),
      );
      expect(
        third.swap().getOrElse(() => throw StateError('right')),
        isA<OtpCodeInvalidatedFailure>(),
      );
      expect(
        after.swap().getOrElse(() => throw StateError('right')),
        isA<OtpCodeInvalidatedFailure>(),
      );
    });

    test('the expired number gets a code that is already expired', () async {
      final outcome = await verify_(
        await request(SampleAccounts.expiredPhone),
        SampleOtp.validCode,
      );

      expect(
        outcome.swap().getOrElse(() => throw StateError('right')),
        isA<OtpCodeExpiredFailure>(),
      );
    });

    test('the undeliverable number fails to send', () async {
      final result = await onSample.requestSmsCode(
        phone(SampleAccounts.undeliverablePhone),
      );

      expect(
        result.swap().getOrElse(() => throw StateError('right')),
        isA<OtpDeliveryFailedFailure>(),
      );
    });

    test('a second code too early is refused with the time', () async {
      await request(SampleAccounts.activePhone);

      final again = await onSample.requestSmsCode(
        phone(SampleAccounts.activePhone),
      );

      expect(
        again.swap().getOrElse(() => throw StateError('right')),
        isA<OtpResendTooEarlyFailure>(),
      );
    });

    test('the deletion number is refused', () async {
      final outcome = await verify_(
        await request(SampleAccounts.deletionPhone),
        SampleOtp.validCode,
      );

      expect(outcome.isLeft(), isTrue);
    });

    test('Apple and Google register a new identity, then sign in', () async {
      final apple = await onSample.signInWithApple(
        const AppleCredential(identityToken: 'token', nonce: 'nonce'),
      );
      accounts.seedProvider(
        SampleProvider.google,
        SampleAccount(userId: 'user-google'),
      );
      final google = await onSample.signInWithGoogle('id-token');

      expect(
        apple.getOrElse(() => throw StateError('failed')),
        isA<RegistrationRequired>(),
      );
      expect(
        google.getOrElse(() => throw StateError('failed')),
        const SignedIn(userId: 'user-google', consentRequired: false),
      );
    });
  });

  test(
    'a failure queued on the sample surfaces as a backend failure',
    () async {
      final accounts = SampleAccounts(SampleWorld());
      final sample = SampleAuthDataSource(accounts)
        ..behavior.failNext(
          SampleAuthDataSource.requestSmsCodeOp,
          errorCode: 'SERVER_ERROR',
        );

      final result = await AuthRepositoryImpl(
        sample,
        tokens,
        deviceInfo,
      ).requestSmsCode(kzPhone);

      expect(
        result.swap().getOrElse(() => throw StateError('right')),
        isA<BackendFailure>(),
      );
    },
  );
}
