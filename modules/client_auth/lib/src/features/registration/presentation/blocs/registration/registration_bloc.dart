import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/update_registration_consents_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'registration_bloc.freezed.dart';
part 'registration_event.dart';
part 'registration_state.dart';

/// The registration flow: consents, then the display name. Each event calls
/// one use case.
@injectable
class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc(this._loadData, this._updateConsents, this._registerUser)
    : super(const RegistrationState()) {
    on<_Started>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(loadStatus: const StateStatus.loading()),
        event.languageCode,
      ),
      transformer: restartable(),
    );
    on<_Retried>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(retryButton: ButtonStatus.loading),
        event.languageCode,
      ),
      transformer: restartable(),
    );
    on<_DocumentsChanged>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(
          loadStatus: const StateStatus.loading(),
          continueButton: ButtonStatus.disabled,
        ),
        event.languageCode,
        grantedIds: const {},
      ),
      transformer: restartable(),
    );
    on<_ConsentChanged>(_onConsentChanged, transformer: sequential());
    on<_DisplayNameChanged>(_onDisplayNameChanged);
    on<_Submitted>(_onSubmitted, transformer: droppable());
  }

  final LoadRegistrationDataUseCase _loadData;
  final UpdateRegistrationConsentsUseCase _updateConsents;
  final RegisterUserUseCase _registerUser;

  Future<void> _onLoad(
    Emitter<RegistrationState> emit,
    RegistrationState loading,
    String languageCode, {
    Set<String>? grantedIds,
  }) async {
    emit(loading);
    final result = await _loadData(
      LoadRegistrationDataParams(
        languageCode: languageCode,
        grantedIds: grantedIds ?? state.data?.grantedIds ?? const {},
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (data) => emit(
        _shown(data).copyWith(
          loadStatus: const StateStatus.success(),
          retryButton: ButtonStatus.enabled,
          submitButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onConsentChanged(
    _ConsentChanged event,
    Emitter<RegistrationState> emit,
  ) async {
    final data = state.data;
    if (data == null) return;
    final result = await _updateConsents(
      UpdateRegistrationConsentsParams(
        data: data,
        id: event.id,
        granted: event.granted,
      ),
    );
    result.fold((_) {}, (updated) => emit(_shown(updated)));
  }

  /// The edited name: an error shown for the previous one no longer
  /// applies.
  void _onDisplayNameChanged(
    _DisplayNameChanged event,
    Emitter<RegistrationState> emit,
  ) => emit(
    state.copyWith(
      name: FieldState(value: event.displayName, isDirty: true),
      submitStatus: state.submitStatus.isError
          ? const StateStatus.initial()
          : state.submitStatus,
    ),
  );

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(
      state.copyWith(
        submitStatus: const StateStatus.loading(),
        submitButton: ButtonStatus.loading,
      ),
    );
    final result = await _registerUser(
      RegisterUserParams(
        consents: state.data?.consents ?? const [],
        grantedIds: state.data?.grantedIds ?? const {},
        displayName: state.name.value,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          submitStatus: StateStatus.error(failure),
          name: failure is DisplayNameFailure
              ? state.name.copyWith(
                  status: FieldStatus.invalid,
                  failure: failure,
                )
              : state.name,
          submitButton: ButtonStatus.enabled,
        ),
      ),
      // A created account is used up: the flow closes.
      (_) => emit(
        state.copyWith(
          submitStatus: const StateStatus.success(),
          submitButton: ButtonStatus.disabled,
        ),
      ),
    );
  }

  RegistrationState _shown(RegistrationData data) => state.copyWith(
    data: data,
    continueButton: ButtonStatus.fromEnabled(enabled: data.requiredGranted),
  );
}
