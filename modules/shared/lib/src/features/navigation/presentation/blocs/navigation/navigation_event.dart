part of 'navigation_bloc.dart';

@Freezed(copyWith: false)
sealed class NavigationEvent with _$NavigationEvent {
  /// Opens [path], reusing the routes already on the stack that match it.
  const factory NavigationEvent.openPath(
    String path, {
    @Default(false) bool includePrefixMatches,
  }) = NavigationOpenPath;

  /// Pushes [path] on top of the stack.
  const factory NavigationEvent.pushPath(String path) = NavigationPushPath;

  /// A link or a tapped push opens [path] on top of the stack, once links may
  /// open; a later one replaces the one that waits.
  const factory NavigationEvent.linkOpened(String path) = NavigationLinkOpened;

  /// Links may open: the navigator exists and the user is settled.
  const factory NavigationEvent.linksReady() = NavigationLinksReady;

  /// Closes the top page, with [result].
  const factory NavigationEvent.pop({Object? result}) = NavigationPop;

  /// The person signed in or registered.
  const factory NavigationEvent.authenticated() = NavigationAuthenticated;

  /// The person asked to log out.
  const factory NavigationEvent.loggedOut() = NavigationLoggedOut;

  /// The signed-in user must be loaded again.
  const factory NavigationEvent.userRefreshRequested() =
      NavigationUserRefreshRequested;

  /// The account deletion was requested; [dueOn] is when the account is
  /// erased.
  const factory NavigationEvent.accountDeletionRequested(DateTime dueOn) =
      NavigationAccountDeletionRequested;

  /// The session start or a resumed action asks the shell to select [tab].
  const factory NavigationEvent.tabRequested(ClientMainTab tab) =
      NavigationTabRequested;

  /// The shell took the requested tab, or the request is forgotten.
  const factory NavigationEvent.tabTaken() = NavigationTabTaken;
}
