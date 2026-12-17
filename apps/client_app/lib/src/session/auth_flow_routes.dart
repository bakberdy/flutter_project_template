import 'package:auto_route/auto_route.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter/widgets.dart';

/// What the app asks of the sign-in flow (`/sign-in`) and the registration
/// (`/sign-up`) on the root router. It holds no state: the root stack is the
/// only record of whether a flow is open (BRQ-01 R18, AC20, AC22).
abstract final class AuthFlowRoutes {
  /// The routes that are real root pages a guest sees above the app.
  static const Set<String> _flowNames = {
    AuthWrapperRoute.name,
    RegistrationRoute.name,
  };

  /// The flows and the deletion notice: opening one removes the other two.
  static const Set<String> _exclusiveNames = {
    AuthWrapperRoute.name,
    RegistrationRoute.name,
    DeletionNoticeRoute.name,
  };

  /// Whether [name] is the route of a flow.
  static bool isFlow(String name) => _flowNames.contains(name);

  /// Whether the sign-in flow or the registration is on the root stack.
  static bool isOpen(StackRouter router) =>
      router.stack.any((page) => isFlow(page.routeData.name));

  /// Whether the route named [name] is on the root stack.
  static bool isOpenAs(StackRouter router, String name) =>
      router.stack.any((page) => page.routeData.name == name);

  /// Removes the sign-in flow and the registration from the root stack.
  /// Returns whether the registration was one of them.
  static bool close(StackRouter router) {
    final registration = isOpenAs(router, RegistrationRoute.name);
    router.removeWhere((route) => isFlow(route.name));
    return registration;
  }

  /// Removes what opening the route named [name] must not leave beside it:
  /// the other flow and the deletion notice.
  static void closeOthersOf(StackRouter router, String name) =>
      router.removeWhere(
        (route) => route.name != name && _exclusiveNames.contains(route.name),
      );

  /// Completes once a route that was just removed is out of the navigator.
  /// The navigator applies the removal in the next frame and the route is gone
  /// one frame after (the flows have no exit animation). A prompt opened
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
