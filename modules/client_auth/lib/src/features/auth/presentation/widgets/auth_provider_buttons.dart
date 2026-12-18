import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// "Continue with Apple" and "Continue with Google" under the phone
/// sign-in: only the buttons the platform offers, disabled
/// while a sign-in runs.
///
/// The Apple button on iOS is the system button of `sign_in_with_apple`
///; this widget only gives it the enabled
/// state and the screen-reader state.
class AuthProviderButtons extends StatelessWidget {
  const AuthProviderButtons({
    required this.showApple,
    required this.showGoogle,
    required this.enabled,
    required this.onApple,
    required this.onGoogle,
    super.key,
  });

  final bool showApple;
  final bool showGoogle;

  /// False while any sign-in (SMS or provider) runs.
  final bool enabled;

  final VoidCallback onApple;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    if (!showApple && !showGoogle) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: DsSpacing.spacing12,
      children: [
        Text(
          context.l10n.authOr,
          textAlign: TextAlign.center,
          style: context.dsText.bodyMedium?.copyWith(
            color: context.dsColors.onSurfaceVariant,
          ),
        ),
        if (showApple)
          Semantics(
            container: true,
            enabled: enabled,
            child: DsAppleButton(onPressed: enabled ? onApple : null),
          ),
        if (showGoogle) DsGoogleButton(onPressed: enabled ? onGoogle : null),
      ],
    );
  }
}
