import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/widgets/auth_bottom_action.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:material_ui/material_ui.dart';

/// One step of the registration: the app bar, the step number, a headline
/// and description, the step's [children] and its primary [action] at the
/// bottom.
class RegistrationStepLayout extends StatelessWidget {
  const RegistrationStepLayout({
    required this.step,
    required this.headline,
    required this.description,
    required this.children,
    required this.action,
    this.onBack,
    this.spacing = DsSpacing.spacing24,
    super.key,
  });

  /// The total number of steps.
  static const steps = 3;

  /// From 1.
  final int step;
  final String headline;
  final String description;
  final List<Widget> children;
  final Widget action;

  /// Replaces the default back of the app bar (the first step closes the
  /// whole flow).
  final VoidCallback? onBack;

  /// The gap between the blocks (Figma 24; the profile step uses 16).
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    return Scaffold(
      appBar: DsAppBar(
        title: l10n.registrationTitle,
        showBack: onBack == null ? null : true,
        onBack: onBack,
      ),
      // The action sits in the bottom bar, so a Snackbar about it floats
      // above it instead of hiding the button the person taps to retry.
      bottomNavigationBar: AuthBottomAction(
        bottomGap: DsSpacing.spacing24,
        child: action,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.spacing16,
            vertical: DsSpacing.spacing24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: [
              DsStepIndicator(count: steps, currentIndex: step - 1),
              Semantics(
                header: true,
                child: Text(
                  headline,
                  style: text.headlineSmall?.copyWith(color: scheme.onSurface),
                ),
              ),
              Text(
                description,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}
