import 'dart:async';

import 'package:client_auth/src/common/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/sign_in/presentation/blocs/auth_phone/auth_phone_bloc.dart';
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

  group('AuthPhoneBloc', () {
    test('ignores Get code while a code is being sent', () async {
      final pending = Completer<SmsCodeRequestResult>();
      when(() => repository.requestSmsCode(any()))
          .thenAnswer((_) => pending.future);
      final bloc = AuthPhoneBloc(RequestSmsCodeUseCase(repository));
      addTearDown(bloc.close);

      bloc
        ..add(const AuthPhoneEvent.submitted(kzPhone))
        ..add(const AuthPhoneEvent.submitted(kzPhone));
      await pumpEventQueue();
      pending.complete(Right(smsCodeRequest(DateTime.utc(2026))));
      await pumpEventQueue();

      verify(() => repository.requestSmsCode(any())).called(1);
    });

    test(
      'ignores Get code while the code step is open, until it closes',
      () async {
        when(() => repository.requestSmsCode(any()))
            .thenAnswer((_) async => Right(smsCodeRequest(DateTime.utc(2026))));
        final bloc = AuthPhoneBloc(RequestSmsCodeUseCase(repository));
        addTearDown(bloc.close);

        bloc.add(const AuthPhoneEvent.submitted(kzPhone));
        await pumpEventQueue();
        expect(bloc.state.status, const StateStatus.success());
        bloc.add(const AuthPhoneEvent.submitted(kzPhone));
        await pumpEventQueue();
        verify(() => repository.requestSmsCode(any())).called(1);

        bloc
          ..add(const AuthPhoneEvent.codeStepClosed())
          ..add(const AuthPhoneEvent.submitted(kzPhone));
        await pumpEventQueue();
        verify(() => repository.requestSmsCode(any())).called(1);
      },
    );
  });

  group('AuthCodeBloc', () {
    AuthCodeBloc codeBloc() {
      final bloc = AuthCodeBloc(
        VerifySmsCodeUseCase(
          repository,
          InMemoryRegistrationTokenHolder(),
          MockAccountRestrictionHolder(),
        ),
        RequestSmsCodeUseCase(repository),
        kzPhone,
        smsCodeRequest(DateTime.utc(2026)),
      );
      addTearDown(bloc.close);
      return bloc;
    }

    test('never verifies the used code again after a sign-in', () async {
      when(() => repository.verifySmsCode(any())).thenAnswer(
        (_) async =>
            const Right(SignedIn(userId: 'user-1', consentRequired: false)),
      );
      final bloc = codeBloc()..add(const AuthCodeEvent.submitted('000000'));
      await pumpEventQueue();
      expect(bloc.state.status, const StateStatus.success());

      bloc.add(const AuthCodeEvent.submitted('000000'));
      await pumpEventQueue();

      verify(() => repository.verifySmsCode(any())).called(1);
    });

    test('ignores a second code while one is being verified', () async {
      final pending = Completer<Either<Failure, SignInOutcome>>();
      when(() => repository.verifySmsCode(any()))
          .thenAnswer((_) => pending.future);
      final bloc = codeBloc()
        ..add(const AuthCodeEvent.submitted('000000'))
        ..add(const AuthCodeEvent.submitted('111111'));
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
