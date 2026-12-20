import 'package:client_auth/src/common/domain/entities/identity_provider.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:core/core.dart';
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
    required this.buttons,
    required this.onPressed,
    super.key,
  });

  /// The button of each provider the platform offers; a provider that is
  /// not listed has no button. A loading button shows as disabled.
  final Map<IdentityProvider, ButtonStatus> buttons;

  final ValueChanged<IdentityProvider> onPressed;

  @override
  Widget build(BuildContext context) {
    if (buttons.isEmpty) return const SizedBox.shrink();
    final apple = buttons[IdentityProvider.apple];
    final google = buttons[IdentityProvider.google];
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
        if (apple != null)
          Semantics(
            container: true,
            enabled: apple.isEnabled,
            child: DsAppleButton(
              onPressed: apple.isEnabled
                  ? () => onPressed(IdentityProvider.apple)
                  : null,
            ),
          ),
        if (google != null)
          DsGoogleButton(
            onPressed: google.isEnabled
                ? () => onPressed(IdentityProvider.google)
                : null,
          ),
      ],
    );
  }
}
