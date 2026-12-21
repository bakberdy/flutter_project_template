import 'package:client_app/app/localization/client_app_localization_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// The client main navigation around [body]: Home · Notifications ·
/// Profile, as a bottom bar on a phone in portrait and as a rail on a
/// tablet or a phone in landscape ([MainNavigationLayout]). A count badge
/// shows on Notifications (unread items) only for a count above zero; null
/// or 0 hides it. [navigationVisible] false hides the bar or the rail.
class ClientMainNavigation extends StatelessWidget {
  const ClientMainNavigation({
    required this.selectedTab,
    required this.onTabSelected,
    required this.body,
    this.navigationVisible = true,
    this.notificationsBadgeCount,
    super.key,
  });

  final ClientMainTab selectedTab;

  /// Called for every tap, also on the selected tab (re-tap).
  final ValueChanged<ClientMainTab> onTabSelected;

  final Widget body;

  final bool navigationVisible;

  final int? notificationsBadgeCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MainNavigationLayout(
      selectedIndex: selectedTab.index,
      onSelected: (index) => onTabSelected(ClientMainTab.values[index]),
      navigationVisible: navigationVisible,
      body: body,
      destinations: [
        for (final tab in ClientMainTab.values)
          switch (tab) {
            ClientMainTab.home => DsNavigationDestination(
              label: l10n.mainNavigationHome,
              icon: DsIcons.feedOutline,
              selectedIcon: DsIcons.feedFilled,
            ),
            ClientMainTab.notifications => DsNavigationDestination(
              label: l10n.mainNavigationNotifications,
              icon: DsIcons.bell,
              selectedIcon: DsIcons.bell,
              badge: switch (notificationsBadgeCount) {
                final int count when count > 0 => DsBadge.count(count),
                _ => null,
              },
            ),
            ClientMainTab.profile => DsNavigationDestination(
              label: l10n.mainNavigationProfile,
              icon: DsIcons.profileOutline,
              selectedIcon: DsIcons.profileFilled,
            ),
          },
      ],
    );
  }
}
