import 'dart:async';

import 'package:client_auth/src/common/data/repositories/in_memory_registration_token_repository.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/verify_sms_code_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_phone/presentation/blocs/auth_code/auth_code_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/auth_harness.dart';

void main() {
  setUpAll(AuthHarness.setUpAll);

  late MockAuthRepository repository;

  setUp(() => repository = MockAuthRepository());

  group('AuthCodeBloc', () {
    AuthCodeBloc codeBloc() {
      final bloc = AuthCodeBloc(
        VerifySmsCodeUseCase(
          repository,
          InMemoryRegistrationTokenRepository(),
          MockAccountRestrictionRepository(),
        ),
        RequestSmsCodeUseCase(repository),
        kzPhone,
        smsCodeRequest(DateTime.utc(2026)),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    test('a verified code disables Continue for good', () async {
      final pending = Completer<Either<Failure, SignInOutcome>>();
      when(
        () => repository.verifySmsCode(any()),
      ).thenAnswer((_) => pending.future);
      final bloc = codeBloc()
        ..add(const AuthCodeEvent.codeChanged('000000'))
        ..add(const AuthCodeEvent.submitted());
      await pumpEventQueue();
      expect(bloc.state.submitButton, ButtonStatus.loading);
      expect(bloc.state.resendButton, ButtonStatus.disabled);

      pending.complete(
        const Right(SignedIn(userId: 'user-1', consentRequired: false)),
      );
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.success());
      expect(bloc.state.submitButton, ButtonStatus.disabled);
    });

    test('a new code is sent with Continue disabled meanwhile', () async {
      final pending = Completer<SmsCodeRequestResult>();
      when(
        () => repository.requestSmsCode(any()),
      ).thenAnswer((_) => pending.future);
      final bloc = codeBloc()..add(const AuthCodeEvent.resendRequested());
      await pumpEventQueue();
      expect(bloc.state.resendButton, ButtonStatus.loading);
      expect(bloc.state.submitButton, ButtonStatus.disabled);

      pending.complete(Right(smsCodeRequest(DateTime.utc(2027))));
      await pumpEventQueue();
      expect(bloc.state.resendButton, ButtonStatus.enabled);
      // The new code starts empty.
      expect(bloc.state.submitButton, ButtonStatus.disabled);
      expect(bloc.state.code.value, isEmpty);
    });

    test('Continue is enabled once the code is complete', () async {
      final bloc = codeBloc()..add(const AuthCodeEvent.codeChanged('12345'));
      await pumpEventQueue();
      expect(bloc.state.submitButton, ButtonStatus.disabled);

      bloc.add(const AuthCodeEvent.codeChanged('123456'));
      await pumpEventQueue();
      expect(bloc.state.submitButton, ButtonStatus.enabled);
    });

    test('a wrong code is cleared and shown; an unusable one locks the '
        'field until a new code', () async {
      when(() => repository.verifySmsCode(any())).thenAnswer(
        (_) async =>
            const Left(OtpCodeInvalidFailure(attemptsLeft: 2, source: 't')),
      );
      final bloc = codeBloc()
        ..add(const AuthCodeEvent.codeChanged('000000'))
        ..add(const AuthCodeEvent.submitted());
      await pumpEventQueue();
      expect(bloc.state.code.value, isEmpty);
      expect(bloc.state.code.failure, isA<OtpCodeInvalidFailure>());
      expect(bloc.state.code.enabled, isTrue);
      expect(bloc.state.submitButton, ButtonStatus.disabled);

      when(() => repository.verifySmsCode(any())).thenAnswer(
        (_) async => const Left(OtpCodeExpiredFailure(source: 't')),
      );
      bloc
        ..add(const AuthCodeEvent.codeChanged('111111'))
        ..add(const AuthCodeEvent.submitted());
      await pumpEventQueue();
      expect(bloc.state.code.enabled, isFalse);
      expect(bloc.state.submitButton, ButtonStatus.disabled);

      when(
        () => repository.requestSmsCode(any()),
      ).thenAnswer((_) async => Right(smsCodeRequest(DateTime.utc(2027))));
      bloc.add(const AuthCodeEvent.resendRequested());
      await pumpEventQueue();
      expect(bloc.state.code.enabled, isTrue);
      expect(bloc.state.code.failure, isNull);
    });

    test('ignores a second code while one is being verified', () async {
      final pending = Completer<Either<Failure, SignInOutcome>>();
      when(() => repository.verifySmsCode(any()))
          .thenAnswer((_) => pending.future);
      final bloc = codeBloc()
        ..add(const AuthCodeEvent.codeChanged('000000'))
        ..add(const AuthCodeEvent.submitted())
        ..add(const AuthCodeEvent.submitted());
      await pumpEventQueue();
      pending.complete(
        const Right(SignedIn(userId: 'user-1', consentRequired: false)),
      );
      await pumpEventQueue();

      expect(bloc.state.outcome, isA<SignedIn>());
      verify(() => repository.verifySmsCode(any())).called(1);
    });
  });
}
