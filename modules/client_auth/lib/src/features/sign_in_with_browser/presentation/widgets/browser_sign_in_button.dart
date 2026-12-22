import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/sign_in_with_browser/presentation/blocs/browser_sign_in/browser_sign_in_bloc.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// "Sign in" or "Create account"; the [primary] one is what the person asked
/// for.
class BrowserSignInButton extends StatelessWidget {
  const BrowserSignInButton({
    required this.mode,
    required this.status,
    required this.primary,
    super.key,
  });

  final SignInMode mode;
  final ButtonStatus status;
  final bool primary;

  @override
  Widget build(BuildContext context) => DsButton(
    label: switch (mode) {
      SignInMode.signIn => context.l10n.authBrowserSignIn,
      SignInMode.register => context.l10n.authBrowserRegister,
    },
    type: primary ? DsButtonType.primary : DsButtonType.outlined,
    loading: status.isLoading,
    onPressed: status.isEnabled
        ? () => context.read<BrowserSignInBloc>().add(
            BrowserSignInEvent.requested(mode),
          )
        : null,
  );
}
