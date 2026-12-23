part of 'navigation_bloc.dart';

/// The last command, the main tab the shell is asked to select and the link
/// that waits.
///
/// [requestedTab] stays until the shell takes it, so a request made before
/// the shell exists is kept. [heldLink] is the path of a link or a tapped push
/// that came before [linksReady]; it opens once. [commandCount] grows with
/// every command, so the listener sees each one, also two equal commands in a
/// row.
@freezed
abstract class NavigationState with _$NavigationState {
  const factory NavigationState({
    ClientMainTab? requestedTab,
    NavigationCommand? command,
    @Default(0) int commandCount,
    @Default(false) bool linksReady,
    String? heldLink,
  }) = _NavigationState;
}
