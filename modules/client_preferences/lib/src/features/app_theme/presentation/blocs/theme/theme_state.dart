part of 'theme_bloc.dart';

@freezed
sealed class ThemeState with _$ThemeState {
  const factory ThemeState({
    UserTheme? themeMode,
    UserTheme? systemThemeMode,
    UserTheme? appliedThemeMode,
    @Default(StateStatus.initial()) StateStatus status,

    /// One button per theme row. The chosen row is disabled; while a theme
    /// is read or stored its row loads and the others are disabled.
    @Default(<UserTheme, ButtonStatus>{})
    Map<UserTheme, ButtonStatus> themeButtons,
  }) = _ThemeState;
}
