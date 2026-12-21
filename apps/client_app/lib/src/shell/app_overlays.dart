import 'package:client_app/src/links/incoming_links.dart';
import 'package:client_app/src/router/client_app_router.dart';
import 'package:client_app/src/session/auth_flow_routes.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What sits above the navigator, in the builder of the app. Outermost
/// first: the developer tools, the mandatory update, the maintenance state,
/// the push host, then the navigator.
///
/// - The pending intent listener sits right above the navigator: it shows the
///   "Continue with ...?" prompt over it.
/// - The session listener sits inside it, right above the navigator: it shows
///   the dialogs of the session and runs what each phase of the session calls
///   for.
/// - The update overlay is above the maintenance one: a mandatory update
///   wins, and nothing the navigator shows escapes the blocking state
///  .
/// - A change of the user or of a state rebuilds the overlays, never the
///   navigator: [child] is the same widget, so it stays mounted.
class AppOverlays extends StatelessWidget {
  const AppOverlays({
    required this.router,
    required this.incomingLinks,
    required this.child,
    super.key,
  });

  final ClientAppRouter router;
  final IncomingLinks incomingLinks;

  /// The navigator.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final navigation = context.read<NavigationBloc>();
    return DebugOverlay(
      navigatorKey: router.navigatorKey,
      bannerColor: context.dsColors.primary,
      environment: Env.flavor,
      child: MandatoryUpdateOverlay(
        child: MaintenanceOverlay(
          child: BlocBuilder<UserBloc, CurrentUserState>(
            buildWhen: (previous, next) => previous.user?.id != next.user?.id,
            builder: (context, userState) => PushHost(
              signedIn: userState.user != null,
              pathForTarget: pathForNotificationTarget,
              onOpen: incomingLinks.open,
              child: PendingIntentListener(
                key: sl<GlobalKey<PendingIntentListenerState>>(),
                navigatorKey: router.navigatorKey,
                // The template ships no pending action: add the type of each
                // action a guest may start, its label and what it runs here.
                actionTypes: const {},
                actionLabel: (context, type) => type,
                onRunAction: (context, action) async {},
                onOpenTab: (tab) =>
                    navigation.add(NavigationEvent.tabRequested(tab)),
                onNothingToResume: () =>
                    navigation.add(const NavigationEvent.tabTaken()),
                child: SessionListener(
                  navigatorKey: router.navigatorKey,
                  openPath: (path) async {
                    await router.pushPath<Object?>(path);
                  },
                  closeFlows: () => AuthFlowRoutes.close(router),
                  flowLeft: AuthFlowRoutes.untilLeft,
                  closePages: router.popUntilRoot,
                  resumeIntent: (user) async {
                    await sl<GlobalKey<PendingIntentListenerState>>()
                        .currentState
                        ?.resume(user);
                  },
                  selectTab: (tab) => navigation.add(
                    tab == null
                        ? const NavigationEvent.tabTaken()
                        : NavigationEvent.tabRequested(tab),
                  ),
                  onError: (error, stackTrace) => sl<Talker>().error(
                    'Session step failed',
                    error,
                    stackTrace,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
