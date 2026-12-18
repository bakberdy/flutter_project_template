import 'package:client_auth/src/common/data/models/device_description.dart';
import 'package:client_auth/src/common/data/models/session_tokens.dart';
import 'package:client_auth/src/common/data/sample/sample_accounts.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_auth_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_otp.dart';
import 'package:client_auth/src/features/auth/data/datasources/sample_phone_verification_data_source.dart';
import 'package:client_auth/src/features/auth/data/models/linked_account_model.dart';
import 'package:client_auth/src/features/auth/data/models/phone_verification_result.dart';
import 'package:client_auth/src/features/auth/data/models/sign_in_result.dart';
import 'package:client_auth/src/features/auth/data/models/sms_code_challenge.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/data/repositories/phone_verification_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/linked_account.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/link_token_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/auth_harness.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockPhoneRemote extends Mock
    implements PhoneVerificationRemoteDataSource {}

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

DioException _dioError(int status, String errorCode) {
  final request = RequestOptions(path: '/auth');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Map<String, dynamic>>(
      requestOptions: request,
      statusCode: status,
      data: {
        'message': 'Localized',
        'code': status,
        'details': {
          'type': 'snackbar',
          'status_code': status,
          'error_code': errorCode,
        },
      },
    ),
  );
}

Failure? _failureOf<T>(Either<Failure, T> result) =>
    result.fold((failure) => failure, (_) => null);

const _tokens = SessionTokens(accessToken: 'access', refreshToken: 'refresh');

void main() {
  setUpAll(
    () => registerFallbackValue(
      const DeviceDescription(platform: DevicePlatform.other),
    ),
  );

  late _MockRemote remote;
  late _MockPhoneRemote phoneRemote;
  late _MockTokenStorage tokens;
  late _MockDeviceInfo deviceInfo;
  late AuthRepositoryImpl auth;
  late PhoneVerificationRepositoryImpl phone;

  setUp(() {
    remote = _MockRemote();
    phoneRemote = _MockPhoneRemote();
    tokens = _MockTokenStorage();
    deviceInfo = _MockDeviceInfo();
    auth = AuthRepositoryImpl(remote, tokens, deviceInfo);
    phone = PhoneVerificationRepositoryImpl(phoneRemote, tokens, deviceInfo);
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

  group('provider sign-in', () {
    const credential = AppleCredential(
      identityToken: 'apple-token',
      nonce: 'raw-nonce',
    );

    test('Apple sends the token and the raw nonce; a signed-in answer stores '
        'the tokens', () async {
      when(
        () => remote.signInWithApple(
          identityToken: any(named: 'identityToken'),
          nonce: any(named: 'nonce'),
          device: any(named: 'device'),
        ),
      ).thenAnswer(
        (_) async => const SignedInResult(userId: 'user-1', tokens: _tokens),
      );

      final result = await auth.signInWithApple(credential);

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const SignedIn(userId: 'user-1', consentRequired: false),
      );
      final captured =
          verify(
                () => remote.signInWithApple(
                  identityToken: 'apple-token',
                  nonce: 'raw-nonce',
                  device: captureAny(named: 'device'),
                ),
              ).captured.single
              as DeviceDescription;
      expect(captured.label, 'iPhone 15');
      verifyInOrder([
        () => tokens.saveRefreshToken('refresh'),
        () => tokens.saveAccessToken('access'),
      ]);
    });

    test(
      'Google registration answer returns the token, stores none',
      () async {
        when(
          () => remote.signInWithGoogle(
            idToken: any(named: 'idToken'),
            device: any(named: 'device'),
          ),
        ).thenAnswer(
          (_) async => RegistrationRequiredResult(
            registrationToken: 'registration',
            expiresAt: DateTime.utc(2026, 11, 27, 10, 30),
          ),
        );

        final result = await auth.signInWithGoogle('google-token');

        expect(
          result.getOrElse(() => throw StateError('failed')),
          RegistrationRequired(
            token: RegistrationToken(
              value: 'registration',
              expiresAt: DateTime.utc(2026, 11, 27, 10, 30),
            ),
          ),
        );
        verify(
          () => remote.signInWithGoogle(
            idToken: 'google-token',
            device: any(named: 'device'),
          ),
        ).called(1);
        verifyNever(() => tokens.saveAccessToken(any()));
      },
    );

    test('PROVIDER_UNAVAILABLE (503) maps to the provider failure', () async {
      when(
        () => remote.signInWithGoogle(
          idToken: any(named: 'idToken'),
          device: any(named: 'device'),
        ),
      ).thenThrow(_dioError(503, 'PROVIDER_UNAVAILABLE'));

      final result = await auth.signInWithGoogle('google-token');

      expect(
        _failureOf(result),
        isA<ProviderUnavailableFailure>().having(
          (f) => f.provider,
          'provider',
          IdentityProvider.google,
        ),
      );
    });

    test('PROVIDER_TOKEN_INVALID maps to the provider failure', () async {
      when(
        () => remote.signInWithApple(
          identityToken: any(named: 'identityToken'),
          nonce: any(named: 'nonce'),
          device: any(named: 'device'),
        ),
      ).thenThrow(_dioError(400, 'PROVIDER_TOKEN_INVALID'));

      final result = await auth.signInWithApple(credential);

      expect(
        _failureOf(result),
        isA<ProviderTokenInvalidFailure>().having(
          (f) => f.provider,
          'provider',
          IdentityProvider.apple,
        ),
      );
    });

    test(
      'the sample data registers a new identity, then signs it in',
      () async {
        final accounts = SampleAccounts();
        final onSample = AuthRepositoryImpl(
          SampleAuthDataSource(accounts),
          tokens,
          deviceInfo,
        );

        final first = await onSample.signInWithApple(credential);
        accounts.seedProvider(
          SampleProvider.apple,
          SampleAccount(userId: 'user-apple'),
        );
        final second = await onSample.signInWithApple(credential);

        expect(
          first.getOrElse(() => throw StateError('failed')),
          isA<RegistrationRequired>(),
        );
        expect(
          second.getOrElse(() => throw StateError('failed')),
          const SignedIn(userId: 'user-apple', consentRequired: false),
        );
      },
    );
  });

  group('phone verification', () {
    const params = VerifySmsCodeParams(
      otpRequestId: 'otp-1',
      code: SampleOtp.validCode,
    );

    test('requests a code for the E.164 number', () async {
      when(() => phoneRemote.requestCode(any())).thenAnswer(
        (_) async => SmsCodeChallenge(
          otpRequestId: 'otp-1',
          codeLength: 6,
          expiresAt: DateTime.utc(2026, 11, 27, 10, 5),
          resendAvailableAt: DateTime.utc(2026, 11, 27, 10, 1),
        ),
      );

      final result = await phone.requestCode(kzPhone);

      expect(result.isRight(), isTrue);
      verify(() => phoneRemote.requestCode('+77011234567')).called(1);
    });

    test('PHONE_ALREADY_VERIFIED maps to its failure', () async {
      when(() => phoneRemote.requestCode(any()))
          .thenThrow(_dioError(409, 'PHONE_ALREADY_VERIFIED'));

      final result = await phone.requestCode(kzPhone);

      expect(_failureOf(result), isA<PhoneAlreadyVerifiedFailure>());
    });

    test('verified', () async {
      when(
        () => phoneRemote.verify(
          otpRequestId: any(named: 'otpRequestId'),
          code: any(named: 'code'),
        ),
      ).thenAnswer((_) async => const PhoneVerifiedResult());

      final result = await phone.verify(params);

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const PhoneVerified(),
      );
      verify(
        () => phoneRemote.verify(
          otpRequestId: 'otp-1',
          code: SampleOtp.validCode,
        ),
      ).called(1);
    });

    test('a link answer names the existing account', () async {
      when(
        () => phoneRemote.verify(
          otpRequestId: any(named: 'otpRequestId'),
          code: any(named: 'code'),
        ),
      ).thenAnswer(
        (_) async => PhoneLinkRequiredResult(
          linkToken: 'link',
          linkExpiresAt: DateTime.utc(2026, 11, 27, 10, 12),
          existingAccount: const LinkedAccountModel(
            userId: 'user-a',
            displayName: 'Aigerim',
            avatarUrl: '/media/avatar.jpg',
          ),
        ),
      );

      final result = await phone.verify(params);

      expect(
        result.getOrElse(() => throw StateError('failed')),
        PhoneLinkRequired(
          linkToken: 'link',
          linkExpiresAt: DateTime.utc(2026, 11, 27, 10, 12),
          existingAccount: const LinkedAccount(
            userId: 'user-a',
            displayName: 'Aigerim',
            avatarUrl: '/media/avatar.jpg',
            isDeleted: false,
          ),
        ),
      );
    });

    test('a confirmed link stores the tokens of the other account', () async {
      when(
        () => phoneRemote.confirmLink(
          linkToken: any(named: 'linkToken'),
          device: any(named: 'device'),
        ),
      ).thenAnswer((_) async => _tokens);

      final result = await phone.confirmLink('link');

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => phoneRemote.confirmLink(
          linkToken: 'link',
          device: any(named: 'device'),
        ),
      ).called(1);
      verifyInOrder([
        () => tokens.saveRefreshToken('refresh'),
        () => tokens.saveAccessToken('access'),
      ]);
    });

    test('a failed token write after the link clears the tokens', () async {
      when(
        () => phoneRemote.confirmLink(
          linkToken: any(named: 'linkToken'),
          device: any(named: 'device'),
        ),
      ).thenAnswer((_) async => _tokens);
      when(() => tokens.saveAccessToken(any()))
          .thenThrow(Exception('keychain'));

      final result = await phone.confirmLink('link');

      expect(_failureOf(result), isA<UnknownFailure>());
      verify(tokens.clearTokens).called(1);
    });

    test('LINK_TOKEN_INVALID and ACCOUNT_LINK_NOT_ALLOWED map', () async {
      when(
        () => phoneRemote.confirmLink(
          linkToken: any(named: 'linkToken'),
          device: any(named: 'device'),
        ),
      ).thenThrow(_dioError(410, 'LINK_TOKEN_INVALID'));
      expect(
        _failureOf(await phone.confirmLink('link')),
        isA<LinkTokenInvalidFailure>(),
      );

      when(
        () => phoneRemote.confirmLink(
          linkToken: any(named: 'linkToken'),
          device: any(named: 'device'),
        ),
      ).thenThrow(_dioError(409, 'ACCOUNT_LINK_NOT_ALLOWED'));
      expect(
        _failureOf(await phone.confirmLink('link')),
        isA<AccountLinkNotAllowedFailure>(),
      );
    });
  });

  group('phone verification on the sample data source', () {
    late SampleAccounts accounts;
    late SamplePhoneVerificationDataSource sample;
    late PhoneVerificationRepositoryImpl onSample;

    setUp(() {
      accounts = SampleAccounts()
        ..signIn(SampleAccount(userId: 'user-me', phoneVerified: false));
      sample = SamplePhoneVerificationDataSource(accounts);
      onSample = PhoneVerificationRepositoryImpl(sample, tokens, deviceInfo);
    });

    PhoneNumber numberOf(String e164) => PhoneNumber(
      dialCode: '+1',
      nationalNumber: e164.substring(2),
      nationalLength: e164.length - 2,
    );

    Future<VerifySmsCodeParams> sendCode(String e164, String code) async {
      final sent = (await onSample.requestCode(
        numberOf(e164),
      )).getOrElse(() => throw StateError('failed'));
      return VerifySmsCodeParams(otpRequestId: sent.otpRequestId, code: code);
    }

    test('a free number is verified for the signed-in account', () async {
      final result = await onSample.verify(
        await sendCode('+15551234567', SampleOtp.validCode),
      );

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const PhoneVerified(),
      );
      expect(accounts.current?.phoneVerified, isTrue);
    });

    test('a number of another account offers the link', () async {
      final result = await onSample.verify(
        await sendCode(SampleAccounts.ownedPhone, SampleOtp.validCode),
      );

      expect(
        result.getOrElse(() => throw StateError('failed')),
        isA<PhoneLinkRequired>().having(
          (o) => o.existingAccount.displayName,
          'name',
          'Alex',
        ),
      );
    });

    test('confirming the link signs in the other account', () async {
      final link = (await onSample.verify(
        await sendCode(SampleAccounts.ownedPhone, SampleOtp.validCode),
      )).getOrElse(() => throw StateError('failed')) as PhoneLinkRequired;

      final result = await onSample.confirmLink(link.linkToken);

      expect(result, const Right<Failure, Unit>(unit));
      expect(accounts.current?.userId, 'user-owner');
      verify(() => tokens.saveAccessToken(any())).called(1);
    });

    test('a link token nobody issued is invalid', () async {
      final result = await onSample.confirmLink('made-up');

      expect(_failureOf(result), isA<LinkTokenInvalidFailure>());
    });

    test('a wrong code keeps the attempts left', () async {
      final result = await onSample.verify(
        await sendCode('+15551234567', '000000'),
      );

      expect(
        _failureOf(result),
        isA<OtpCodeInvalidFailure>().having(
          (f) => f.attemptsLeft,
          'attemptsLeft',
          2,
        ),
      );
    });

    test('an account whose phone is verified cannot verify again', () async {
      accounts.signIn(SampleAccount(userId: 'user-me'));

      final result = await onSample.verify(
        await sendCode('+15551234567', SampleOtp.validCode),
      );

      expect(_failureOf(result), isA<PhoneAlreadyVerifiedFailure>());
    });
  });
}
