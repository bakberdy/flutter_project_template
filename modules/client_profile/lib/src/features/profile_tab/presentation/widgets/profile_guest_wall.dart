import 'package:client_profile/src/common/presentation/extensions/client_profile_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';
import 'package:shared/ui_mobile.dart';

/// What a guest sees on the Profile tab: the guest wall with this tab's copy
/// and no data of the tab. Signing in or registering resumes the tab.
class ProfileGuestWall extends StatelessWidget {
  const ProfileGuestWall({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GuestWall(
      title: l10n.profileWallTitle,
      description: l10n.profileWallDescription,
      benefits: [
        (icon: DsIcons.person, label: l10n.profileWallBenefitProfile),
        (icon: DsIcons.settings, label: l10n.profileWallBenefitSettings),
      ],
      destination: const PendingDestination.tab(ClientMainTab.profile),
    );
  }
}
