import 'package:client_auth/src/features/auth/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/features/auth/domain/entities/apple_credential.dart';
import 'package:client_auth/src/features/auth/domain/entities/identity_provider.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/features/auth/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/verify_phone_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/auth_harness.dart';
import '../../../../support/phone_verification_harness.dart';

void main() {
  setUpAll(PhoneVerificationHarness.setUpAll);

  late MockAuthRepository repository;
  late MockAppleIdentityProvider apple;
  late MockGoogleIdentityProvider google;
  late RegistrationTokenHolder holder;
  late MockAccountRestrictionHolder restrictionHolder;

  setUp(() {
    repository = MockAuthRepository();
    apple = MockAppleIdentityProvider();
    google = MockGoogleIdentityProvider();
    holder = InMemoryRegistrationTokenHolder();
    restrictionHolder = MockAccountRestrictionHolder();
  });

  const credential = AppleCredential(identityToken: 'token', nonce: 'nonce');

  group('SignInWithAppleUseCase', () {
    test('a cancelled sheet fails without calling the backend', () async {
      const cancelled = ProviderSignInCancelledFailure(
        provider: IdentityProvider.apple,
        source: 'test',
      );
      when(apple.requestCredential)
          .thenAnswer((_) async => const Left(cancelled));

      final result = await SignInWithAppleUseCase(
        apple,
        repository,
        holder,
        restrictionHolder,
      )(const NoParams());

      expect(result, const Left<Failure, SignInOutcome>(cancelled));
      verifyNever(() => repository.signInWithApple(any()));
    });

    test('a new identity holds its registration token (S4.2)', () async {
      final token = RegistrationToken(
        value: 'r' * 40,
        expiresAt: clock.now().add(const Duration(minutes: 30)),
      );
      when(apple.requestCredential)
          .thenAnswer((_) async => const Right(credential));
      when(() => repository.signInWithApple(credential))
          .thenAnswer((_) async => Right(RegistrationRequired(token: token)));

      await SignInWithAppleUseCase(
        apple,
        repository,
        holder,
        restrictionHolder,
      )(const NoParams());

      expect(holder.current, token);
    });

    test('reports availability from the provider', () {
      when(() => apple.isAvailable).thenReturn(const Right(true));

      expect(
        SignInWithAppleUseCase(
          apple,
          repository,
          holder,
          restrictionHolder,
        ).isAvailable,
        isTrue,
      );
    });
  });

  group('SignInWithGoogleUseCase', () {
    test('a sign-in clears a held registration token', () async {
      holder.hold(
        RegistrationToken(
          value: 'old',
          expiresAt: clock.now().add(const Duration(minutes: 30)),
        ),
      );
      when(google.requestIdToken).thenAnswer((_) async => const Right('id'));
      when(() => repository.signInWithGoogle('id')).thenAnswer(
        (_) async =>
            const Right(SignedIn(userId: 'user-1', consentRequired: false)),
      );

      final result = await SignInWithGoogleUseCase(
        google,
        repository,
        holder,
        restrictionHolder,
      )(const NoParams());

      expect(result.isRight(), isTrue);
      expect(holder.current, isNull);
    });
  });

  group('restriction of a provider sign-in (A19)', () {
    const restriction = AccountRestriction(
      status: UserStatus.banned,
      reason: 'Fraud',
    );

    Future<void> signInViaApple(SignedIn outcome) async {
      when(apple.requestCredential)
          .thenAnswer((_) async => const Right(credential));
      when(() => repository.signInWithApple(credential))
          .thenAnswer((_) async => Right(outcome));
      await SignInWithAppleUseCase(
        apple,
        repository,
        holder,
        restrictionHolder,
      )(const NoParams());
    }

    Future<void> signInViaGoogle(SignedIn outcome) async {
      when(google.requestIdToken).thenAnswer((_) async => const Right('id'));
      when(() => repository.signInWithGoogle('id'))
          .thenAnswer((_) async => Right(outcome));
      await SignInWithGoogleUseCase(
        google,
        repository,
        holder,
        restrictionHolder,
      )(const NoParams());
    }

    const restricted = SignedIn(
      userId: 'u',
      consentRequired: false,
      restriction: restriction,
    );
    const normal = SignedIn(userId: 'u', consentRequired: false);

    test('Apple: a restricted sign-in holds, a normal one clears', () async {
      await signInViaApple(restricted);
      verify(() => restrictionHolder.hold(restriction)).called(1);

      await signInViaApple(normal);
      verify(restrictionHolder.clear).called(1);
    });

    test('Google: a restricted sign-in holds, a normal one clears', () async {
      await signInViaGoogle(restricted);
      verify(() => restrictionHolder.hold(restriction)).called(1);

      await signInViaGoogle(normal);
      verify(restrictionHolder.clear).called(1);
    });
  });

  group('RequestPhoneVerificationCodeUseCase', () {
    test('an incomplete number sends nothing (A7)', () async {
      final phoneRepository = MockPhoneVerificationRepository();

      final result = await RequestPhoneVerificationCodeUseCase(phoneRepository)(
        const PhoneNumber(
          dialCode: '+7',
          nationalNumber: '701',
          nationalLength: 10,
        ),
      );

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidPhoneNumberFailure>(),
      );
      verifyZeroInteractions(phoneRepository);
    });

    test('a full number is sent', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      when(() => phoneRepository.requestCode(kzPhone))
          .thenAnswer((_) async => Right(smsCodeRequest(DateTime.utc(2026))));

      final result = await RequestPhoneVerificationCodeUseCase(phoneRepository)(
        kzPhone,
      );

      expect(result.isRight(), isTrue);
    });

    test('PHONE_ALREADY_VERIFIED is an outcome, not an error (D5)', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      when(() => phoneRepository.requestCode(kzPhone)).thenAnswer(
        (_) async => const Left(PhoneAlreadyVerifiedFailure(source: 'test')),
      );

      final result = await RequestPhoneVerificationCodeUseCase(phoneRepository)(
        kzPhone,
      );

      expect(
        result,
        const Right<Failure, PhoneCodeRequestOutcome>(
          PhoneCodeAlreadyVerified(),
        ),
      );
    });
  });

  group('VerifyPhoneUseCase', () {
    test('PHONE_ALREADY_VERIFIED is an outcome, not an error (D5)', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      when(() => phoneRepository.verify(any())).thenAnswer(
        (_) async => const Left(PhoneAlreadyVerifiedFailure(source: 'test')),
      );

      final result = await VerifyPhoneUseCase(phoneRepository)(
        const VerifySmsCodeParams(otpRequestId: 'otp', code: '000000'),
      );

      expect(
        result,
        const Right<Failure, PhoneVerificationOutcome>(PhoneAlreadyVerified()),
      );
    });
  });
}
