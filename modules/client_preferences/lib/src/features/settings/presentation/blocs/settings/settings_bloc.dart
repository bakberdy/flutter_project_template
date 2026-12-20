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
    on<_Started>(_onStarted, transformer: restartable());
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
