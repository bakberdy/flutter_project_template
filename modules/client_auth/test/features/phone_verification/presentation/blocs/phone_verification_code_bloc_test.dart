import 'dart:async';

import 'package:client_auth/src/common/domain/entities/linked_account.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/features/phone_verification/domain/entities/phone_code_step.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart';
import 'package:client_auth/src/features/phone_verification/presentation/blocs/phone_verification_code/phone_verification_code_bloc.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../support/auth_harness.dart';

class _MockVerifyPhone extends Mock implements VerifyPhoneUseCase {}

class _MockResendCode extends Mock
    implements ResendPhoneVerificationCodeUseCase {}

void main() {
  late _MockVerifyPhone verifyPhone;
  late _MockResendCode resendCode;
  late PhoneVerificationCodeBloc bloc;
  final sentAt = DateTime.utc(2026, 12, 10, 12);

  setUpAll(() {
    registerFallbackValue(
      const VerifySmsCodeParams(otpRequestId: 'otp', code: '000000'),
    );
    registerFallbackValue(
      ResendPhoneVerificationCodeParams(
        phone: kzPhone,
        shown: smsCodeRequest(sentAt),
      ),
    );
  });

  setUp(() {
    verifyPhone = _MockVerifyPhone();
    resendCode = _MockResendCode();
    bloc = PhoneVerificationCodeBloc(
      verifyPhone,
      resendCode,
      kzPhone,
      smsCodeRequest(sentAt),
    );
    addTearDown(bloc.close);
  });

  Future<void> typeCode(String code) async {
    bloc.add(PhoneVerificationCodeEvent.codeChanged(code));
    await pumpEventQueue();
  }

  test('Continue is disabled until the code is complete', () async {
    expect(bloc.state.submitButton, ButtonStatus.disabled);
    expect(bloc.state.resendButton, ButtonStatus.enabled);

    await typeCode('123');
    expect(bloc.state.submitButton, ButtonStatus.disabled);

    await typeCode('123456');
    expect(bloc.state.submitButton, ButtonStatus.enabled);
  });

  test('Continue loads while the code is checked, then is enabled again '
      'after a failure', () async {
    final pending = Completer<Either<Failure, PhoneVerificationOutcome>>();
    when(() => verifyPhone(any())).thenAnswer((_) => pending.future);
    await typeCode('123456');

    bloc.add(const PhoneVerificationCodeEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitButton, ButtonStatus.loading);
    expect(bloc.state.resendButton, ButtonStatus.disabled);

    pending.complete(const Left(NoConnectionFailure(source: 't')));
    await pumpEventQueue();
    expect(bloc.state.status, isA<ErrorStateStatus>());
    expect(bloc.state.submitButton, ButtonStatus.enabled);
    expect(bloc.state.resendButton, ButtonStatus.enabled);
  });

  test('a wrong code clears the field and disables Continue', () async {
    when(() => verifyPhone(any())).thenAnswer(
      (_) async =>
          const Left(OtpCodeInvalidFailure(attemptsLeft: 2, source: 't')),
    );
    await typeCode('123456');

    bloc.add(const PhoneVerificationCodeEvent.submitted());
    await pumpEventQueue();

    expect(bloc.state.code.value, isEmpty);
    expect(bloc.state.submitButton, ButtonStatus.disabled);
    expect(bloc.state.resendButton, ButtonStatus.enabled);
  });

  test('a verified code disables both buttons', () async {
    when(
      () => verifyPhone(any()),
    ).thenAnswer((_) async => const Right(PhoneVerified()));
    await typeCode('123456');

    bloc.add(const PhoneVerificationCodeEvent.submitted());
    await pumpEventQueue();

    expect(bloc.state.submitButton, ButtonStatus.disabled);
    expect(bloc.state.resendButton, ButtonStatus.disabled);
  });

  test('Send a new code loads, keeps Continue off, then is enabled again '
      'after a failure', () async {
    final pending = Completer<Either<Failure, PhoneCodeStep>>();
    when(() => resendCode(any())).thenAnswer((_) => pending.future);
    await typeCode('123456');

    bloc.add(const PhoneVerificationCodeEvent.resendRequested());
    await pumpEventQueue();
    expect(bloc.state.resendButton, ButtonStatus.loading);
    expect(bloc.state.submitButton, ButtonStatus.disabled);

    // Typing while the code is sent keeps Continue off.
    await typeCode('654321');
    expect(bloc.state.submitButton, ButtonStatus.disabled);

    pending.complete(const Left(NoConnectionFailure(source: 't')));
    await pumpEventQueue();
    expect(bloc.state.resendButton, ButtonStatus.enabled);
    expect(bloc.state.submitButton, ButtonStatus.enabled);
  });

  test('a new code empties the field and disables Continue', () async {
    when(() => resendCode(any())).thenAnswer(
      (_) async => Right(
        PhoneCodeStep(request: smsCodeRequest(sentAt, id: 'otp-2')),
      ),
    );
    await typeCode('123456');

    bloc.add(const PhoneVerificationCodeEvent.resendRequested());
    await pumpEventQueue();

    expect(bloc.state.request.otpRequestId, 'otp-2');
    expect(bloc.state.code.value, isEmpty);
    expect(bloc.state.resendButton, ButtonStatus.enabled);
    expect(bloc.state.submitButton, ButtonStatus.disabled);
  });

  test('closing the link step enables the buttons again', () async {
    when(() => verifyPhone(any())).thenAnswer(
      (_) async => Right(
        PhoneLinkRequired(
          linkToken: 'l' * 40,
          linkExpiresAt: sentAt.add(const Duration(minutes: 10)),
          existingAccount: const LinkedAccount(
            userId: 'user-a',
            displayName: 'Aigerim',
            isDeleted: false,
          ),
        ),
      ),
    );
    await typeCode('123456');
    bloc.add(const PhoneVerificationCodeEvent.submitted());
    await pumpEventQueue();
    expect(bloc.state.submitButton, ButtonStatus.disabled);

    bloc.add(const PhoneVerificationCodeEvent.linkStepClosed());
    await pumpEventQueue();

    expect(bloc.state.outcome, isNull);
    expect(bloc.state.submitButton, ButtonStatus.enabled);
    expect(bloc.state.resendButton, ButtonStatus.enabled);
  });
}
