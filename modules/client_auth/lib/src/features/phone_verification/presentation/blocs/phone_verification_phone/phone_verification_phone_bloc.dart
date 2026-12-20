import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/phone_code_request_outcome.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/phone_verification/domain/usecases/request_phone_verification_code_use_case.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'phone_verification_phone_bloc.freezed.dart';
part 'phone_verification_phone_event.dart';
part 'phone_verification_phone_state.dart';

/// The phone step of the phone verification. Each event calls one use case.
@injectable
class PhoneVerificationPhoneBloc
    extends Bloc<PhoneVerificationPhoneEvent, PhoneVerificationPhoneState> {
  PhoneVerificationPhoneBloc(this._requestCode)
    : super(const PhoneVerificationPhoneState()) {
    on<_Started>(
      (event, emit) =>
          emit(state.copyWith(country: DsCountry.forRegion(event.region))),
    );
    on<_Submitted>(_onSubmitted, transformer: droppable());
    on<_CountryChanged>(
      (event, emit) => emit(_edited(state.copyWith(country: event.country))),
    );
    on<_NumberChanged>(
      (event, emit) => emit(
        _edited(
          state.copyWith(
            number: FieldState(value: event.text, isDirty: true),
          ),
        ),
      ),
    );
    on<_CodeStepClosed>(
      (event, emit) => emit(
        state.copyWith(
          status: const StateStatus.initial(),
          getCodeButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  final RequestPhoneVerificationCodeUseCase _requestCode;

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<PhoneVerificationPhoneState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        getCodeButton: ButtonStatus.loading,
      ),
    );
    final country = state.country;
    final phone = PhoneNumber(
      dialCode: country.dialCode,
      nationalNumber: country.nationalDigits(state.number.value),
      nationalLength: country.nationalLength,
    );
    final result = await _requestCode(phone);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          number: failure is InvalidPhoneNumberFailure
              ? state.number.copyWith(
                  status: FieldStatus.invalid,
                  failure: failure,
                )
              : state.number,
          getCodeButton: ButtonStatus.enabled,
        ),
      ),
      (outcome) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          phone: phone,
          outcome: outcome,
          getCodeButton: ButtonStatus.disabled,
        ),
      ),
    );
  }

  /// The edited number: an error shown for the previous one no longer
  /// applies.
  PhoneVerificationPhoneState _edited(PhoneVerificationPhoneState edited) =>
      edited.copyWith(
        number: edited.number.copyWith(
          status: FieldStatus.pure,
          failure: null,
        ),
        status: edited.status.isError
            ? const StateStatus.initial()
            : edited.status,
      );
}
