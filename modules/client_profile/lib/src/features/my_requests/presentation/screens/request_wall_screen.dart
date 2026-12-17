import 'package:auto_route/auto_route.dart';
import 'package:client_profile/gen/l10n/client_profile_localizations.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// What a guest sees when a link or notification opens one of their requests
/// (BRQ-02 S8 step 1, A18): the registration wall and Back, with no request
/// loaded. Registering or signing in stores [requestId] as the pending
/// destination, so the same request opens afterwards (Story 101.7).
@RoutePage()
class RequestWallScreen extends StatelessWidget {
  const RequestWallScreen({@PathParam() required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final l10n = ClientProfileLocalizations.of(context);
    return GuestWall(
      showBackBar: true,
      title: l10n.requestWallTitle,
      description: l10n.requestWallDescription,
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
      destination: PendingDestination.request(requestId),
    );
  }
}
