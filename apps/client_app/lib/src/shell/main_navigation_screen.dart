import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_app/src/shell/bottom_nav_visibility_observer.dart';
import 'package:client_app/src/shell/client_main_navigation_bar.dart';
import 'package:client_app/src/shell/pending_tab_selection.dart';
import 'package:client_auth/client_auth.dart';
import 'package:client_chats/client_chats.dart';
import 'package:client_notifications/client_notifications.dart';
import 'package:client_profile/client_profile.dart';
import 'package:core/core.dart' show sl;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The main shell (BRQ-01 R18): the five-item navigation over the tabs,
/// for guests and users alike. A guest's ⊕ opens sign-in (AC22); a user's
/// ⊕ does nothing until event creation exists (Epic 105). Re-tapping the
/// active tab scrolls its root to the top; a route without
/// `showBottomNav: true` hides the bar. Signing out and creating an
/// account (Story 101.3, D6) land on the Feed.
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
        return BlocListener<UserBloc, UserState>(
          listenWhen: (previous, current) =>
              previous.user != null && current.user == null,
          listener: (context, state) {
            _bottomNavVisible.value = true;
            tabsRouter.setActiveIndex(ClientMainTab.feed.index);
          },
          // The id is the only thing the badges read of the user; they stay
          // mounted, with everything below, when it changes.
          child: BlocSelector<UserBloc, UserState, String?>(
            selector: (state) => state.user?.id,
            builder: (context, userId) => ChatBadgeSync(
              userId: userId,
              child: NotificationBadgeSync(
                userId: userId,
                child: _PendingTabOnSignIn(
                  tabsRouter: tabsRouter,
                  child: Scaffold(
                    extendBody: true,
                    body: MaintenanceBannerHost(
                      child: AppUpdateBannerHost(child: child),
                    ),
                    bottomNavigationBar: ValueListenableBuilder<bool>(
                      valueListenable: _bottomNavVisible,
                      builder: (context, visible, child) => visible
                          ? _MyEventsBadge(
                              builder: (context, badge) => _NotificationsBadge(
                                builder: (context, notificationsBadge) =>
                                    ClientMainNavigationBar(
                                      myEventsBadgeCount: badge,
                                      notificationsBadgeCount:
                                          notificationsBadge,
                                      selectedTab: ClientMainTab
                                          .values[tabsRouter.activeIndex],
                                      onTabSelected: (tab) {
                                        if (tab.index ==
                                            tabsRouter.activeIndex) {
                                          _reselection.reselect();
                                        } else {
                                          tabsRouter.setActiveIndex(tab.index);
                                        }
                                      },
                                      onCreate: () => _onCreate(context),
                                    ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  /// Opens the event form; the router guard signs a guest in first, with the
  /// pending action `create_event` (BRQ-01 A27, BRQ-04 A1).
  void _onCreate(BuildContext context) =>
      unawaited(context.router.pushPath(ClientEventsPaths.createEvent()));

  void _setBottomNavVisible(bool visible) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bottomNavVisible.value != visible) {
        _bottomNavVisible.value = visible;
      }
    });
  }
}

/// Selects the tab the session start or a resumed pending destination asks
/// for (BRQ-01 S2, S5.5, S11; Story 101.7, D4), also when the request arrived
/// before the shell was built. A registration asks for the Feed first; a
/// pending tab that follows wins over it.
class _PendingTabOnSignIn extends StatefulWidget {
  const _PendingTabOnSignIn({required this.tabsRouter, required this.child});

  final TabsRouter tabsRouter;
  final Widget child;

  @override
  State<_PendingTabOnSignIn> createState() => _PendingTabOnSignInState();
}

class _PendingTabOnSignInState extends State<_PendingTabOnSignIn> {
  late final PendingTabSelection _selection = context
      .read<PendingTabSelection>();

  @override
  void initState() {
    super.initState();
    _selection.requested.addListener(_selectTab);
    WidgetsBinding.instance.addPostFrameCallback((_) => _selectTab());
  }

  @override
  void dispose() {
    _selection.requested.removeListener(_selectTab);
    super.dispose();
  }

  void _selectTab() {
    if (!mounted) return;
    final tab = _selection.take();
    if (tab != null) widget.tabsRouter.setActiveIndex(tab.index);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Builds [builder] with the My events badge: the unread chat messages of the
/// [ChatUnreadTracker] (BRQ-08 R7), null without a tracker or for a guest.
class _MyEventsBadge extends StatelessWidget {
  const _MyEventsBadge({required this.builder});

  final Widget Function(BuildContext context, int? badge) builder;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<ChatUnreadTracker>()) return builder(context, null);
    final tracker = sl<ChatUnreadTracker>();
    final signedIn = context.select<UserBloc, bool>(
      (bloc) => bloc.state.user != null,
    );
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) =>
          builder(context, signedIn ? tracker.total : null),
    );
  }
}

/// Builds [builder] with the Notifications badge: the unread items of the
/// [NotificationUnreadTracker] (BRQ-10 R6), null without a tracker or for a
/// guest.
class _NotificationsBadge extends StatelessWidget {
  const _NotificationsBadge({required this.builder});

  final Widget Function(BuildContext context, int? badge) builder;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<NotificationUnreadTracker>()) {
      return builder(context, null);
    }
    final tracker = sl<NotificationUnreadTracker>();
    final signedIn = context.select<UserBloc, bool>(
      (bloc) => bloc.state.user != null,
    );
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) =>
          builder(context, signedIn ? tracker.count : null),
    );
  }
}
