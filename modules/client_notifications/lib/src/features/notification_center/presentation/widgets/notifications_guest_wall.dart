import 'package:client_notifications/gen/l10n/client_notifications_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees on the Notifications tab (BRQ-01 R17, R18, S11,
/// AC21; Figma context `Notifications`): the guest wall with this tab's
/// copy and no data of the tab. Signing in or registering resumes the tab.
class NotificationsGuestWall extends StatelessWidget {
  const NotificationsGuestWall({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ClientNotificationsLocalizations.of(context);
    return GuestWall(
      title: l10n.notificationsWallTitle,
      description: l10n.notificationsWallDescription,
      benefits: [
        (icon: DsIcons.clock, label: l10n.notificationsWallBenefitChanges),
        (
          icon: DsIcons.chatsOutline,
          label: l10n.notificationsWallBenefitReplies,
        ),
        (
          icon: DsIcons.person,
          label: l10n.notificationsWallBenefitInvitations,
        ),
      ],
      destination: const PendingDestination.tab(ClientMainTab.notifications),
    );
  }
}
