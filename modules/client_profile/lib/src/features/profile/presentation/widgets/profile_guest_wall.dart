import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees on the Profile tab (BRQ-01 R17, R18, S11,
/// AC21; Figma context `My profile`): the guest wall with this tab's
/// copy and no data of the tab. Signing in or registering resumes the tab.
class ProfileGuestWall extends StatelessWidget {
  const ProfileGuestWall({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = ClientProfileLocalizations.of(context);
    return GuestWall(
      title: l10n.profileWallTitle,
      description: l10n.profileWallDescription,
      benefits: [
        (icon: DsIcons.person, label: l10n.profileWallBenefitProfile),
        (icon: DsIcons.add, label: l10n.profileWallBenefitEvents),
        (icon: DsIcons.settings, label: l10n.profileWallBenefitSettings),
      ],
      destination: const PendingDestination.tab(ClientMainTab.profile),
    );
  }
}
