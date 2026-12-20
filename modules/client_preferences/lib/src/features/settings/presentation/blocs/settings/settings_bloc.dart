import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/features/app_language/domain/app_language_domain.dart';
import 'package:client_preferences/src/features/consents/domain/consents_domain.dart';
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
  SettingsBloc(this._load, this._setConsent, this._watchLanguage)
    : super(const SettingsState()) {
    on<_LanguageWatched>(_onLanguageWatched, transformer: restartable());
    on<_Started>(
      (event, emit) => _onLoad(
        emit,
        event.languageCode,
        loading: state.copyWith(loadStatus: const StateStatus.loading()),
      ),
      transformer: restartable(),
    );
    on<_Retried>(
      (event, emit) => _onLoad(
        emit,
        event.languageCode,
        loading: state.copyWith(retryButton: ButtonStatus.loading),
      ),
      transformer: restartable(),
    );
    on<_ConsentChanged>(_onConsent);
  }

  final LoadConsentsUseCase _load;
  final SetConsentUseCase _setConsent;
  final WatchUserLanguageUseCase _watchLanguage;

  Future<void> _onLanguageWatched(
    _LanguageWatched event,
    Emitter<SettingsState> emit,
  ) => emit.forEach(
    _watchLanguage(),
    onData: (language) => state.copyWith(languageCode: language?.languageCode),
  );

  Future<void> _onLoad(
    Emitter<SettingsState> emit,
    String languageCode, {
    required SettingsState loading,
  }) async {
    emit(loading);
    final result = await _load(languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (consents) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          consents: consents,
          retryButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onConsent(
    _ConsentChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final consents = state.consents;
    if (consents == null || state.saving.contains(event.code)) return;
    emit(state.copyWith(saving: {...state.saving, event.code}));
    final result = await _setConsent(
      SetConsentParams(
        consents: consents,
        code: event.code,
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
      (consents) => emit(state.copyWith(saving: saving, consents: consents)),
    );
  }
}
