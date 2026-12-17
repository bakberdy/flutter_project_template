import 'package:client_auth/src/features/auth/domain/entities/phone_number.dart';
import 'package:client_auth/src/features/auth/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/features/auth/domain/usecases/request_sms_code_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'auth_phone_bloc.freezed.dart';
part 'auth_phone_event.dart';
part 'auth_phone_state.dart';

/// The phone step of the SMS sign-in (BRQ-01 S3.1–S3.2).
@injectable
class AuthPhoneBloc extends Bloc<AuthPhoneEvent, AuthPhoneState> {
  AuthPhoneBloc(this._requestSmsCode) : super(const AuthPhoneState()) {
    on<_Submitted>(_onSubmitted);
    on<_Edited>(_onEdited);
    on<_CodeStepClosed>(_onCodeStepClosed);
  }

  final RequestSmsCodeUseCase _requestSmsCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<AuthPhoneState> emit,
  ) async {
    // One code per tap: ignored while sending and while the code step
    // is open.
    if (state.status.isLoading || state.status.isSuccess) return;
    emit(state.copyWith(status: const StateStatus.loading()));
    final result = await _requestSmsCode(event.phone);
    result.fold(
      (failure) => emit(state.copyWith(status: StateStatus.error(failure))),
      (request) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          phone: event.phone,
          request: request,
        ),
      ),
    );
  }

  void _onCodeStepClosed(_CodeStepClosed event, Emitter<AuthPhoneState> emit) {
    emit(state.copyWith(status: const StateStatus.initial()));
  }

  void _onEdited(_Edited event, Emitter<AuthPhoneState> emit) {
    if (state.status.isError) {
      emit(state.copyWith(status: const StateStatus.initial()));
    }
  }
}
