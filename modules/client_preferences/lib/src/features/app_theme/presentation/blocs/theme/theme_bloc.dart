import 'dart:async';

import 'package:client_preferences/src/features/app_theme/domain/entities/theme_selection.dart';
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
  ) : super(ThemeState(themeButtons: _buttons(null))) {
    on<ThemeStarted>(_onStarted);
    on<ThemeModeChanged>(_onModeChanged);
    on<ThemeSystemRefreshed>(_onSystemRefreshed);
  }
  final LoadUserThemeUseCase _loadUserThemeUseCase;
  final SetUserThemeUseCase _setUserThemeUseCase;
  final ResolveAppliedThemeUseCase _resolveAppliedTheme;

  /// The buttons once [theme] is the chosen theme.
  static Map<UserTheme, ButtonStatus> _buttons(UserTheme? theme) {
    final selection = ThemeSelection(theme);
    return {
      for (final choice in UserTheme.values)
        choice: ButtonStatus.fromEnabled(enabled: selection.canChoose(choice)),
    };
  }

  /// The buttons while [theme] is read or stored.
  static Map<UserTheme, ButtonStatus> _storing(UserTheme? theme) => {
    for (final choice in UserTheme.values)
      choice: choice == theme ? ButtonStatus.loading : ButtonStatus.disabled,
  };

  Future<void> _onStarted(ThemeStarted event, Emitter<ThemeState> emit) async {
    emit(
      state.copyWith(
        status: const StateStatus.loading(),
        themeButtons: _storing(state.themeMode),
      ),
    );

    final result = await _loadUserThemeUseCase(const NoParams());
    if (emit.isDone) return;

    await result.fold(
      (Failure failure) => Future.sync(
        () => emit(
          state.copyWith(
            status: StateStatus.error(failure),
            themeButtons: _buttons(state.themeMode),
          ),
        ),
      ),
      (UserTheme userTheme) async {
        final applied = await _resolveAppliedTheme(
          ResolveAppliedThemeParams(
            themeMode: userTheme,
            systemThemeMode: event.systemThemeMode,
          ),
        );
        if (emit.isDone) return;
        applied.fold(
          (_) {},
          (appliedThemeMode) => emit(
            state.copyWith(
              themeMode: userTheme,
              systemThemeMode: event.systemThemeMode,
              appliedThemeMode: appliedThemeMode,
              status: const StateStatus.success(),
              themeButtons: _buttons(userTheme),
            ),
          ),
        );
      },
    );
  }

  Future<void> _onModeChanged(
    ThemeModeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    final applied = await _resolveAppliedTheme(
      ResolveAppliedThemeParams(
        themeMode: event.mode,
        systemThemeMode: state.systemThemeMode,
      ),
    );
    applied.fold(
      (_) {},
      (appliedThemeMode) => emit(
        state.copyWith(
          themeMode: event.mode,
          systemThemeMode: state.systemThemeMode,
          appliedThemeMode: appliedThemeMode,
          status: const StateStatus.loading(),
          themeButtons: _storing(event.mode),
        ),
      ),
    );

    final result = await _setUserThemeUseCase(
      SetUserThemeUseCaseParams(theme: event.mode),
    );

    result.fold(
      (Failure failure) {
        emit(
          state.copyWith(
            status: StateStatus.error(failure),
            themeButtons: _buttons(state.themeMode),
          ),
        );
      },
      (_) {
        emit(
          state.copyWith(
            status: const StateStatus.success(),
            themeButtons: _buttons(state.themeMode),
          ),
        );
      },
    );
  }

  /// An unchanged theme emits an equal state, which the Bloc drops.
  Future<void> _onSystemRefreshed(
    ThemeSystemRefreshed event,
    Emitter<ThemeState> emit,
  ) async {
    final applied = await _resolveAppliedTheme(
      ResolveAppliedThemeParams(
        themeMode: state.themeMode,
        systemThemeMode: event.systemThemeMode,
      ),
    );
    applied.fold(
      (_) {},
      (appliedThemeMode) => emit(
        state.copyWith(
          systemThemeMode: event.systemThemeMode,
          appliedThemeMode: appliedThemeMode,
        ),
      ),
    );
  }
}
