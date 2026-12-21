import 'package:client_profile/src/features/current_user/domain/entities/current_user_state.dart';
import 'package:client_profile/src/features/current_user/presentation/blocs/current_user/current_user_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Shows [guest] while nobody is signed in and [signedIn] once a user is;
/// it switches when the person signs in or out. Self-contained: it creates
/// its own `CurrentUserBloc`.
class SignedInSwitch extends StatelessWidget {
  const SignedInSwitch({
    required this.guest,
    required this.signedIn,
    super.key,
  });

  /// Shown to a guest.
  final Widget guest;

  /// Shown to a signed-in user.
  final Widget signedIn;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        context.di<CurrentUserBloc>()..add(const CurrentUserEvent.started()),
    child: BlocSelector<CurrentUserBloc, CurrentUserState, bool>(
      selector: (state) => state.user == null,
      builder: (context, isGuest) => isGuest ? guest : signedIn,
    ),
  );
}
