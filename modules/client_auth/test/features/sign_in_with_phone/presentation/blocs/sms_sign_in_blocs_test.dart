import 'dart:async';

import 'package:client_auth/src/common/data/storage/in_memory_registration_token_holder.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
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

    test('a verified code disables Continue for good', () async {
      final pending = Completer<Either<Failure, SignInOutcome>>();
      when(
        () => repository.verifySmsCode(any()),
      ).thenAnswer((_) => pending.future);
      final bloc = codeBloc()..add(const AuthCodeEvent.submitted('000000'));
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
      expect(bloc.state.submitButton, ButtonStatus.enabled);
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
