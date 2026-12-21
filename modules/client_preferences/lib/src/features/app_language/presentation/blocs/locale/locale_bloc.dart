import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/features/app_language/domain/entities/language_selection.dart';
import 'package:client_preferences/src/features/app_language/domain/usecases/get_user_language_use_case.dart';
import 'package:client_preferences/src/features/app_language/domain/usecases/set_user_language_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'locale_bloc.freezed.dart';
part 'locale_event.dart';
part 'locale_state.dart';

/// The interface language: maps events to states and calls one
/// use case. A new language is emitted only after it is stored, because the
/// requests read the stored one; a choice that could not be stored leaves
/// the language as it was.
@Injectable()
class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  LocaleBloc(this._getUserLanguageUseCase, this._setUserLanguageUseCase)
    : super(LocaleState(languageButtons: _buttons(null))) {
    // One queue: the language read again (on resume, or when the system
    // locales change) never overtakes a choice that is being stored.
    on<LocaleEvent>(
      (event, emit) => switch (event) {
        LocaleStarted() => _onStarted(event, emit),
        LocaleChanged() => _onLocaleChanged(event, emit),
        LocaleSystemSelected() => _onSystemSelected(event, emit),
      },
      transformer: sequential(),
    );
  }
  final GetUserLanguageUseCase _getUserLanguageUseCase;
  final SetUserLanguageUseCase _setUserLanguageUseCase;

  /// The rows: "system default", then every supported language.
  static final List<String?> _codes = [
    null,
    for (final locale in ClientPreferencesConstants.supportedLocales)
      locale.languageCode,
  ];

  /// The buttons once [languageCode] is the chosen language.
  static Map<String?, ButtonStatus> _buttons(String? languageCode) {
    final selection = LanguageSelection(languageCode);
    return {
      for (final code in _codes)
        code: ButtonStatus.fromEnabled(enabled: selection.canChoose(code)),
    };
  }

  /// The buttons while [code] is stored.
  static Map<String?, ButtonStatus> _storing(String? code) => {
    for (final row in _codes)
      row: row == code ? ButtonStatus.loading : ButtonStatus.disabled,
  };
  Future<void> _onStarted(
    LocaleStarted event,
    Emitter<LocaleState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        languageButtons: _storing(state.languageCode),
      ),
    );

    final result = await _getUserLanguageUseCase(const NoParams());

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            status: StateStatus.error(failure),
            languageButtons: _buttons(state.languageCode),
          ),
        );
      },
      (language) {
        // Nothing stored is "system default": the app follows
        // the device language, Russian when it is not supported.
        emit(
          state.copyWith(
            languageCode: language?.languageCode,
            status: const StateStatus.success(),
            languageButtons: _buttons(language?.languageCode),
          ),
        );
      },
    );
  }

  Future<void> _onSystemSelected(
    LocaleSystemSelected event,
    Emitter<LocaleState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        languageButtons: _storing(null),
      ),
    );
    final result = await _setUserLanguageUseCase(
      const SetUserLanguageUseCaseParams(languageCode: null),
    );
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          languageButtons: _buttons(state.languageCode),
        ),
      ),
      (_) => emit(
        state.copyWith(
          languageCode: null,
          status: const StateStatus.success(),
          languageButtons: _buttons(null),
        ),
      ),
    );
  }

  Future<void> _onLocaleChanged(
    LocaleChanged event,
    Emitter<LocaleState> emit,
  ) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        languageButtons: _storing(event.languageCode),
      ),
    );

    final result = await _setUserLanguageUseCase(
      SetUserLanguageUseCaseParams(languageCode: event.languageCode),
    );

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            status: StateStatus.error(failure),
            languageButtons: _buttons(state.languageCode),
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            languageCode: event.languageCode,
            status: const StateStatus.success(),
            languageButtons: _buttons(event.languageCode),
          ),
        );
      },
    );
  }
}
