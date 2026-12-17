import 'package:client_auth/src/features/auth/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_verification_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/entities/verify_sms_code_params.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:client_auth/src/features/auth/domain/usecases/verify_phone_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_code_bloc.freezed.dart';
part 'phone_verification_code_event.dart';
part 'phone_verification_code_state.dart';

/// The code step of the phone verification (BRQ-01 R6, R7, A8, A9, A12).
@injectable
class PhoneVerificationCodeBloc
    extends Bloc<PhoneVerificationCodeEvent, PhoneVerificationCodeState> {
  PhoneVerificationCodeBloc(
    this._verifyPhone,
    this._requestCode,
    @factoryParam PhoneNumber phone,
    @factoryParam SmsCodeRequest request,
  ) : super(PhoneVerificationCodeState(phone: phone, request: request)) {
    on<_Submitted>(_onSubmitted);
    on<_Edited>(_onEdited);
    on<_ResendRequested>(_onResendRequested);
    on<_LinkStepClosed>(_onLinkStepClosed);
  }

  final VerifyPhoneUseCase _verifyPhone;
  final RequestPhoneVerificationCodeUseCase _requestCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<PhoneVerificationCodeState> emit,
  ) async {
    if (state.status.isLoading ||
        state.status.isSuccess ||
        state.resendStatus.isLoading) {
      return;
    }
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _verifyPhone(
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

  void _onEdited(_Edited event, Emitter<PhoneVerificationCodeState> emit) {
    if (state.status.isError) {
      emit(state.copyWith(status: const StateStatus.initial()));
    }
  }

  Future<void> _onResendRequested(
    _ResendRequested event,
    Emitter<PhoneVerificationCodeState> emit,
  ) async {
    if (state.status.isLoading || state.resendStatus.isLoading) return;
    emit(state.copyWith(resendStatus: const StateStatus.loading()));
    final result = await _requestCode(state.phone);
    result.fold(
      (failure) =>
          emit(state.copyWith(resendStatus: StateStatus.error(failure))),
      (outcome) => emit(switch (outcome) {
        PhoneCodeSent(:final request) => state.copyWith(
          request: request,
          resendStatus: const StateStatus.success(),
          status: const StateStatus.initial(),
        ),
        PhoneCodeAlreadyVerified() => state.copyWith(
          resendStatus: const StateStatus.success(),
          status: const StateStatus.success(),
          outcome: const PhoneAlreadyVerified(),
        ),
      }),
    );
  }

  /// Back from the link confirmation: the code step is usable again.
  void _onLinkStepClosed(
    _LinkStepClosed event,
    Emitter<PhoneVerificationCodeState> emit,
  ) {
    emit(state.copyWith(status: const StateStatus.initial(), outcome: null));
  }
}
