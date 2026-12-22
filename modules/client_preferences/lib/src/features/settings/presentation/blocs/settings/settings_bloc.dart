import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/common/domain/entities/consent.dart';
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
/// calls one use case. A checkbox loads while its own change is saved.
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
    _watchLanguage.connect(const NoParams()),
    onData: (result) => result.fold(
      (_) => state,
      (language) => state.copyWith(languageCode: language?.languageCode),
    ),
  );

  @override
  Future<void> close() async {
    await _watchLanguage.disconnect();
    return super.close();
  }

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
          consentButtons: {
            for (final consent in consents) consent.code: _button(consent),
          },
        ),
      ),
    );
  }

  /// A consent that cannot be withdrawn takes no change.
  static ButtonStatus _button(Consent consent) =>
      ButtonStatus.fromEnabled(enabled: consent.withdrawable);

  /// The button of [code] once its save ended with [consents] shown.
  Map<String, ButtonStatus> _settled(List<Consent> consents, String code) => {
    ...state.consentButtons,
    for (final consent in consents)
      if (consent.code == code) code: _button(consent),
  };

  Future<void> _onConsent(
    _ConsentChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final consents = state.consents;
    final button = state.consentButtons[event.code];
    if (consents == null || button == null || !button.isEnabled) return;
    emit(
      state.copyWith(
        consentButtons: {
          ...state.consentButtons,
          event.code: ButtonStatus.loading,
        },
      ),
    );
    final result = await _setConsent(
      SetConsentParams(
        consents: consents,
        code: event.code,
        granted: event.granted,
        languageCode: event.languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          consentButtons: _settled(state.consents ?? consents, event.code),
          saveFailure: failure,
          failureSerial: state.failureSerial + 1,
        ),
      ),
      (consents) => emit(
        state.copyWith(
          consents: consents,
          consentButtons: _settled(consents, event.code),
        ),
      ),
    );
  }
}
