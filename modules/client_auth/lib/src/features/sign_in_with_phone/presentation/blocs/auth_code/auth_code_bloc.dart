import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/entities/verify_sms_code_params.dart';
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
    on<_Edited>(_onEdited);
    on<_ResendRequested>(_onResendRequested, transformer: droppable());
  }

  final VerifySmsCodeUseCase _verifySmsCode;
  final RequestSmsCodeUseCase _requestSmsCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AuthCodeState> emit,
  ) async {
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
  void _onEdited(_Edited event, Emitter<AuthCodeState> emit) => emit(
    state.copyWith(
      status: state.status.isError ? const StateStatus.initial() : state.status,
    ),
  );

  Future<void> _onResendRequested(
    _ResendRequested event,
    Emitter<AuthCodeState> emit,
  ) async {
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
          submitButton: ButtonStatus.enabled,
        ),
      ),
      (request) => emit(
        state.copyWith(
          request: request,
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
