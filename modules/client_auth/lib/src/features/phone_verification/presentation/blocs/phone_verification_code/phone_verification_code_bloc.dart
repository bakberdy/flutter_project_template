import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/resend_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/verify_phone_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_code_bloc.freezed.dart';
part 'phone_verification_code_event.dart';
part 'phone_verification_code_state.dart';

/// The code step of the phone verification. Each event calls one use case;
/// while one runs, the other button is disabled.
@injectable
class PhoneVerificationCodeBloc
    extends Bloc<PhoneVerificationCodeEvent, PhoneVerificationCodeState> {
  PhoneVerificationCodeBloc(
    this._verifyPhone,
    this._resendCode,
    @factoryParam PhoneNumber phone,
    @factoryParam SmsCodeRequest request,
  ) : super(PhoneVerificationCodeState(phone: phone, request: request)) {
    on<_Submitted>(_onSubmitted, transformer: droppable());
    on<_CodeChanged>(_onCodeChanged);
    on<_ResendRequested>(_onResendRequested, transformer: droppable());
    on<_LinkStepClosed>(
      (event, emit) => emit(
        state.copyWith(
          status: const StateStatus.initial(),
          outcome: null,
          submitButton: _submitFor(state.code),
          resendButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  final VerifyPhoneUseCase _verifyPhone;
  final ResendPhoneVerificationCodeUseCase _resendCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<PhoneVerificationCodeState> emit,
  ) async {
    // A verified code is used up: a re-completed field sends nothing.
    if (!state.submitButton.isEnabled) return;
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        submitButton: ButtonStatus.loading,
        resendButton: ButtonStatus.disabled,
      ),
    );
    final result = await _verifyPhone(
      VerifySmsCodeParams(
        otpRequestId: state.request.otpRequestId,
        code: state.code.value,
      ),
    );
    result.fold(
      (failure) {
        final code = switch (failure) {
          // The wrong code is cleared; an unusable one needs a new code.
          OtpCodeInvalidFailure() || OtpCodeUnusableFailure() => FieldState(
            value: '',
            status: FieldStatus.invalid,
            failure: failure,
            enabled: failure is! OtpCodeUnusableFailure,
          ),
          _ => state.code,
        };
        emit(
          state.copyWith(
            status: StateStatus.error(failure),
            code: code,
            submitButton: _submitFor(code),
            resendButton: ButtonStatus.enabled,
          ),
        );
      },
      (outcome) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          outcome: outcome,
          submitButton: ButtonStatus.disabled,
          resendButton: ButtonStatus.disabled,
        ),
      ),
    );
  }

  /// The edited code: an error shown for the previous one no longer
  /// applies.
  void _onCodeChanged(
    _CodeChanged event,
    Emitter<PhoneVerificationCodeState> emit,
  ) {
    final code = FieldState(value: event.text, isDirty: true);
    emit(
      state.copyWith(
        code: code,
        status: state.status.isError
            ? const StateStatus.initial()
            : state.status,
        // Continue stays off while a new code is sent.
        submitButton: state.resendButton.isLoading
            ? state.submitButton
            : _submitFor(code),
      ),
    );
  }

  /// Continue is enabled for a usable code the request accepts.
  ButtonStatus _submitFor(FieldState<String> code) => ButtonStatus.fromEnabled(
    enabled: code.enabled && state.request.accepts(code.value),
  );

  Future<void> _onResendRequested(
    _ResendRequested event,
    Emitter<PhoneVerificationCodeState> emit,
  ) async {
    // Nothing is sent while the code is checked or once it is verified.
    if (!state.resendButton.isEnabled) return;
    emit(
      state.copyWith(
        resendStatus: const StateStatus.loading(),
        resendButton: ButtonStatus.loading,
        submitButton: ButtonStatus.disabled,
      ),
    );
    final result = await _resendCode(
      ResendPhoneVerificationCodeParams(
        phone: state.phone,
        shown: state.request,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          resendStatus: StateStatus.error(failure),
          resendButton: ButtonStatus.enabled,
          submitButton: _submitFor(state.code),
        ),
      ),
      (step) => emit(
        state.copyWith(
          request: step.request,
          outcome: step.outcome,
          resendStatus: const StateStatus.success(),
          resendButton: ButtonStatus.enabled,
          // The new code starts empty.
          code: const FieldState(value: ''),
          submitButton: ButtonStatus.disabled,
          // The old code's error does not apply to the new one.
          status: const StateStatus.initial(),
        ),
      ),
    );
  }
}
