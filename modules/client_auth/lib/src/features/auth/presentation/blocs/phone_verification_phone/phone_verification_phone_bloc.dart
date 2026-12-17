import 'package:client_auth/src/features/auth/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_phone_bloc.freezed.dart';
part 'phone_verification_phone_event.dart';
part 'phone_verification_phone_state.dart';

/// The phone step of the phone verification (BRQ-01 R6).
@injectable
class PhoneVerificationPhoneBloc
    extends Bloc<PhoneVerificationPhoneEvent, PhoneVerificationPhoneState> {
  PhoneVerificationPhoneBloc(this._requestCode)
    : super(const PhoneVerificationPhoneState()) {
    on<_Submitted>(_onSubmitted);
    on<_Edited>(_onEdited);
    on<_CodeStepClosed>(_onCodeStepClosed);
  }

  final RequestPhoneVerificationCodeUseCase _requestCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<PhoneVerificationPhoneState> emit,
  ) async {
    if (state.status.isLoading || state.status.isSuccess) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _requestCode(event.phone);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (outcome) => emit(switch (outcome) {
        PhoneCodeSent(:final request) => state.copyWith(
          status: const StateStatus.success(),
          phone: event.phone,
          request: request,
        ),
        PhoneCodeAlreadyVerified() => state.copyWith(
          status: const StateStatus.success(),
          alreadyVerified: true,
        ),
      }),
    );
  }

  void _onCodeStepClosed(
    _CodeStepClosed event,
    Emitter<PhoneVerificationPhoneState> emit,
  ) {
    emit(state.copyWith(status: const StateStatus.initial()));
  }

  void _onEdited(_Edited event, Emitter<PhoneVerificationPhoneState> emit) {
    if (state.status.isError) {
      emit(state.copyWith(status: const StateStatus.initial()));
    }
  }
}
