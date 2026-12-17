import 'package:client_auth/src/features/registration/domain/entities/register_user_params.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/usecases/load_registration_data_use_case.dart';
import 'package:client_auth/src/features/registration/domain/usecases/register_user_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'registration_bloc.freezed.dart';
part 'registration_event.dart';
part 'registration_state.dart';

/// The registration flow (BRQ-01 S5): consents, date of birth, then name,
/// interests and city. Loading and submitting each call one use case.
@injectable
class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  RegistrationBloc(this._loadData, this._registerUser)
    : super(const RegistrationState()) {
    on<_Started>(_onStarted);
    on<_C1Changed>(_onC1Changed);
    on<_C5Changed>(_onC5Changed);
    on<_DateOfBirthChanged>(_onDateOfBirthChanged);
    on<_DisplayNameChanged>(_onDisplayNameChanged);
    on<_InterestToggled>(_onInterestToggled);
    on<_CityChanged>(_onCityChanged);
    on<_Submitted>(_onSubmitted);
  }

  final LoadRegistrationDataUseCase _loadData;
  final RegisterUserUseCase _registerUser;

  /// Loads in [_Started.languageCode]; a newer start (another language)
  /// wins over a load still running.
  Future<void> _onStarted(
    _Started event,
    Emitter<RegistrationState> emit,
  ) async {
    final languageCode = event.languageCode;
    // A retry keeps the error on screen; its Retry button shows the load.
    final retrying = state.loadStatus.isError;
    emit(
      state.copyWith(
        languageCode: languageCode,
        loadStatus: retrying ? state.loadStatus : const StateStatus.loading(),
        retrying: retrying,
        // New document versions need a new consent.
        c1Granted: !event.resetConsents && state.c1Granted,
        c5Granted: !event.resetConsents && state.c5Granted,
      ),
    );
    final result = await _loadData(languageCode);
    if (state.languageCode != languageCode) return;
    result.fold(
      (failure) => emit(
        state.copyWith(loadStatus: StateStatus.error(failure), retrying: false),
      ),
      (data) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          retrying: false,
          data: data,
          // A city chosen before a reload stays when it is still offered.
          // A first load takes the city and the interests the user chose as
          // a guest (BRQ-01 S2 step 3, AC11), when the catalog still has them.
          cityId: data.cities.any((city) => city.id == state.cityId)
              ? state.cityId
              : data.cities.any((city) => city.id == data.guestChoices.cityId)
              ? data.guestChoices.cityId
              : data.defaultCityId,
          // Interests no longer offered are dropped.
          interestIds: {
            for (final id
                in state.interestIds.isEmpty
                    ? data.guestChoices.interestIds
                    : state.interestIds)
              if (data.categories.any((category) => category.id == id)) id,
          },
        ),
      ),
    );
  }

  void _onC1Changed(_C1Changed event, Emitter<RegistrationState> emit) =>
      emit(state.copyWith(c1Granted: event.granted));

  void _onC5Changed(_C5Changed event, Emitter<RegistrationState> emit) =>
      emit(state.copyWith(c5Granted: event.granted));

  void _onDateOfBirthChanged(
    _DateOfBirthChanged event,
    Emitter<RegistrationState> emit,
  ) => emit(state.copyWith(dateOfBirth: event.dateOfBirth));

  void _onDisplayNameChanged(
    _DisplayNameChanged event,
    Emitter<RegistrationState> emit,
  ) => emit(
    state.copyWith(
      displayName: event.displayName,
      // The name's error no longer applies to the edited name.
      submitStatus: switch (state.submitStatus) {
        ErrorStateStatus(:final failure) when failure is DisplayNameFailure =>
          const StateStatus.initial(),
        final status => status,
      },
    ),
  );

  void _onInterestToggled(
    _InterestToggled event,
    Emitter<RegistrationState> emit,
  ) => emit(
    state.copyWith(
      interestIds: event.selected
          ? {...state.interestIds, event.id}
          : ({...state.interestIds}..remove(event.id)),
    ),
  );

  void _onCityChanged(_CityChanged event, Emitter<RegistrationState> emit) =>
      emit(state.copyWith(cityId: event.cityId));

  Future<void> _onSubmitted(
    _Submitted event,
    Emitter<RegistrationState> emit,
  ) async {
    final data = state.data;
    final dateOfBirth = state.dateOfBirth;
    final cityId = state.cityId;
    // A created account is used up: the flow closes on success.
    if (data == null ||
        dateOfBirth == null ||
        cityId == null ||
        state.submitStatus.isLoading ||
        state.submitStatus.isSuccess) {
      return;
    }
    emit(state.copyWith(submitStatus: const StateStatus.loading()));
    final result = await _registerUser(
      RegisterUserParams(
        c1Granted: state.c1Granted,
        c5Granted: state.c5Granted,
        documents: data.documents,
        dateOfBirth: dateOfBirth,
        displayName: state.displayName,
        interestIds: state.interestIds.toList(),
        cityId: cityId,
      ),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(submitStatus: StateStatus.error(failure))),
      (_) => emit(state.copyWith(submitStatus: const StateStatus.success())),
    );
  }
}
