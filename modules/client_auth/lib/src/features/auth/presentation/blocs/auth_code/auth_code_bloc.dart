import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/verify_sms_code_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_code_bloc.freezed.dart';
part 'auth_code_event.dart';
part 'auth_code_state.dart';

/// The code step of the SMS sign-in (BRQ-01 S3.3–S3.4, R7, A8, A9).
@injectable
class AuthCodeBloc extends Bloc<AuthCodeEvent, AuthCodeState> {
  AuthCodeBloc(
    this._verifySmsCode,
    this._requestSmsCode,
    @factoryParam PhoneNumber phone,
    @factoryParam SmsCodeRequest request,
  ) : super(AuthCodeState(phone: phone, request: request)) {
    on<_Submitted>(_onSubmitted);
    on<_Edited>(_onEdited);
    on<_ResendRequested>(_onResendRequested);
  }

  final VerifySmsCodeUseCase _verifySmsCode;
  final RequestSmsCodeUseCase _requestSmsCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AuthCodeState> emit,
  ) async {
    // A verified code is used up: a re-completed field must not resend it.
    if (state.status.isLoading ||
        state.status.isSuccess ||
        state.resendStatus.isLoading) {
      return;
    }
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _verifySmsCode(
      VerifySmsCodeParams(
        otpRequestId: state.request.otpRequestId,
        code: event.code,
      ),
    );
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (outcome) => emit(
        state.copyWith(status: const StateStatus.success(), outcome: outcome),
      ),
    );
  }

  void _onEdited(_Edited event, Emitter<AuthCodeState> emit) {
    if (state.status.isError) {
      emit(state.copyWith(status: const StateStatus.initial()));
    }
  }

  Future<void> _onResendRequested(
    _ResendRequested event,
    Emitter<AuthCodeState> emit,
  ) async {
    if (state.status.isLoading || state.resendStatus.isLoading) return;
    emit(state.copyWith(resendStatus: const StateStatus.loading()));
    final result = await _requestSmsCode(state.phone);
    result.fold(
      (failure) =>
          emit(state.copyWith(resendStatus: StateStatus.error(failure))),
      (request) => emit(
        state.copyWith(
          request: request,
          resendStatus: const StateStatus.success(),
          // The old code's error does not apply to the new one.
          status: const StateStatus.initial(),
        ),
      ),
    );
  }
}
