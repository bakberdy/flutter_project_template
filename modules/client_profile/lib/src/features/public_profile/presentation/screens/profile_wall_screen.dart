import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees when something opens someone else's profile (BRQ-01 S11,
/// A26, AC20; BRQ-02 A13, AC13; Story 102.2, D2): the registration wall and
/// Back, with no profile request and no profile data.
///
/// «Зарегистрироваться» and «Уже есть аккаунт? Войти» open the sign-in flow
/// and store [userId] as the pending destination, so the same profile opens
/// after signing in (Story 101.7).
@RoutePage()
class ProfileWallScreen extends StatelessWidget {
  const ProfileWallScreen({@PathParam() required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final l10n = ClientProfileLocalizations.of(context);
    return GuestWall(
      showBackBar: true,
      title: l10n.otherProfileWallTitle,
      description: l10n.otherProfileWallDescription,
      benefits: [
        (icon: DsIcons.person, label: l10n.otherProfileWallBenefitProfiles),
        (
          icon: DsIcons.plansOutline,
          label: l10n.otherProfileWallBenefitJoin,
        ),
        (
          icon: DsIcons.chatsOutline,
          label: l10n.otherProfileWallBenefitChats,
        ),
      ],
      destination: PendingDestination.profile(userId),
    );
  }
}
