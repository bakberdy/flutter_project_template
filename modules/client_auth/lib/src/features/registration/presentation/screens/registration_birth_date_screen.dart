import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/rules/registration_age.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/widgets/registration_step_layout.dart';
import 'package:clock/clock.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Registration, step 2 (BRQ-01 S5.3, R10): the date of birth, no
/// future dates in Asia/Almaty and none before 1900 (D5). The age is not
/// refused here: the backend checks it on submit, so it can flag an
/// under-age identity (A14, AC10).
@RoutePage()
class RegistrationBirthDateScreen extends StatelessWidget {
  const RegistrationBirthDateScreen({super.key});

  /// The earliest date of birth the field accepts (D5).
  static final DateTime firstDate = DateTime(1900);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RegistrationBloc>();
    final today = RegistrationAge.almatyDate(clock.now());
    return BlocBuilder<RegistrationBloc, RegistrationState>(
      builder: (context, state) {
        final dateOfBirth = state.dateOfBirth;
        final valid = dateOfBirth != null && !dateOfBirth.isAfter(today);
        return RegistrationStepLayout(
          step: 2,
          headline: l10n.registrationBirthDateHeadline,
          description: l10n.registrationBirthDateDescription(
            RegistrationAge.minimum,
          ),
          action: DsButton(
            label: l10n.registrationContinue,
            onPressed: valid
                ? () => unawaited(
                    // Navigate, not push: a double tap opens it once.
                    context.router.navigate(const RegistrationProfileRoute()),
                  )
                : null,
          ),
          children: [
            DsDateField(
              label: l10n.registrationBirthDateLabel,
              pickerTitle: l10n.registrationBirthDateLabel,
              // An empty field opens the calendar on the month of the
              // youngest allowed age, not on the current month.
              pickerInitialDisplayDate: DateTime(
                today.year - RegistrationAge.minimum,
                today.month,
              ),
              confirmLabel: l10n.registrationBirthDateConfirm,
              firstDate: firstDate,
              lastDate: today,
              value: dateOfBirth,
              required: true,
              useRootNavigator: true,
              onChanged: (date) =>
                  bloc.add(RegistrationEvent.dateOfBirthChanged(date)),
            ),
          ],
        );
      },
    );
  }
}
