import 'package:auto_route/auto_route.dart';
import 'package:client_app/di/session_module.dart';
import 'package:client_app/src/shell/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/shell/client_main_navigation.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart' show sl;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The main shell: the three-item navigation with the tabs, for guests and
/// users alike: a bottom bar on a phone in portrait, a rail on a tablet or a
/// phone in landscape. Re-tapping the active tab scrolls its root to the
/// top; a route without `ClientAppRouteMeta.showBottomNav` hides the bar or
/// the rail. Signing out lands on Home.
@RoutePage()
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final ValueNotifier<bool> _bottomNavVisible = ValueNotifier(true);
  final MainTabReselection _reselection = MainTabReselection();

  @override
  void dispose() {
    _bottomNavVisible.dispose();
    _reselection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MainTabReselectionScope(
    reselection: _reselection,
    child: AutoTabsRouter(
      navigatorObservers: () => [
        BottomNavVisibilityObserver(onVisibilityChanged: _setBottomNavVisible),
      ],
      builder: (context, child) {
        final tabsRouter = context.tabsRouter;
        return BlocListener<CurrentUserBloc, CurrentUserState>(
          listenWhen: (previous, current) =>
              previous.user != null && current.user == null,
          listener: (context, state) {
            _bottomNavVisible.value = true;
            tabsRouter.setActiveIndex(ClientMainTab.home.index);
          },
          // The id is the only thing the badges read of the user; they stay
          // mounted, with everything below, when it changes.
          child: BlocSelector<CurrentUserBloc, CurrentUserState, String?>(
            selector: (state) => state.user?.id,
            builder: (context, userId) => NotificationBadgeSync(
              userId: userId,
              child: _PendingTabOnSignIn(
                tabsRouter: tabsRouter,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _bottomNavVisible,
                  builder: (context, visible, body) => _NotificationsBadge(
                    builder: (context, notificationsBadge) =>
                        ClientMainNavigation(
                          navigationVisible: visible,
                          notificationsBadgeCount: notificationsBadge,
                          selectedTab:
                              ClientMainTab.values[tabsRouter.activeIndex],
                          onTabSelected: (tab) {
                            if (tab.index == tabsRouter.activeIndex) {
                              _reselection.reselect();
                            } else {
                              tabsRouter.setActiveIndex(tab.index);
                            }
                          },
                          body: body ?? const SizedBox.shrink(),
                        ),
                  ),
                  child: MaintenanceBannerHost(
                    child: AppUpdateBannerHost(child: child),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  void _setBottomNavVisible(bool visible) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bottomNavVisible.value != visible) {
        _bottomNavVisible.value = visible;
      }
    });
  }
}

/// Selects the tab the session start or a resumed pending destination asks
/// for, also when the request arrived before the shell was built. A
/// registration asks for Home first; a pending tab that follows wins over it.
class _PendingTabOnSignIn extends StatefulWidget {
  const _PendingTabOnSignIn({required this.tabsRouter, required this.child});

  final TabsRouter tabsRouter;
  final Widget child;

  @override
  State<_PendingTabOnSignIn> createState() => _PendingTabOnSignInState();
}

class _PendingTabOnSignInState extends State<_PendingTabOnSignIn> {
  final ValueNotifier<ClientMainTab?> _requested =
      sl<ValueNotifier<ClientMainTab?>>(instanceName: requestedTabName);

  @override
  void initState() {
    super.initState();
    _requested.addListener(_selectTab);
    WidgetsBinding.instance.addPostFrameCallback((_) => _selectTab());
  }

  @override
  void dispose() {
    _requested.removeListener(_selectTab);
    super.dispose();
  }

  /// Takes the waiting request: it is forgotten once the tab is selected.
  void _selectTab() {
    if (!mounted) return;
    final tab = _requested.value;
    if (tab == null) return;
    _requested.value = null;
    widget.tabsRouter.setActiveIndex(tab.index);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Builds [builder] with the Notifications badge: the unread items of the
/// [NotificationUnreadTracker], null without a tracker or for a guest.
class _NotificationsBadge extends StatelessWidget {
  const _NotificationsBadge({required this.builder});

  final Widget Function(BuildContext context, int? badge) builder;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<NotificationUnreadTracker>()) {
      return builder(context, null);
    }
    final tracker = sl<NotificationUnreadTracker>();
    final signedIn = context.select<CurrentUserBloc, bool>(
      (bloc) => bloc.state.user != null,
    );
    return StreamBuilder<int>(
      stream: tracker.changes,
      initialData: tracker.count,
      builder: (context, _) =>
          builder(context, signedIn ? tracker.count : null),
    );
  }
}
