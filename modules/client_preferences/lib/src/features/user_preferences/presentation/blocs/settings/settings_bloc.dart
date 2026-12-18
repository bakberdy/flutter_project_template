import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/user_preferences/domain/entities/consent.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_consents_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_consent_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'settings_bloc.freezed.dart';
part 'settings_event.dart';
part 'settings_state.dart';

/// The consents of the Settings screen. Maps events to states; each event
/// calls one use case. A checkbox is inert while its own change is saved.
@injectable
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._load, this._setConsent) : super(const SettingsState()) {
    on<_Started>(_onStarted, transformer: restartable());
    on<_ConsentChanged>(_onConsent);
  }

  final LoadConsentsUseCase _load;
  final SetConsentUseCase _setConsent;

  Future<void> _onStarted(_Started event, Emitter<SettingsState> emit) async {
    emit(state.copyWith(loadStatus: const StateStatus.loading()));
    final result = await _load(event.languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          loadFailure: failure,
        ),
      ),
      (consents) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          consents: consents,
          loadFailure: null,
        ),
      ),
    );
  }

  Future<void> _onConsent(
    _ConsentChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final consent = state.consents
        ?.where((consent) => consent.code == event.code)
        .firstOrNull;
    if (consent == null || state.saving.contains(event.code)) return;
    emit(state.copyWith(saving: {...state.saving, event.code}));
    final result = await _setConsent(
      SetConsentParams(
        consent: consent,
        granted: event.granted,
        languageCode: event.languageCode,
      ),
    );
    final saving = {...state.saving}..remove(event.code);
    result.fold(
      (failure) => emit(
        state.copyWith(
          saving: saving,
          saveFailure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (saved) => emit(
        state.copyWith(
          saving: saving,
          consents: [
            for (final consent in state.consents ?? const <Consent>[])
              if (consent.code == saved.code) saved else consent,
          ],
        ),
      ),
    );
  }
}
