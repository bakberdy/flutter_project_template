import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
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
    on<_Edited>(_onEdited);
    on<_ResendRequested>(_onResendRequested, transformer: droppable());
    on<_LinkStepClosed>(
      (event, emit) => emit(
        state.copyWith(
          status: const StateStatus.initial(),
          outcome: null,
          submitButton: ButtonStatus.enabled,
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
        code: event.code,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          submitButton: ButtonStatus.enabled,
          resendButton: ButtonStatus.enabled,
        ),
      ),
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
  void _onEdited(_Edited event, Emitter<PhoneVerificationCodeState> emit) =>
      emit(
        state.copyWith(
          status: state.status.isError
              ? const StateStatus.initial()
              : state.status,
        ),
      );

  Future<void> _onResendRequested(
    _ResendRequested event,
    Emitter<PhoneVerificationCodeState> emit,
  ) async {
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
          submitButton: ButtonStatus.enabled,
        ),
      ),
      (step) => emit(
        state.copyWith(
          request: step.request,
          outcome: step.outcome,
          resendStatus: const StateStatus.success(),
          resendButton: ButtonStatus.enabled,
          submitButton: ButtonStatus.enabled,
          // The old code's error does not apply to the new one.
          status: const StateStatus.initial(),
        ),
      ),
    );
  }
}
