import 'package:client_auth/src/features/auth/data/api/auth_api.dart';
import 'package:client_auth/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/datasources/phone_verification_remote_data_source.dart';
import 'package:client_auth/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:client_auth/src/features/auth/data/repositories/phone_verification_repository_impl.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/linked_account.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/failures/account_link_not_allowed_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/link_token_invalid_failure.dart';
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

const _device = AuthDeviceInfo(platform: ClientPlatform.ios, deviceLabel: null);

DioException _dioError(int status, String errorCode) {
  final request = RequestOptions(path: '/v1/auth');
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

void main() {
  late _MockRemote remote;
  late _MockPhoneRemote phoneRemote;
  late _MockTokenStorage tokens;
  late _MockDeviceInfo deviceInfo;
  late AuthRepositoryImpl auth;
  late PhoneVerificationRepositoryImpl phone;

  setUpAll(() {
    registerFallbackValue(
      const AuthAppleSignInRequest(
        identityToken: 'token',
        nonce: 'nonce',
        device: _device,
      ),
    );
    registerFallbackValue(
      const AuthGoogleSignInRequest(idToken: 'token', device: _device),
    );
    registerFallbackValue(const AuthSmsCodeRequest(phone: '+77011234567'));
    registerFallbackValue(
      const AuthPhoneVerifyRequest(otpRequestId: 'otp', code: '000000'),
    );
    registerFallbackValue(
      const AuthConfirmLinkRequest(linkToken: 'link', device: _device),
    );
  });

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

    test('Apple sends the token and the raw nonce; signed_in stores the '
        'tokens', () async {
      when(() => remote.signInWithApple(any()))
          .thenAnswer((_) async => AuthSignInResponse.fromJson(signedInJson));

      final result = await auth.signInWithApple(credential);

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const SignedIn(userId: 'user-1', consentRequired: false),
      );
      final body =
          verify(() => remote.signInWithApple(captureAny())).captured.single
              as AuthAppleSignInRequest;
      expect(body.identityToken, 'apple-token');
      expect(body.nonce, 'raw-nonce');
      expect(body.device.deviceLabel, 'iPhone 15');
      verifyInOrder([
        () => tokens.saveRefreshToken('refresh'),
        () => tokens.saveAccessToken('access'),
      ]);
    });

    test(
      'Google registration_required returns the token, stores none',
      () async {
        when(() => remote.signInWithGoogle(any())).thenAnswer(
          (_) async => AuthSignInResponse.fromJson(const {
            'outcome': 'registration_required',
            'registration_token': 'registration',
            'registration_expires_at': '2026-11-27T10:30:00Z',
            'identity_kind': 'google',
          }),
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
        final body =
            verify(() => remote.signInWithGoogle(captureAny())).captured.single
                as AuthGoogleSignInRequest;
        expect(body.idToken, 'google-token');
        verifyNever(() => tokens.saveAccessToken(any()));
      },
    );

    test('PROVIDER_UNAVAILABLE (503) maps to the provider failure', () async {
      when(() => remote.signInWithGoogle(any()))
          .thenThrow(_dioError(503, 'PROVIDER_UNAVAILABLE'));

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
      when(() => remote.signInWithApple(any()))
          .thenThrow(_dioError(400, 'PROVIDER_TOKEN_INVALID'));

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
  });

  group('phone verification', () {
    const params = VerifySmsCodeParams(otpRequestId: 'otp-1', code: '000000');

    test('requests a code for the E.164 number', () async {
      when(() => phoneRemote.requestCode(any())).thenAnswer(
        (_) async => AuthSmsCodeResponse.fromJson(const {
          'otp_request_id': 'otp-1',
          'code_length': 6,
          'expires_at': '2026-11-27T10:05:00Z',
          'resend_available_at': '2026-11-27T10:01:00Z',
        }),
      );

      final result = await phone.requestCode(kzPhone);

      expect(result.isRight(), isTrue);
      final body =
          verify(() => phoneRemote.requestCode(captureAny())).captured.single
              as AuthSmsCodeRequest;
      expect(body.phone, '+77011234567');
    });

    test('PHONE_ALREADY_VERIFIED maps to its failure', () async {
      when(() => phoneRemote.requestCode(any()))
          .thenThrow(_dioError(409, 'PHONE_ALREADY_VERIFIED'));

      final result = await phone.requestCode(kzPhone);

      expect(_failureOf(result), isA<PhoneAlreadyVerifiedFailure>());
    });

    test('verified', () async {
      when(() => phoneRemote.verify(any())).thenAnswer(
        (_) async => AuthPhoneVerificationResponse.fromJson(const {
          'outcome': 'verified',
          'phone_verified_at': '2026-11-27T10:02:00Z',
        }),
      );

      final result = await phone.verify(params);

      expect(
        result.getOrElse(() => throw StateError('failed')),
        const PhoneVerified(),
      );
      final body =
          verify(() => phoneRemote.verify(captureAny())).captured.single
              as AuthPhoneVerifyRequest;
      expect(body.otpRequestId, 'otp-1');
      expect(body.code, '000000');
    });

    test('link_confirmation_required names the existing account', () async {
      when(() => phoneRemote.verify(any())).thenAnswer(
        (_) async => AuthPhoneVerificationResponse.fromJson(const {
          'outcome': 'link_confirmation_required',
          'link_token': 'link',
          'link_expires_at': '2026-11-27T10:12:00Z',
          'existing_account': {
            'user_id': 'user-a',
            'display_name': 'Aigerim',
            'avatar': {
              'media_id': 'media-1',
              'url': '/media/avatar.jpg',
              'alt_text': null,
              'width': 256,
              'height': 256,
            },
            'is_deleted': false,
          },
        }),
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

    test('a confirmed link stores the tokens of account A (AC8)', () async {
      when(() => phoneRemote.confirmLink(any())).thenAnswer(
        (_) async => AuthTokensResponse.fromJson(
          Map.of(signedInJson)..remove('outcome'),
        ),
      );

      final result = await phone.confirmLink('link');

      expect(result, const Right<Failure, Unit>(unit));
      final body =
          verify(() => phoneRemote.confirmLink(captureAny())).captured.single
              as AuthConfirmLinkRequest;
      expect(body.linkToken, 'link');
      verifyInOrder([
        () => tokens.saveRefreshToken('refresh'),
        () => tokens.saveAccessToken('access'),
      ]);
    });

    test('a failed token write after the link clears the tokens', () async {
      when(() => phoneRemote.confirmLink(any())).thenAnswer(
        (_) async => AuthTokensResponse.fromJson(
          Map.of(signedInJson)..remove('outcome'),
        ),
      );
      when(() => tokens.saveAccessToken(any()))
          .thenThrow(Exception('keychain'));

      final result = await phone.confirmLink('link');

      expect(_failureOf(result), isA<UnknownFailure>());
      verify(tokens.clearTokens).called(1);
    });

    test('LINK_TOKEN_INVALID and ACCOUNT_LINK_NOT_ALLOWED map', () async {
      when(() => phoneRemote.confirmLink(any()))
          .thenThrow(_dioError(410, 'LINK_TOKEN_INVALID'));
      expect(
        _failureOf(await phone.confirmLink('link')),
        isA<LinkTokenInvalidFailure>(),
      );

      when(() => phoneRemote.confirmLink(any()))
          .thenThrow(_dioError(409, 'ACCOUNT_LINK_NOT_ALLOWED'));
      expect(
        _failureOf(await phone.confirmLink('link')),
        isA<AccountLinkNotAllowedFailure>(),
      );
    });
  });
}
