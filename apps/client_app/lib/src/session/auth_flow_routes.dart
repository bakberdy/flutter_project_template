import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter/widgets.dart';

/// What the app asks of the sign-in flow (`/sign-in`) on the root router. It
/// holds no state: the root stack is the only record of whether the flow is
/// open.
abstract final class AuthFlowRoutes {
  /// The flow and the deletion notice: opening one removes the other.
  static const Set<String> _exclusiveNames = {
    AuthWrapperRoute.name,
    DeletionNoticeRoute.name,
  };

  /// Whether [name] is the route of the flow.
  static bool isFlow(String name) => name == AuthWrapperRoute.name;

  /// Whether the sign-in flow is on the root stack.
  static bool isOpen(StackRouter router) =>
      router.stack.any((page) => isFlow(page.routeData.name));

  /// Whether the route named [name] is on the root stack.
  static bool isOpenAs(StackRouter router, String name) =>
      router.stack.any((page) => page.routeData.name == name);

  /// Removes the sign-in flow from the root stack.
  static void close(StackRouter router) =>
      router.removeWhere((route) => isFlow(route.name));

  /// Removes what opening the route named [name] must not leave beside it:
  /// the flow or the deletion notice.
  static void closeOthersOf(StackRouter router, String name) =>
      router.removeWhere(
        (route) => route.name != name && _exclusiveNames.contains(route.name),
      );

  /// Closes what stands above the shell once a person has signed out: every
  /// page, sheet and prompt. Only the flow or the deletion notice stays if one
  /// opened while the log-out ran: it is for the guest.
  static void closePages(StackRouter router) {
    final shell = router.stackData.first;
    if (!_exclusiveNames.any((name) => isOpenAs(router, name))) {
      router.popUntilRoot();
    }
    // The navigator pops only what it shows; a page that a push has just put
    // on the stack shows in the next frame.
    router.removeWhere(
      (route) => route != shell && !_exclusiveNames.contains(route.name),
    );
  }

  /// Completes once a route that was just removed is out of the navigator.
  /// The navigator applies the removal in the next frame and the route is gone
  /// one frame after (the flow has no exit animation). A prompt opened
  /// earlier is removed with the route, so what follows a closing flow waits
  /// for this.
  static Future<void> untilLeft() async {
    final binding = WidgetsBinding.instance;
    for (var frame = 0; frame < 2; frame++) {
      final done = binding.endOfFrame;
      binding.scheduleFrame();
      await done;
    }
  }
}
