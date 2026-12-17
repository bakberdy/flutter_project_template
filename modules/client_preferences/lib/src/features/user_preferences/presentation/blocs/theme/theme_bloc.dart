import 'dart:async';

import 'package:client_preferences/src/features/user_preferences/domain/usecases/load_user_theme_use_case.dart';
import 'package:client_preferences/src/features/user_preferences/domain/usecases/set_user_theme_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'theme_bloc.freezed.dart';
part 'theme_event.dart';
part 'theme_state.dart';

UserTheme _resolveAppliedThemeMode(
  UserTheme? themeMode,
  UserTheme? systemThemeMode,
) {
  switch (themeMode) {
    case UserTheme.system:
    case null:
      return systemThemeMode ?? UserTheme.light;
    case UserTheme.light:
    case UserTheme.dark:
      return themeMode;
  }
}

@Injectable()
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(this._loadUserThemeUseCase, this._setUserThemeUseCase)
    : super(const ThemeState()) {
    on<ThemeStarted>(_onStarted);
    on<ThemeModeChanged>(_onModeChanged);
    on<ThemeSystemRefreshed>(_onSystemRefreshed);
  }
  final LoadUserThemeUseCase _loadUserThemeUseCase;
  final SetUserThemeUseCase _setUserThemeUseCase;

  void setThemeMode(UserTheme mode) {
    add(ThemeEvent.modeChanged(mode));
  }

  void start({required UserTheme systemThemeMode}) {
    add(ThemeEvent.started(systemThemeMode));
  }

  void applySystemThemeMode(UserTheme systemThemeMode) {
    add(ThemeEvent.systemRefreshed(systemThemeMode));
  }

  Future<void> _onStarted(ThemeStarted event, Emitter<ThemeState> emit) async {
    emit(state.copyWith(status: const StateStatus.loading()));

    final result = await _loadUserThemeUseCase(const NoParams());
    if (emit.isDone) return;

    result.fold(
      (Failure failure) {
        emit(state.copyWith(status: StateStatus.error(failure)));
      },
      (UserTheme userTheme) {
        emit(
          state.copyWith(
            themeMode: userTheme,
            systemThemeMode: event.systemThemeMode,
            appliedThemeMode: _resolveAppliedThemeMode(
              userTheme,
              event.systemThemeMode,
            ),
            status: const StateStatus.success(),
          ),
        );
      },
    );
  }

  Future<void> _onModeChanged(
    ThemeModeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    emit(
      state.copyWith(
        themeMode: event.mode,
        systemThemeMode: state.systemThemeMode,
        appliedThemeMode: _resolveAppliedThemeMode(
          event.mode,
          state.systemThemeMode,
        ),
        status: const StateStatus.loading(),
      ),
    );

    final result = await _setUserThemeUseCase(
      SetUserThemeUseCaseParams(theme: event.mode),
    );

    result.fold(
      (Failure failure) {
        emit(state.copyWith(status: StateStatus.error(failure)));
      },
      (_) {
        emit(state.copyWith(status: const StateStatus.success()));
      },
    );
  }

  void _onSystemRefreshed(
    ThemeSystemRefreshed event,
    Emitter<ThemeState> emit,
  ) {
    final hasSystemModeChanged = event.systemThemeMode != state.systemThemeMode;
    if (!hasSystemModeChanged && state.themeMode != UserTheme.system) {
      return;
    }

    final appliedThemeMode = _resolveAppliedThemeMode(
      state.themeMode,
      event.systemThemeMode,
    );
    if (!hasSystemModeChanged && appliedThemeMode == state.appliedThemeMode) {
      return;
    }

    emit(
      state.copyWith(
        systemThemeMode: event.systemThemeMode,
        appliedThemeMode: appliedThemeMode,
        status: const StateStatus.success(),
      ),
    );
  }
}
