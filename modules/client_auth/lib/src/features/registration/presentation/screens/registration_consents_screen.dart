import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:brand/brand_config.dart';
import 'package:client_auth/src/common/config/constants/client_auth_navigation_paths.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/widgets/legal_document_link.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/widgets/registration_step_layout.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Registration, step 1: the consents the data source asks for, each an
/// unticked checkbox with a link to its document. Continue stays disabled
/// until every required consent is ticked. Back closes the registration.
@RoutePage()
class RegistrationConsentsScreen extends StatelessWidget {
  const RegistrationConsentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The registration opens over the app: closing its first step
    // pops the whole flow from the root router.
    final flowRouter = context.router.parent<StackRouter>();
    final close = flowRouter != null && flowRouter.canPop()
        ? () => unawaited(flowRouter.maybePop())
        : null;
    return BlocBuilder<RegistrationBloc, RegistrationState>(
      builder: (context, state) {
        final data = state.data;
        if (data != null) {
          return _ConsentsStep(
            data: data,
            continueButton: state.continueButton,
            onClose: close,
          );
        }
        return _RegistrationLoadState(
          status: state.loadStatus,
          retryButton: state.retryButton,
          onClose: close,
        );
      },
    );
  }
}

class _ConsentsStep extends StatelessWidget {
  const _ConsentsStep({
    required this.data,
    required this.continueButton,
    required this.onClose,
  });

  final RegistrationData data;
  final ButtonStatus continueButton;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RegistrationBloc>();
    return RegistrationStepLayout(
      step: 1,
      headline: l10n.registrationConsentsHeadline(BrandConfig.appName),
      description: l10n.registrationConsentsSummary,
      onBack: onClose,
      action: DsButton(
        label: l10n.registrationContinue,
        onPressed: continueButton.isEnabled
            ? () => unawaited(
                // Navigate, not push: a double tap opens it once.
                context.router.navigatePath(
                  ClientAuthNavigationPaths.registrationProfile,
                ),
              )
            : null,
      ),
      children: [
        for (final consent in data.consents)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing8,
            children: [
              DsCheckbox(
                selection: data.grantedIds.contains(consent.id)
                    ? DsCheckboxSelection.checked
                    : DsCheckboxSelection.unchecked,
                label: consent.title,
                description: consent.isRequired
                    ? l10n.registrationConsentRequired
                    : l10n.registrationConsentOptional,
                onChanged: (granted) => bloc.add(
                  RegistrationEvent.consentChanged(
                    id: consent.id,
                    granted: granted,
                  ),
                ),
              ),
              LegalDocumentLink(
                label: l10n.registrationReadDocument,
                title: consent.title,
                documentId: consent.id,
              ),
            ],
          ),
      ],
    );
  }
}

/// The documents are loading, or failed and can be retried with
/// [retryButton].
class _RegistrationLoadState extends StatelessWidget {
  const _RegistrationLoadState({
    required this.status,
    required this.retryButton,
    required this.onClose,
  });

  final StateStatus status;

  /// Retry: while it runs, the error stays and the button shows the load.
  final ButtonStatus retryButton;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = this.status;
    return Scaffold(
      appBar: DsAppBar(
        title: l10n.registrationTitle,
        showBack: onClose == null ? null : true,
        onBack: onClose,
      ),
      body: SafeArea(
        child: status is! ErrorStateStatus
            ? DsAnswerPage(
                status: DsAnswerPageStatus.loading,
                title: l10n.registrationLoadingTitle,
                description: l10n.registrationLoadingDescription,
              )
            : DsAnswerPage(
                status: status.failure is NoConnectionFailure
                    ? DsAnswerPageStatus.offline
                    : DsAnswerPageStatus.error,
                illustration: status.failure is NoConnectionFailure
                    ? StatusIllustration.offline
                    : StatusIllustration.error,
                title: l10n.registrationLoadErrorTitle,
                description: status.failure.messageTextOrDefault(context),
                primaryActionLabel: l10n.registrationRetry,
                primaryActionLoading: retryButton.isLoading,
                onPrimaryAction: () {
                  context.read<RegistrationBloc>().add(
                    RegistrationEvent.retried(
                      languageCode: Localizations.localeOf(
                        context,
                      ).languageCode,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
