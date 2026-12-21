import 'dart:async';

import 'package:shared/src/features/navigation/domain/entities/navigation_command.dart';

/// Navigation and session commands that start outside a widget's own route:
/// a session change, a push message, a screen that ends the session.
///
/// It is a service, not a Bloc: it keeps no state, it only passes each
/// command on, in order, to the one `NavigationListener` of the app, which
/// runs it on the router or hands it to the session. Navigation takes paths
/// only, never route objects. The app creates it, provides it with a
/// `RepositoryProvider` and disposes it.
class NavigationController {
  final _commands = StreamController<NavigationCommand>.broadcast();

  /// The commands, in the order they were sent.
  Stream<NavigationCommand> get commands => _commands.stream;

  /// Opens [path]; see [OpenPathCommand].
  void openPath(String path, {bool includePrefixMatches = false}) => _send(
    OpenPathCommand(path, includePrefixMatches: includePrefixMatches),
  );

  /// Pushes [path] on top of the stack.
  void pushPath(String path) => _send(PushPathCommand(path));

  /// Closes the top page, with [result].
  void pop({Object? result}) => _send(PopCommand(result: result));

  /// The person signed in or registered.
  void authenticated() => _send(const AuthenticatedCommand());

  /// The person asked to log out.
  void loggedOut() => _send(const LoggedOutCommand());

  /// The signed-in user must be loaded again.
  void refreshUser() => _send(const RefreshUserCommand());

  /// The account deletion was requested; [dueOn] is when the account is
  /// erased.
  void accountDeletionRequested(DateTime dueOn) =>
      _send(AccountDeletionRequestedCommand(dueOn));

  /// Later commands are dropped.
  Future<void> dispose() => _commands.close();

  void _send(NavigationCommand command) {
    if (!_commands.isClosed) _commands.add(command);
  }
}
