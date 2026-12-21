import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared/src/features/navigation/domain/entities/navigation_command.dart';
import 'package:shared/src/features/navigation/presentation/blocs/navigation/navigation_bloc.dart';

/// Runs the commands of the [NavigationBloc] above it: the navigation ones on
/// [router], the session ones through the callbacks. A command that fails is
/// reported to [onNavigationError]; the next one still runs.
class NavigationListener extends StatelessWidget {
  const NavigationListener({
    required this.router,
    required this.child,
    super.key,
    this.onAuthenticated,
    this.onLoggedOut,
    this.onRefreshUser,
    this.onAccountDeletionRequested,
    this.onNavigationError,
  });

  final StackRouter router;
  final Widget child;

  final VoidCallback? onAuthenticated;
  final VoidCallback? onLoggedOut;
  final VoidCallback? onRefreshUser;
  final void Function(DateTime dueOn)? onAccountDeletionRequested;
  final void Function(Object error, StackTrace stackTrace)? onNavigationError;

  @override
  Widget build(BuildContext context) =>
      BlocListener<NavigationBloc, NavigationState>(
        listenWhen: (previous, current) =>
            previous.commandCount != current.commandCount,
        listener: (context, state) {
          final command = state.command;
          if (command != null) _run(command);
        },
        child: child,
      );

  void _run(NavigationCommand command) {
    try {
      switch (command) {
        case OpenPathCommand(:final path, :final includePrefixMatches):
          _dispatch(
            router.navigatePath(
              path,
              includePrefixMatches: includePrefixMatches,
            ),
          );
        case PushPathCommand(:final path):
          _dispatch(router.pushPath(path));
        case PopCommand(:final result):
          _dispatch(router.maybePopTop(result));
        case AuthenticatedCommand():
          onAuthenticated?.call();
        case LoggedOutCommand():
          onLoggedOut?.call();
        case RefreshUserCommand():
          onRefreshUser?.call();
        case AccountDeletionRequestedCommand(:final dueOn):
          onAccountDeletionRequested?.call(dueOn);
      }
    } on Object catch (error, stackTrace) {
      onNavigationError?.call(error, stackTrace);
    }
  }

  void _dispatch(Future<dynamic> operation) {
    unawaited(
      operation.then<void>((_) {}).onError((error, stackTrace) {
        if (error != null) onNavigationError?.call(error, stackTrace);
      }),
    );
  }
}
