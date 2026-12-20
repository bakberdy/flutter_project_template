import 'dart:async';

import 'package:client_preferences/src/features/app_theme/domain/usecases/load_user_theme_use_case.dart';
import 'package:client_preferences/src/features/app_theme/domain/usecases/resolve_applied_theme_use_case.dart';
import 'package:client_preferences/src/features/app_theme/domain/usecases/set_user_theme_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'theme_bloc.freezed.dart';
part 'theme_event.dart';
part 'theme_state.dart';

@Injectable()
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc(
    this._loadUserThemeUseCase,
    this._setUserThemeUseCase,
    this._resolveAppliedTheme,
  ) : super(const ThemeState()) {
    on<ThemeStarted>(_onStarted);
    on<ThemeModeChanged>(_onModeChanged);
    on<ThemeSystemRefreshed>(_onSystemRefreshed);
  }
  final LoadUserThemeUseCase _loadUserThemeUseCase;
  final SetUserThemeUseCase _setUserThemeUseCase;
  final ResolveAppliedThemeUseCase _resolveAppliedTheme;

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
            appliedThemeMode: _resolveAppliedTheme(
              themeMode: userTheme,
              systemThemeMode: event.systemThemeMode,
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
        appliedThemeMode: _resolveAppliedTheme(
          themeMode: event.mode,
          systemThemeMode: state.systemThemeMode,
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

  /// An unchanged theme emits an equal state, which the Bloc drops.
  void _onSystemRefreshed(
    ThemeSystemRefreshed event,
    Emitter<ThemeState> emit,
  ) => emit(
    state.copyWith(
      systemThemeMode: event.systemThemeMode,
      appliedThemeMode: _resolveAppliedTheme(
        themeMode: state.themeMode,
        systemThemeMode: event.systemThemeMode,
      ),
    ),
  );
}
