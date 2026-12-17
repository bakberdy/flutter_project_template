import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_document_format.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';

/// The rows of the legal documents: title, version and effective date.
class LegalDocumentsContent extends StatelessWidget {
  const LegalDocumentsContent({
    required this.list,
    required this.onOpen,
    super.key,
  });

  final LegalDocumentsList list;
  final ValueChanged<LegalDocumentSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.spacing16,
        DsSpacing.spacing16,
        DsSpacing.spacing16,
        DsSpacing.spacing24,
      ),
      children: [
        if (list.isSaved)
          Padding(
            padding: const EdgeInsets.only(bottom: DsSpacing.spacing16),
            child: DsBanner(
              tone: DsBannerTone.offline,
              title: l10n.legalOfflineTitle,
              message: l10n.legalListSaved,
            ),
          ),
        for (final document in list.documents)
          DsSettingsRow(
            title: document.title,
            description: l10n.legalRowVersion(
              document.version,
              context.legalDate(document.effectiveAt),
            ),
            onTap: () => onOpen(document),
          ),
      ],
    );
  }
}
