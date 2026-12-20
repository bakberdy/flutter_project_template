import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_session_not_saved_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_token_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/rules/display_name_rule.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/extensions/registration_failure_text_x.dart';
import 'package:client_auth/src/features/registration/presentation/widgets/registration_step_layout.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Registration, step 2: the display name. Creating the account signs in
/// and the app closes the flow.
@RoutePage()
class RegistrationProfileScreen extends StatefulWidget {
  const RegistrationProfileScreen({super.key});

  @override
  State<RegistrationProfileScreen> createState() =>
      _RegistrationProfileScreenState();
}

class _RegistrationProfileScreenState extends State<RegistrationProfileScreen> {
  late final TextEditingController _name = TextEditingController(
    text: context.read<RegistrationBloc>().state.displayName,
  );
  final _form = GlobalKey<DsFormScopeState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() =>
      context.read<RegistrationBloc>().add(const RegistrationEvent.submitted());

  void _onSubmitChanged(BuildContext context, RegistrationState state) {
    switch (state.submitStatus) {
      case SuccessStateStatus():
        // The app closes the flow once the user has loaded.
        context.read<CoreNavigationBloc>().add(
          const CoreNavigationEvent.authenticated(),
        );
      case ErrorStateStatus(:final failure):
        final bloc = context.read<RegistrationBloc>();
        final languageCode = Localizations.localeOf(context).languageCode;
        switch (failure) {
          // Shown under the name field, which takes the focus.
          case DisplayNameFailure():
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _form.currentState?.focusFirstError(),
            );
          // The token is used up: back to the phone step.
          case RegistrationTokenInvalidFailure() ||
              IdentityAlreadyRegisteredFailure() ||
              RegistrationSessionNotSavedFailure():
            _showError(context, failure);
            unawaited(context.startSignIn());
          // New document versions: consent again to the reloaded ones.
          case DocumentVersionNotCurrentFailure():
            _showError(context, failure);
            bloc.add(
              RegistrationEvent.started(
                languageCode: languageCode,
                resetConsents: true,
              ),
            );
            context.router.popUntilRoot();
          default:
            _showError(context, failure);
        }
      default:
        break;
    }
  }

  static void _showError(BuildContext context, Failure failure) =>
      DsSnackbar.show(
        context,
        message: failure.registrationMessage(context),
        tone: DsSnackbarTone.error,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RegistrationBloc>();
    return BlocConsumer<RegistrationBloc, RegistrationState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: _onSubmitChanged,
      builder: (context, state) {
        final data = state.data;
        final submitting = state.submitStatus.isLoading;
        final nameError = switch (state.submitStatus) {
          ErrorStateStatus(:final failure) => failure.displayNameMessage(
            context,
          ),
          _ => null,
        };
        return RegistrationStepLayout(
          step: 2,
          spacing: DsSpacing.spacing16,
          headline: l10n.registrationProfileHeadline,
          description: l10n.registrationProfileDescription,
          action: DsButton(
            label: l10n.registrationSubmit,
            loading: submitting,
            onPressed: data == null ? null : _submit,
          ),
          children: [
            DsFormScope(
              key: _form,
              onSubmit: data == null || submitting ? null : _submit,
              child: DsTextField(
                label: l10n.registrationNameLabel,
                controller: _name,
                required: true,
                helperText: l10n.registrationNameHelper(
                  DisplayNameRule.minLength,
                  DisplayNameRule.maxLength,
                ),
                errorText: nameError,
                maxLength: DisplayNameRule.maxLength,
                showCounter: true,
                textCapitalization: TextCapitalization.words,
                autocorrect: false,
                autofillHints: const [AutofillHints.name],
                onChanged: (name) =>
                    bloc.add(RegistrationEvent.displayNameChanged(name)),
              ),
            ),
          ],
        );
      },
    );
  }
}
