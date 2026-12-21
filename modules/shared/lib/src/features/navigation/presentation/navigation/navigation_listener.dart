import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:shared/src/features/navigation/domain/contracts/navigation_controller.dart';
import 'package:shared/src/features/navigation/domain/entities/navigation_command.dart';

/// Runs the commands of [controller]: the navigation ones on [router], the
/// session ones through the callbacks. A command that fails is reported to
/// [onNavigationError]; the next one still runs.
class NavigationListener extends StatefulWidget {
  const NavigationListener({
    required this.controller,
    required this.router,
    required this.child,
    super.key,
    this.onAuthenticated,
    this.onLoggedOut,
    this.onRefreshUser,
    this.onAccountDeletionRequested,
    this.onNavigationError,
  });

  final NavigationController controller;
  final StackRouter router;
  final Widget child;

  final VoidCallback? onAuthenticated;
  final VoidCallback? onLoggedOut;
  final VoidCallback? onRefreshUser;
  final void Function(DateTime dueOn)? onAccountDeletionRequested;
  final void Function(Object error, StackTrace stackTrace)? onNavigationError;

  @override
  State<NavigationListener> createState() => _NavigationListenerState();
}

class _NavigationListenerState extends State<NavigationListener> {
  StreamSubscription<NavigationCommand>? _subscription;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(NavigationListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      unawaited(_subscription?.cancel());
      _listen();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _listen() {
    _subscription = widget.controller.commands.listen(_run);
  }

  void _run(NavigationCommand command) {
    final router = widget.router;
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
          widget.onAuthenticated?.call();
        case LoggedOutCommand():
          widget.onLoggedOut?.call();
        case RefreshUserCommand():
          widget.onRefreshUser?.call();
        case AccountDeletionRequestedCommand(:final dueOn):
          widget.onAccountDeletionRequested?.call(dueOn);
      }
    } on Object catch (error, stackTrace) {
      widget.onNavigationError?.call(error, stackTrace);
    }
  }

  void _dispatch(Future<dynamic> operation) {
    unawaited(
      operation.then<void>((_) {}).onError((error, stackTrace) {
        if (error != null) widget.onNavigationError?.call(error, stackTrace);
      }),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
