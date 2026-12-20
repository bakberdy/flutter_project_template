import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_invalid_failure.dart';
import 'package:client_auth/src/common/domain/failures/otp_code_unusable_failure.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/usecases/verify_sms_code_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_code_bloc.freezed.dart';
part 'auth_code_event.dart';
part 'auth_code_state.dart';

/// The code step of the SMS sign-in. Each event calls one use case; while
/// one runs, the other button is disabled.
@injectable
class AuthCodeBloc extends Bloc<AuthCodeEvent, AuthCodeState> {
  AuthCodeBloc(
    this._verifySmsCode,
    this._requestSmsCode,
    @factoryParam PhoneNumber phone,
    @factoryParam SmsCodeRequest request,
  ) : super(AuthCodeState(phone: phone, request: request)) {
    on<_Submitted>(_onSubmitted, transformer: droppable());
    on<_CodeChanged>(_onCodeChanged);
    on<_ResendRequested>(_onResendRequested, transformer: droppable());
  }

  final VerifySmsCodeUseCase _verifySmsCode;
  final RequestSmsCodeUseCase _requestSmsCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AuthCodeState> emit,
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
    final result = await _verifySmsCode(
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
      // A verified code is used up: nothing can be sent again.
      (outcome) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          outcome: outcome,
          submitButton: ButtonStatus.disabled,
        ),
      ),
    );
  }

  /// The edited code: an error shown for the previous one no longer
  /// applies.
  void _onCodeChanged(_CodeChanged event, Emitter<AuthCodeState> emit) {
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
    Emitter<AuthCodeState> emit,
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
    final result = await _requestSmsCode(state.phone);
    result.fold(
      (failure) => emit(
        state.copyWith(
          resendStatus: StateStatus.error(failure),
          resendButton: ButtonStatus.enabled,
          submitButton: _submitFor(state.code),
        ),
      ),
      (request) => emit(
        state.copyWith(
          request: request,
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
