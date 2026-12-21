import 'package:client_preferences/src/common/config/constants/client_preferences_constants.dart';
import 'package:client_preferences/src/common/presentation/extensions/client_preferences_context_x.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_document_format.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/helpers/legal_markdown.dart';
import 'package:client_preferences/src/features/legal_documents/presentation/widgets/legal_text_block.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:markdown/markdown.dart' as md;

/// A legal document: the languages, the short summary, the version and its
/// date, then the full text.
class LegalDocumentContent extends StatefulWidget {
  const LegalDocumentContent({
    required this.details,
    required this.onLanguage,
    this.loadingLanguage,
    this.selectedLanguage,
    super.key,
  });

  final LegalDocumentDetails details;

  /// The language being loaded: its chip is selected and the text of the
  /// other language is replaced by placeholders.
  final String? loadingLanguage;

  /// The language whose chip is selected.
  final String? selectedLanguage;
  final ValueChanged<String> onLanguage;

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
    const languages = ClientPreferencesConstants.supportedLocales;
    final summary = legalMarkdownToPlainText(document.summary);
    final loadingLanguage = widget.loadingLanguage;
    final parts = [
      Wrap(
        spacing: DsSpacing.spacing8,
        runSpacing: DsSpacing.spacing8,
        children: [
          for (final language in languages)
            DsFilterChip(
              label: context.legalLanguageName(language.languageCode),
              selected: language.languageCode == widget.selectedLanguage,
              onSelected: (_) => widget.onLanguage(language.languageCode),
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
