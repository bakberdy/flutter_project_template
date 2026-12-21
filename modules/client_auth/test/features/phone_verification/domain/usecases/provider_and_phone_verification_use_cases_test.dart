import 'package:client_auth/src/common/data/repositories/in_memory_registration_token_repository.dart';
import 'package:client_auth/src/common/domain/entities/apple_credential.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/common/domain/failures/phone_already_verified_failure.dart';
import 'package:client_auth/src/common/domain/failures/provider_sign_in_failure.dart';
import 'package:client_auth/src/common/domain/repositories/registration_token_repository.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_code_step.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/get_auth_providers_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/usecases/sign_in_with_provider_use_case.dart';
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
  late RegistrationTokenRepository holder;
  late MockAccountRestrictionRepository restrictions;

  setUp(() {
    repository = MockAuthRepository();
    apple = MockAppleIdentityProvider();
    google = MockGoogleIdentityProvider();
    holder = InMemoryRegistrationTokenRepository();
    restrictions = MockAccountRestrictionRepository();
  });

  const credential = AppleCredential(identityToken: 'token', nonce: 'nonce');

  group('SignInWithProviderUseCase with Apple', () {
    test('a cancelled sheet fails without calling the backend', () async {
      const cancelled = ProviderSignInCancelledFailure(
        provider: IdentityProvider.apple,
        source: 'test',
      );
      when(apple.requestCredential)
          .thenAnswer((_) async => const Left(cancelled));

      final result = await SignInWithProviderUseCase(
        apple,
        google,
        repository,
        holder,
        restrictions,
      )(IdentityProvider.apple);

      expect(result, const Left<Failure, SignInOutcome>(cancelled));
      verifyNever(() => repository.signInWithApple(any()));
    });

    test('a new identity holds its registration token', () async {
      final token = RegistrationToken(
        value: 'r' * 40,
        expiresAt: clock.now().add(const Duration(minutes: 30)),
      );
      when(apple.requestCredential)
          .thenAnswer((_) async => const Right(credential));
      when(() => repository.signInWithApple(credential))
          .thenAnswer((_) async => Right(RegistrationRequired(token: token)));

      await SignInWithProviderUseCase(
        apple,
        google,
        repository,
        holder,
        restrictions,
      )(IdentityProvider.apple);

      expect(holder.current, token);
    });

    test('offers the providers that say they are available', () {
      when(() => apple.isAvailable).thenReturn(const Right(true));
      when(
        () => google.isAvailable,
      ).thenReturn(const Left(UnknownFailure(source: 'test')));

      expect(GetAuthProvidersUseCase(apple, google)(), [
        IdentityProvider.apple,
      ]);
    });
  });

  group('SignInWithProviderUseCase with Google', () {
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

      final result = await SignInWithProviderUseCase(
        apple,
        google,
        repository,
        holder,
        restrictions,
      )(IdentityProvider.google);

      expect(result.isRight(), isTrue);
      expect(holder.current, isNull);
    });
  });

  group('restriction of a provider sign-in', () {
    const restriction = AccountRestriction(
      status: UserStatus.banned,
      reason: 'Fraud',
    );

    Future<void> signInViaApple(SignedIn outcome) async {
      when(apple.requestCredential)
          .thenAnswer((_) async => const Right(credential));
      when(() => repository.signInWithApple(credential))
          .thenAnswer((_) async => Right(outcome));
      await SignInWithProviderUseCase(
        apple,
        google,
        repository,
        holder,
        restrictions,
      )(IdentityProvider.apple);
    }

    Future<void> signInViaGoogle(SignedIn outcome) async {
      when(google.requestIdToken).thenAnswer((_) async => const Right('id'));
      when(() => repository.signInWithGoogle('id'))
          .thenAnswer((_) async => Right(outcome));
      await SignInWithProviderUseCase(
        apple,
        google,
        repository,
        holder,
        restrictions,
      )(IdentityProvider.google);
    }

    const restricted = SignedIn(
      userId: 'u',
      consentRequired: false,
      restriction: restriction,
    );
    const normal = SignedIn(userId: 'u', consentRequired: false);

    test('Apple: a restricted sign-in holds, a normal one clears', () async {
      await signInViaApple(restricted);
      verify(() => restrictions.hold(restriction)).called(1);

      await signInViaApple(normal);
      verify(restrictions.clear).called(1);
    });

    test('Google: a restricted sign-in holds, a normal one clears', () async {
      await signInViaGoogle(restricted);
      verify(() => restrictions.hold(restriction)).called(1);

      await signInViaGoogle(normal);
      verify(restrictions.clear).called(1);
    });
  });

  group('RequestPhoneVerificationCodeUseCase', () {
    test('an incomplete number sends nothing', () async {
      final phoneRepository = MockPhoneVerificationRepository();

      final result = await RequestPhoneVerificationCodeUseCase(phoneRepository)(
        const PhoneNumber(
          dialCode: '+1',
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

    test('PHONE_ALREADY_VERIFIED is an outcome, not an error', () async {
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

  group('ResendPhoneVerificationCodeUseCase', () {
    final shown = smsCodeRequest(DateTime.utc(2026));

    test('a new code replaces the shown one', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      final sent = smsCodeRequest(DateTime.utc(2026, 1, 2));
      when(
        () => phoneRepository.requestCode(kzPhone),
      ).thenAnswer((_) async => Right(sent));

      final result = await ResendPhoneVerificationCodeUseCase(
        RequestPhoneVerificationCodeUseCase(phoneRepository),
      )(ResendPhoneVerificationCodeParams(phone: kzPhone, shown: shown));

      expect(
        result,
        Right<Failure, PhoneCodeStep>(PhoneCodeStep(request: sent)),
      );
    });

    test('a phone verified meanwhile ends the flow as verified', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      when(() => phoneRepository.requestCode(kzPhone)).thenAnswer(
        (_) async => const Left(PhoneAlreadyVerifiedFailure(source: 'test')),
      );

      final result = await ResendPhoneVerificationCodeUseCase(
        RequestPhoneVerificationCodeUseCase(phoneRepository),
      )(ResendPhoneVerificationCodeParams(phone: kzPhone, shown: shown));

      expect(
        result,
        Right<Failure, PhoneCodeStep>(
          PhoneCodeStep(request: shown, outcome: const PhoneAlreadyVerified()),
        ),
      );
    });

    test('a failure stays a failure', () async {
      final phoneRepository = MockPhoneVerificationRepository();
      when(() => phoneRepository.requestCode(kzPhone)).thenAnswer(
        (_) async => const Left(NoConnectionFailure(source: 'test')),
      );

      final result = await ResendPhoneVerificationCodeUseCase(
        RequestPhoneVerificationCodeUseCase(phoneRepository),
      )(ResendPhoneVerificationCodeParams(phone: kzPhone, shown: shown));

      expect(result.isLeft(), isTrue);
    });
  });

  group('VerifyPhoneUseCase', () {
    test('PHONE_ALREADY_VERIFIED is an outcome, not an error', () async {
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
