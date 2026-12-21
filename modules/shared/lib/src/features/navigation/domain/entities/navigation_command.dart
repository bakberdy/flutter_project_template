/// What a [NavigationCommand] asks the app to do. Navigation commands carry
/// paths only; the session commands carry nothing.
sealed class NavigationCommand {
  const NavigationCommand();
}

/// Opens [path], reusing the routes already on the stack that match it.
final class OpenPathCommand extends NavigationCommand {
  const OpenPathCommand(this.path, {this.includePrefixMatches = false});

  final String path;
  final bool includePrefixMatches;
}

/// Pushes [path] on top of the stack.
final class PushPathCommand extends NavigationCommand {
  const PushPathCommand(this.path);

  final String path;
}

/// Closes the top page, with [result].
final class PopCommand extends NavigationCommand {
  const PopCommand({this.result});

  final Object? result;
}

/// The person signed in or registered.
final class AuthenticatedCommand extends NavigationCommand {
  const AuthenticatedCommand();
}

/// The person asked to log out.
final class LoggedOutCommand extends NavigationCommand {
  const LoggedOutCommand();
}

/// The signed-in user must be loaded again.
final class RefreshUserCommand extends NavigationCommand {
  const RefreshUserCommand();
}

/// The person's account deletion was requested; [dueOn] is the latest date
/// of erasure.
final class AccountDeletionRequestedCommand extends NavigationCommand {
  const AccountDeletionRequestedCommand(this.dueOn);

  final DateTime dueOn;
}
