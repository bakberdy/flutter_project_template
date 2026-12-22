import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/domain/entities/phone_number.dart';
import 'package:client_auth/src/common/domain/entities/sign_in_outcome.dart';
import 'package:client_auth/src/common/domain/entities/sms_code_request.dart';
import 'package:client_auth/src/common/domain/failures/invalid_phone_number_failure.dart';
import 'package:client_auth/src/features/sign_in_with_phone/domain/sign_in_with_phone_domain.dart';
import 'package:client_auth/src/features/sign_in_with_provider/domain/sign_in_with_provider_domain.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'sign_in_bloc.freezed.dart';
part 'sign_in_event.dart';
part 'sign_in_state.dart';

/// The sign-in screen: the SMS code request and "Continue with" a provider.
/// Each event calls one use case. While one sign-in runs, or once a code
/// step or a finished sign-in is open, every other button is disabled.
@injectable
class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc(this._getProviders, this._requestSmsCode, this._signInWithProvider)
    : super(const SignInState()) {
    on<_Started>(_onStarted);
    on<_CodeRequested>(_onCodeRequested, transformer: droppable());
    on<_CountryChanged>(
      (event, emit) => emit(_edited(state.copyWith(country: event.country))),
    );
    on<_NumberChanged>(
      (event, emit) => emit(
        _edited(
          state.copyWith(number: FieldState(value: event.text, isDirty: true)),
        ),
      ),
    );
    on<_CodeStepClosed>(
      (event, emit) =>
          emit(_idle().copyWith(codeStatus: const StateStatus.initial())),
    );
    on<_ProviderRequested>(_onProviderRequested, transformer: droppable());
    on<_FollowUpClosed>(
      (event, emit) => emit(
        _idle().copyWith(
          providerStatus: const StateStatus.initial(),
          outcome: null,
        ),
      ),
    );
  }

  final GetAuthProvidersUseCase _getProviders;
  final RequestSmsCodeUseCase _requestSmsCode;
  final SignInWithProviderUseCase _signInWithProvider;

  Future<void> _onStarted(_Started event, Emitter<SignInState> emit) async {
    final result = await _getProviders(const NoParams());
    result.fold(
      (_) {},
      (providers) => emit(
        state.copyWith(
          country: DsCountry.forRegion(event.region),
          providerButtons: {
            for (final provider in providers) provider: ButtonStatus.enabled,
          },
        ),
      ),
    );
  }

  Future<void> _onCodeRequested(
    _CodeRequested event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      _busy().copyWith(
        codeStatus: const StateStatus.loading(),
        getCodeButton: ButtonStatus.loading,
      ),
    );
    final country = state.country;
    final phone = PhoneNumber(
      dialCode: country.dialCode,
      nationalNumber: country.nationalDigits(state.number.value),
      nationalLength: country.nationalLength,
    );
    final result = await _requestSmsCode(phone);
    result.fold(
      (failure) => emit(
        _idle().copyWith(
          codeStatus: StateStatus.error(failure),
          number: failure is InvalidPhoneNumberFailure
              ? state.number.copyWith(
                  status: FieldStatus.invalid,
                  failure: failure,
                )
              : state.number,
        ),
      ),
      // The code step opens; the buttons stay disabled until it closes.
      (request) => emit(
        _busy().copyWith(
          codeStatus: const StateStatus.success(),
          phone: phone,
          request: request,
        ),
      ),
    );
  }

  /// The edited number: an error shown for the previous one no longer
  /// applies.
  SignInState _edited(SignInState edited) => edited.copyWith(
    number: edited.number.copyWith(status: FieldStatus.pure, failure: null),
    codeStatus: edited.codeStatus.isError
        ? const StateStatus.initial()
        : edited.codeStatus,
  );

  Future<void> _onProviderRequested(
    _ProviderRequested event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      _busy(running: event.provider)
          .copyWith(providerStatus: const StateStatus.loading(), outcome: null),
    );
    final result = await _signInWithProvider(event.provider);
    result.fold(
      (failure) =>
          emit(_idle().copyWith(providerStatus: StateStatus.error(failure))),
      // A finished sign-in closes the flow; the buttons stay disabled.
      (outcome) => emit(
        _busy().copyWith(
          providerStatus: const StateStatus.success(),
          outcome: outcome,
        ),
      ),
    );
  }

  /// Every button enabled.
  SignInState _idle() => state.copyWith(
    getCodeButton: ButtonStatus.enabled,
    providerButtons: {
      for (final provider in state.providerButtons.keys)
        provider: ButtonStatus.enabled,
    },
  );

  /// Every button disabled, but [running]'s, which loads.
  SignInState _busy({IdentityProvider? running}) => state.copyWith(
    getCodeButton: ButtonStatus.disabled,
    providerButtons: {
      for (final provider in state.providerButtons.keys)
        provider: provider == running
            ? ButtonStatus.loading
            : ButtonStatus.disabled,
    },
  );
}
