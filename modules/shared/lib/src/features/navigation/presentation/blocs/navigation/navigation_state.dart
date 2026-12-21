part of 'navigation_bloc.dart';

/// The last command and the main tab the shell is asked to select.
///
/// [requestedTab] stays until the shell takes it, so a request made before
/// the shell exists is kept. [commandCount] grows with every command, so the
/// listener sees each one, also two equal commands in a row.
@freezed
abstract class NavigationState with _$NavigationState {
  const factory NavigationState({
    ClientMainTab? requestedTab,
    NavigationCommand? command,
    @Default(0) int commandCount,
  }) = _NavigationState;
}
