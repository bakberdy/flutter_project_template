import 'package:brand/brand_config.dart';
import 'package:client_auth/src/common/presentation/extensions/client_auth_context_x.dart';
import 'package:client_auth/src/common/presentation/widgets/legal_document_link.dart';
import 'package:client_auth/src/features/risk_acknowledgment/domain/entities/acknowledgment_document.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared/shared.dart';

/// The text, the document links and the required checkbox of the risk
/// acknowledgment (BRQ-01 S6.1, S6.2, R14, A21). The checkbox is never
/// pre-ticked. The two actions are [RiskAcknowledgmentActions], in the bottom
/// bar of the screen, so a Snackbar about them floats above them.
class RiskAcknowledgmentContent extends StatelessWidget {
  const RiskAcknowledgmentContent({
    required this.kind,
    required this.documents,
    required this.checked,
    required this.submitting,
    required this.onCheckChanged,
    super.key,
  });

  final AcknowledgmentKind kind;
  final List<AcknowledgmentDocument> documents;
  final bool checked;
  final bool submitting;
  final ValueChanged<bool> onCheckChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final organizer = kind == AcknowledgmentKind.organizer;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing16,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.riskAckHeadline,
              style: text.headlineSmall?.copyWith(color: scheme.onSurface),
            ),
          ),
          Text(
            organizer
                ? l10n.riskAckOrganizerBody(BrandConfig.appName)
                : l10n.riskAckBody(BrandConfig.appName),
            style: text.bodyLarge?.copyWith(color: scheme.onSurface),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DsSpacing.spacing8,
            children: [
              LegalDocumentLink(
                label: l10n.registrationTermsLink,
                title: l10n.registrationTermsLink,
                summary: l10n.registrationTermsSummary(BrandConfig.appName),
                documentType: 'terms_of_service',
              ),
              LegalDocumentLink(
                label: l10n.riskAckCommunityRulesLink,
                title: l10n.riskAckCommunityRulesLink,
                summary: l10n.riskAckCommunityRulesSummary,
                documentType: 'community_rules',
              ),
              if (organizer)
                LegalDocumentLink(
                  label: l10n.riskAckOrganizerTermsLink,
                  title: l10n.riskAckOrganizerTermsLink,
                  summary: l10n.riskAckOrganizerTermsSummary(
                    BrandConfig.appName,
                  ),
                  documentType: 'organizer_terms',
                ),
            ],
          ),
          DsCheckbox(
            selection: checked
                ? DsCheckboxSelection.checked
                : DsCheckboxSelection.unchecked,
            label: l10n.riskAckCheckboxLabel,
            description: l10n.riskAckCheckboxDescription,
            availability: submitting
                ? DsFieldAvailability.disabled
                : DsFieldAvailability.enabled,
            onChanged: onCheckChanged,
          ),
        ],
      ),
    );
  }
}

/// Continue and Not now of the risk acknowledgment (BRQ-01 S6.3, A21):
/// Continue stays disabled until the box is ticked and shows its loading
/// state while the acceptance is stored; Not now is disabled meanwhile.
class RiskAcknowledgmentActions extends StatelessWidget {
  const RiskAcknowledgmentActions({
    required this.checked,
    required this.submitting,
    required this.onContinue,
    required this.onDecline,
    super.key,
  });

  final bool checked;
  final bool submitting;
  final VoidCallback onContinue;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(DsSpacing.spacing16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: DsSpacing.spacing8,
        children: [
          DsButton(
            label: l10n.riskAckContinue,
            loading: submitting,
            onPressed: checked ? onContinue : null,
          ),
          DsButton(
            label: l10n.riskAckDecline,
            type: DsButtonType.text,
            onPressed: submitting ? null : onDecline,
          ),
        ],
      ),
    );
  }
}
