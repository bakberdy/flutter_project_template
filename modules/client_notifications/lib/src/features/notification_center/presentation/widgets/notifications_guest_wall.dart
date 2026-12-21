import 'package:client_notifications/src/common/presentation/extensions/client_notifications_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// What the Notifications tab shows when nobody is signed in: a prompt to sign
/// in and no data of the tab. Signing in resumes the tab.
class NotificationsGuestWall extends StatelessWidget {
  const NotificationsGuestWall({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GuestWall(
      title: l10n.notificationsWallTitle,
      description: l10n.notificationsWallDescription,
      benefits: [
        (icon: DsIcons.bell, label: l10n.notificationsWallBenefitSystem),
        (icon: DsIcons.settings, label: l10n.notificationsWallBenefitSecurity),
        (icon: DsIcons.person, label: l10n.notificationsWallBenefitAccount),
      ],
      destination: const PendingDestination.tab(ClientMainTab.notifications),
    );
  }
}
