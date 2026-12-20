import 'package:auto_route/auto_route.dart';
import 'package:client_profile/src/features/current_user/presentation/current_user_presentation.dart';
import 'package:client_profile/src/features/profile_tab/presentation/widgets/profile_guest_wall.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab gate: a guest gets the registration wall and the profile
/// pages are never built, so no profile request exists for a guest.
@RoutePage()
class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) => const MainTabTickerMode(
    child: SignedInSwitch(guest: ProfileGuestWall(), signedIn: AutoRouter()),
  );
}
