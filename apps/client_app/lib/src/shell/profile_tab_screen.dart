import 'package:auto_route/auto_route.dart';
import 'package:client_profile/client_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The Profile tab gate: a guest gets the registration wall and the profile
/// pages are never built, so no profile request exists for a guest.
@RoutePage()
class ProfileTabScreen extends StatelessWidget {
  const ProfileTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final guest = context.select<CurrentUserBloc, bool>(
      (bloc) => bloc.state.user == null,
    );
    return MainTabTickerMode(
      child: guest ? const ProfileGuestWall() : const AutoRouter(),
    );
  }
}
