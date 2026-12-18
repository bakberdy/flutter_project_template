import 'package:client_profile/src/features/profile/presentation/blocs/user_profile/user_profile_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Provides the [UserProfileBloc] to the Profile tab's pages.
///
/// A widget, not a route: an empty-path shell route inside the tab matched
/// every root path, so `pushPath` from the tab reopened the profile.
class ProfileScope extends StatelessWidget {
  const ProfileScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          context.di<UserProfileBloc>()..add(const UserProfileEvent.started()),
      child: child,
    );
  }
}
