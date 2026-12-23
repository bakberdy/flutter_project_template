import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/features/profile_editor/presentation/profile_editor_presentation.dart';
import 'package:client_profile/src/features/profile_tab/presentation/widgets/profile_guest_wall.dart';
import 'package:client_profile/src/features/profile_tab/presentation/widgets/signed_in_switch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab: a guest gets the registration wall and the profile pages
/// are never built, so no profile request exists for a guest.
@RoutePage()
class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) => const MainTabTickerMode(
    child: SignedInSwitch(
      guest: ProfileGuestWall(),
      signedIn: ProfileEditorHost(child: AutoRouter()),
    ),
  );
}
