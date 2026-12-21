import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Shows [guest] while nobody is signed in and [signedIn] once a user is;
/// it switches when the person signs in or out. It reads the app's
/// [UserBloc] from the context.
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
  Widget build(BuildContext context) =>
      BlocSelector<UserBloc, CurrentUserState, bool>(
        selector: (state) => state.user == null,
        builder: (context, isGuest) => isGuest ? guest : signedIn,
      );
}
