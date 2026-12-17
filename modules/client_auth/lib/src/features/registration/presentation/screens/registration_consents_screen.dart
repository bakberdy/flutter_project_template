import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:brand/brand_config.dart';
import 'package:client_auth/src/common/config/router/client_auth_router.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/widgets/legal_document_link.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/entities/registration_data.dart';
import 'package:client_auth/src/features/registration/presentation/blocs/registration/registration_bloc.dart';
import 'package:client_auth/src/features/registration/presentation/widgets/registration_step_layout.dart';
import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:design_system/ui_mobile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// Registration, step 1 (BRQ-01 S5.1–S5.2, R9, A13, AC9): the agreement
/// summary with the Terms and Privacy links, the mandatory consent C1 and
/// the optional marketing consent C5, both unticked checkboxes. Continue
/// stays disabled until C1 is ticked. Back closes the registration.
@RoutePage()
class RegistrationConsentsScreen extends StatelessWidget {
  const RegistrationConsentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // The registration opens over the guest shell: closing its first step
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
            c1Granted: state.c1Granted,
            c5Granted: state.c5Granted,
            onClose: close,
          );
        }
        return _RegistrationLoadState(
          failure: switch (state.loadStatus) {
            ErrorStateStatus(:final failure) => failure,
            _ => null,
          },
          retrying: state.retrying,
          onClose: close,
        );
      },
    );
  }
}

class _ConsentsStep extends StatelessWidget {
  const _ConsentsStep({
    required this.data,
    required this.c1Granted,
    required this.c5Granted,
    required this.onClose,
  });

  final RegistrationData data;
  final bool c1Granted;
  final bool c5Granted;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<RegistrationBloc>();
    final terms = data.document(LegalDocumentType.termsOfService);
    final privacy = data.document(LegalDocumentType.privacyPolicy);
    final personalData = data.document(LegalDocumentType.personalDataConsent);
    final marketing = data.document(LegalDocumentType.consentC5Marketing);
    return RegistrationStepLayout(
      step: 1,
      headline: l10n.registrationConsentsHeadline(BrandConfig.appName),
      description: l10n.registrationConsentsSummary,
      onBack: onClose,
      action: DsButton(
        label: l10n.registrationContinue,
        onPressed: c1Granted
            ? () => unawaited(
                // Navigate, not push: a double tap opens it once.
                context.router.navigate(const RegistrationBirthDateRoute()),
              )
            : null,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: DsSpacing.spacing8,
          children: [
            LegalDocumentLink(
              label: l10n.registrationTermsLink,
              title: terms?.title ?? l10n.registrationTermsLink,
              summary: l10n.registrationTermsSummary(BrandConfig.appName),
              documentType: 'terms_of_service',
            ),
            LegalDocumentLink(
              label: l10n.registrationPrivacyLink,
              title: privacy?.title ?? l10n.registrationPrivacyLink,
              summary: l10n.registrationPrivacySummary(BrandConfig.appName),
              documentType: 'privacy_policy',
            ),
          ],
        ),
        DsCheckbox(
          selection: c1Granted
              ? DsCheckboxSelection.checked
              : DsCheckboxSelection.unchecked,
          label: l10n.registrationC1Label,
          description: l10n.registrationC1Description,
          onChanged: (granted) =>
              bloc.add(RegistrationEvent.c1Changed(granted: granted)),
        ),
        // C1 is also given with the personal-data consent (D4).
        LegalDocumentLink(
          label: l10n.registrationPersonalDataLink,
          title: personalData?.title ?? l10n.registrationPersonalDataLink,
          summary: l10n.registrationPersonalDataSummary(BrandConfig.appName),
          documentType: 'personal_data_consent',
        ),
        DsCheckbox(
          selection: c5Granted
              ? DsCheckboxSelection.checked
              : DsCheckboxSelection.unchecked,
          label: l10n.registrationC5Label(BrandConfig.appName),
          description: l10n.registrationC5Description,
          onChanged: (granted) =>
              bloc.add(RegistrationEvent.c5Changed(granted: granted)),
        ),
        LegalDocumentLink(
          label: l10n.registrationMarketingLink,
          title: marketing?.title ?? l10n.registrationMarketingLink,
          summary: l10n.registrationMarketingSummary(BrandConfig.appName),
          documentType: 'consent_c5_marketing',
        ),
      ],
    );
  }
}

/// The documents and catalogs are loading, or failed with [failure] and
/// can be retried.
class _RegistrationLoadState extends StatelessWidget {
  const _RegistrationLoadState({
    required this.onClose,
    this.failure,
    this.retrying = false,
  });

  final Failure? failure;

  /// Retry is running: the error stays and its button shows the load.
  final bool retrying;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final failure = this.failure;
    return Scaffold(
      appBar: DsAppBar(
        title: l10n.registrationTitle,
        showBack: onClose == null ? null : true,
        onBack: onClose,
      ),
      body: SafeArea(
        child: failure == null
            ? DsAnswerPage(
                status: DsAnswerPageStatus.loading,
                title: l10n.registrationLoadingTitle,
                description: l10n.registrationLoadingDescription,
              )
            : DsAnswerPage(
                status: failure is NoConnectionFailure
                    ? DsAnswerPageStatus.offline
                    : DsAnswerPageStatus.error,
                illustration: failure is NoConnectionFailure
                    ? StatusIllustration.offline
                    : StatusIllustration.error,
                title: l10n.registrationLoadErrorTitle,
                description: failure.messageTextOrDefault(context),
                primaryActionLabel: l10n.registrationRetry,
                primaryActionLoading: retrying,
                onPrimaryAction: () => context.read<RegistrationBloc>().add(
                  RegistrationEvent.started(
                    languageCode: Localizations.localeOf(context).languageCode,
                  ),
                ),
              ),
      ),
    );
  }
}
