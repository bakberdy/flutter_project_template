import 'dart:async';
import 'dart:ui';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/get_user_language_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_language_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'locale_bloc.freezed.dart';
part 'locale_event.dart';
part 'locale_state.dart';

/// The interface language (BRQ-14 S1): maps events to states and calls one
/// use case. A new language is emitted only after it is stored, because the
/// requests read the stored one; a choice that could not be stored leaves
/// the language as it was.
@Injectable()
class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  LocaleBloc(this._getUserLanguageUseCase, this._setUserLanguageUseCase)
    : super(const LocaleState()) {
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
  static const List<Locale> _supportedLanguageCodes =
      ClientPreferencesConstants.supportedLocales;

  void setLocale(String languageCode) {
    add(LocaleEvent.changed(languageCode));
  }

  Future<void> _onStarted(
    LocaleStarted event,
    Emitter<LocaleState> emit,
  ) async {
    emit(
      state.copyWith(
        pendingLanguageCode: state.languageCode,
        status: const StateStatus.loading(),
      ),
    );

    final result = await _getUserLanguageUseCase(const NoParams());

    result.fold(
      (Failure failure) {
        emit(state.copyWith(status: StateStatus.error(failure)));
      },
      (language) {
        // Nothing stored is "system default" (BRQ-02 R11): the app follows
        // the device language, Russian when it is not supported.
        emit(
          state.copyWith(
            languageCode: language?.languageCode,
            status: const StateStatus.success(),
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
        pendingLanguageCode: null,
        status: const StateStatus.loading(),
      ),
    );
    final result = await _setUserLanguageUseCase(
      const SetUserLanguageUseCaseParams(language: null),
    );
    result.fold(
      (Failure failure) =>
          emit(state.copyWith(status: StateStatus.error(failure))),
      (_) => emit(
        state.copyWith(
          languageCode: null,
          status: const StateStatus.success(),
        ),
      ),
    );
  }

  Future<void> _onLocaleChanged(
    LocaleChanged event,
    Emitter<LocaleState> emit,
  ) async {
    if (!_supportedLanguageCodes.any(
      (locale) => locale.languageCode == event.languageCode,
    )) {
      return;
    }

    final language = UserLanguage.fromLanguageCode(event.languageCode);
    if (language == null) {
      return;
    }

    emit(
      state.copyWith(
        pendingLanguageCode: event.languageCode,
        status: const StateStatus.loading(),
      ),
    );

    final result = await _setUserLanguageUseCase(
      SetUserLanguageUseCaseParams(language: language),
    );

    result.fold(
      (Failure failure) {
        emit(state.copyWith(status: StateStatus.error(failure)));
      },
      (_) {
        emit(
          state.copyWith(
            languageCode: event.languageCode,
            status: const StateStatus.success(),
          ),
        );
      },
    );
  }
}
