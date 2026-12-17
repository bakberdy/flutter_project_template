import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_translation.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_document_format.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_markdown.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_text_block.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:markdown/markdown.dart' as md;

/// A legal document: the languages, the short summary, the version and its
/// date, then the full text (BRQ-14 S2.1, S2.2, R4).
class LegalDocumentContent extends StatefulWidget {
  const LegalDocumentContent({
    required this.details,
    required this.onLanguage,
    required this.onUpcoming,
    this.loadingLanguage,
    super.key,
  });

  final LegalDocumentDetails details;

  /// The language being loaded: its chip is selected and the text of the
  /// other language is replaced by placeholders.
  final String? loadingLanguage;
  final ValueChanged<LegalDocumentTranslation> onLanguage;

  /// «Посмотреть» on the notice of the next version (A3).
  final ValueChanged<LegalDocumentUpcoming> onUpcoming;

  @override
  State<LegalDocumentContent> createState() => _LegalDocumentContentState();
}

class _LegalDocumentContentState extends State<LegalDocumentContent> {
  late List<md.Node> _body = _parse();

  List<md.Node> _parse() => parseLegalMarkdown(widget.details.document.body);

  @override
  void didUpdateWidget(LegalDocumentContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.details.document.body != widget.details.document.body) {
      _body = _parse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final details = widget.details;
    final document = details.document;
    final l10n = context.l10n;
    final scheme = context.dsColors;
    final text = context.dsText;
    final languages = document.languagesFor(l10n.localeName);
    final upcoming = details.upcoming;
    final summary = legalMarkdownToPlainText(document.summary);
    final loadingLanguage = widget.loadingLanguage;
    final parts = [
      if (languages.length > 1)
        Wrap(
          spacing: DsSpacing.spacing8,
          runSpacing: DsSpacing.spacing8,
          children: [
            for (final language in languages)
              DsFilterChip(
                label: context.legalLanguageName(language.language),
                selected:
                    language.language == (loadingLanguage ?? document.language),
                onSelected: (_) => widget.onLanguage(language),
              ),
          ],
        ),
      if (loadingLanguage != null)
        Semantics(
          label: l10n.legalLoadingTitle,
          liveRegion: true,
          child: const DsSkeleton(
            type: DsSkeletonType.card,
            shimmer: true,
          ),
        )
      else ...[
        if (details.isSaved)
          DsBanner(
            tone: DsBannerTone.offline,
            title: l10n.legalOfflineTitle,
            message: l10n.legalDocumentSaved(document.version),
          ),
        if (upcoming != null)
          DsBanner(
            title: l10n.legalUpcomingTitle(document.title),
            message: l10n.legalUpcomingMessage(
              daysUntilEffective(upcoming.effectiveAt),
              context.legalDate(upcoming.effectiveAt),
            ),
            primaryActionLabel: l10n.legalUpcomingOpen,
            onPrimaryAction: () => widget.onUpcoming(upcoming),
          ),
        if (summary.trim().isNotEmpty)
          DsCallout(
            overline: l10n.legalSummaryOverline,
            title: l10n.legalSummaryTitle,
            description: summary,
          ),
        Text(
          l10n.legalDocumentVersion(
            document.version,
            context.legalDate(document.effectiveAt),
          ),
          style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        for (final node in _body) LegalTextBlock(node: node),
        Text(
          l10n.legalKazakhPrevails,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    ];
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.spacing16,
        DsSpacing.spacing16,
        DsSpacing.spacing16,
        DsSpacing.spacing24,
      ),
      itemCount: parts.length,
      separatorBuilder: (_, _) => const SizedBox(height: DsSpacing.spacing16),
      itemBuilder: (_, index) => parts[index],
    );
  }
}
