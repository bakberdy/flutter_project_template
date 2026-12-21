import 'package:client_auth/src/common/data/repositories/in_memory_registration_token_repository.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/registration_token.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/verify_sms_code_use_case.dart';
import 'package:clock/clock.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/auth_harness.dart';

void main() {
  setUpAll(AuthHarness.setUpAll);

  late MockAuthRepository repository;
  late MockAccountRestrictionRepository restrictions;

  setUp(() {
    repository = MockAuthRepository();
    restrictions = MockAccountRestrictionRepository();
  });

  group('RequestSmsCodeUseCase', () {
    final invalid = <String, PhoneNumber>{
      'incomplete': const PhoneNumber(
        dialCode: '+1',
        nationalNumber: '20255',
        nationalLength: 10,
      ),
      'too long': const PhoneNumber(
        dialCode: '+1',
        nationalNumber: '20255501432',
        nationalLength: 10,
      ),
      'leading zero': const PhoneNumber(
        dialCode: '+0',
        nationalNumber: '2025550143',
        nationalLength: 10,
      ),
    };
    for (final MapEntry(key: name, value: phone) in invalid.entries) {
      test('rejects an $name number without a request', () async {
        final result = await RequestSmsCodeUseCase(repository)(phone);

        expect(
          result.fold((failure) => failure, (_) => null),
          isA<InvalidPhoneNumberFailure>(),
        );
        verifyNever(() => repository.requestSmsCode(any()));
      });
    }

    test('requests a code for a full number', () async {
      final request = smsCodeRequest(DateTime.utc(2026, 11, 27, 10));
      when(() => repository.requestSmsCode(kzPhone))
          .thenAnswer((_) async => Right(request));

      final result = await RequestSmsCodeUseCase(repository)(kzPhone);

      expect(result, Right<Failure, dynamic>(request));
    });
  });

  group('VerifySmsCodeUseCase', () {
    const params = VerifySmsCodeParams(otpRequestId: 'otp-1', code: '000000');

    test('holds the registration token of a new number', () async {
      final holder = InMemoryRegistrationTokenRepository();
      final token = RegistrationToken(
        value: 'r' * 40,
        expiresAt: clock.now().add(const Duration(minutes: 30)),
      );
      when(() => repository.verifySmsCode(params))
          .thenAnswer((_) async => Right(RegistrationRequired(token: token)));

      await VerifySmsCodeUseCase(repository, holder, restrictions)(params);

      expect(holder.current, token);
    });

    test('drops a held token when an account signs in', () async {
      final holder = InMemoryRegistrationTokenRepository()
        ..hold(
          RegistrationToken(
            value: 'r' * 40,
            expiresAt: clock.now().add(const Duration(minutes: 30)),
          ),
        );
      when(() => repository.verifySmsCode(params)).thenAnswer(
        (_) async =>
            const Right(SignedIn(userId: 'user-1', consentRequired: false)),
      );

      await VerifySmsCodeUseCase(repository, holder, restrictions)(params);

      expect(holder.current, isNull);
      verify(restrictions.clear).called(1);
    });

    test('holds the restriction of a restricted session', () async {
      final holder = InMemoryRegistrationTokenRepository();
      const restriction = AccountRestriction(
        status: UserStatus.suspended,
        reason: 'Spam',
      );
      when(() => repository.verifySmsCode(params)).thenAnswer(
        (_) async => const Right(
          SignedIn(
            userId: 'user-1',
            consentRequired: false,
            restriction: restriction,
          ),
        ),
      );

      await VerifySmsCodeUseCase(repository, holder, restrictions)(params);

      verify(() => restrictions.hold(restriction)).called(1);
      verifyNever(restrictions.clear);
    });

    test('leaves the restriction alone for a new number', () async {
      final holder = InMemoryRegistrationTokenRepository();
      when(() => repository.verifySmsCode(params)).thenAnswer(
        (_) async => Right(
          RegistrationRequired(
            token: RegistrationToken(
              value: 'r' * 40,
              expiresAt: clock.now().add(const Duration(minutes: 30)),
            ),
          ),
        ),
      );

      await VerifySmsCodeUseCase(repository, holder, restrictions)(params);

      verifyNever(restrictions.clear);
      verifyNever(() => restrictions.hold(any()));
    });
  });

  test('an expired registration token is not handed out', () {
    final holder = InMemoryRegistrationTokenRepository();
    withClock(Clock.fixed(DateTime.utc(2026, 11, 27, 10)), () {
      holder.hold(
        RegistrationToken(
          value: 'r' * 40,
          expiresAt: DateTime.utc(2026, 11, 27, 10, 30),
        ),
      );
      expect(holder.current, isNotNull);
    });
    withClock(Clock.fixed(DateTime.utc(2026, 11, 27, 10, 30)), () {
      expect(holder.current, isNull);
    });
  });
}
