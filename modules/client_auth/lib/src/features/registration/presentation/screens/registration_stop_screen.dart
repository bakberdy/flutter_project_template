import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
import 'package:client_auth/src/features/registration/presentation/extensions/registration_failure_text_x.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The full-screen stop after the backend refused the age (BRQ-01 A14,
/// AC10, D5): under 18 (`UNDER_MINIMUM_AGE`), or a flagged identity
/// (`REGISTRATION_BLOCKED`) with the flag's end date. No account exists
/// and the registration token is cleared; the only action returns to the
/// shell.
@RoutePage()
class RegistrationStopScreen extends StatelessWidget {
  const RegistrationStopScreen({required this.failure, super.key});

  final RegistrationAgeFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final flowRouter = context.router.parent<StackRouter>();
    // The only page of the flow: system back also leaves the registration.
    return Scaffold(
      body: SafeArea(
        child: DsAnswerPage(
          status: DsAnswerPageStatus.error,
          illustration: StatusIllustration.error,
          title: switch (failure) {
            UnderMinimumAgeFailure() => l10n.registrationUnderAgeTitle,
            RegistrationBlockedFailure() => l10n.registrationBlockedTitle,
          },
          description: switch (failure) {
            UnderMinimumAgeFailure(:final minimumAge) =>
              l10n.registrationUnderAgeDescription(minimumAge),
            RegistrationBlockedFailure() => failure.registrationMessage(
              context,
            ),
          },
          primaryActionLabel: l10n.registrationUnderAgeBack,
          onPrimaryAction: flowRouter == null
              ? null
              : () => unawaited(flowRouter.maybePop()),
        ),
      ),
    );
  }
}
