import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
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
        // Nothing stored is "system default": the app follows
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
      const SetUserLanguageUseCaseParams(languageCode: null),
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
    emit(
      state.copyWith(
        pendingLanguageCode: event.languageCode,
        status: const StateStatus.loading(),
      ),
    );

    final result = await _setUserLanguageUseCase(
      SetUserLanguageUseCaseParams(languageCode: event.languageCode),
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
