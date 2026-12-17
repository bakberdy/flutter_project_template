import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab gate (BRQ-01 R18): a guest gets the registration wall
/// (R17, S11, AC21; Figma context `My profile`) and the profile shell is
/// never built, so no `UserProfileBloc` and no profile request exist for
/// a guest. A user gets the profile flow inside a `ProfileScope`.
@RoutePage()
class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final guest = context.select<UserBloc, bool>(
      (bloc) => bloc.state.user == null,
    );
    return MainTabTickerMode(
      child: guest
          ? const ProfileGuestWall()
          : const ProfileScope(child: AutoRouter()),
    );
  }
}
