import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/features/registration/domain/failures/catalog_item_invalid_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/display_name_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/document_version_not_current_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/identity_already_registered_failure.dart';
import 'package:client_auth/src/features/registration/domain/failures/registration_age_failure.dart';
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

/// Registration, step 3 (BRQ-01 S5.4–S5.5, R11, A16): the display name,
/// the optional interests (hidden while the catalog has none) and the
/// preselected city to confirm; the interface language is not asked.
/// Creating the account signs in and the shell opens on the Feed (D6); a
/// refused age replaces the flow with the stop screen (D5).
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
          // Shown under the name field.
          case DisplayNameFailure():
            break;
          // The backend refused the age: a full-screen stop (A14, AC10).
          case RegistrationAgeFailure():
            unawaited(
              context.router.replaceAll([
                RegistrationStopRoute(failure: failure),
              ]),
            );
          // The token is used up: back to the phone step (D6).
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
          // The catalog changed: choose again from the reloaded one.
          case CatalogItemInvalidFailure():
            _showError(context, failure);
            bloc.add(RegistrationEvent.started(languageCode: languageCode));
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
    final text = context.dsText;
    final scheme = context.dsColors;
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
        final categories = data?.categories ?? const <CatalogCategory>[];
        return RegistrationStepLayout(
          step: 3,
          spacing: DsSpacing.spacing16,
          headline: l10n.registrationProfileHeadline,
          description: l10n.registrationProfileDescription,
          action: DsButton(
            label: l10n.registrationSubmit,
            loading: submitting,
            onPressed: data == null || state.cityId == null ? null : _submit,
          ),
          children: [
            DsTextField(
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
              textInputAction: TextInputAction.done,
              onChanged: (name) =>
                  bloc.add(RegistrationEvent.displayNameChanged(name)),
            ),
            if (categories.isNotEmpty) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: DsSpacing.spacing4,
                children: [
                  Text(
                    l10n.registrationInterestsTitle,
                    style: text.titleLarge?.copyWith(color: scheme.onSurface),
                  ),
                  Text(
                    l10n.registrationInterestsDescription,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: DsSpacing.spacing8,
                runSpacing: DsSpacing.spacing8,
                children: [
                  for (final category in categories)
                    DsFilterChip(
                      label: category.name,
                      selected: state.interestIds.contains(category.id),
                      onSelected: (selected) => bloc.add(
                        RegistrationEvent.interestToggled(
                          id: category.id,
                          selected: selected,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            DsSelectField<String>(
              label: l10n.registrationCityLabel,
              required: true,
              useRootNavigator: true,
              value: state.cityId,
              options: [
                for (final city in data?.cities ?? const <CatalogCity>[])
                  DsSelectOption(value: city.id, label: city.name),
              ],
              onChanged: (cityId) {
                if (cityId != null) {
                  bloc.add(RegistrationEvent.cityChanged(cityId));
                }
              },
            ),
          ],
        );
      },
    );
  }
}
