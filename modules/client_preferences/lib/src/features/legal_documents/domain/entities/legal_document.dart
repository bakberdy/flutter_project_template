import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_translation.dart';
import 'package:equatable/equatable.dart';

/// One version of a legal document in one language: the short summary and the
/// full text, both Markdown (BRQ-14 S2.2, 4.7).
class LegalDocument extends Equatable {
  const LegalDocument({
    required this.documentId,
    required this.documentType,
    required this.language,
    required this.version,
    required this.status,
    required this.title,
    required this.summary,
    required this.body,
    required this.effectiveAt,
    required this.translations,
  });

  final String documentId;

  /// Wire value of the contract's `LegalDocumentType`.
  final String documentType;

  /// `kk`, `ru` or `en`.
  final String language;
  final String version;

  /// `announced`, `effective` or `superseded` (BRQ-14 4.6).
  final String status;
  final String title;
  final String summary;
  final String body;
  final DateTime effectiveAt;

  /// The same version in the other languages.
  final List<LegalDocumentTranslation> translations;

  bool get isEffective => status == 'effective';

  /// The languages the reader can choose from, this document's included: the
  /// interface language first, then Russian and Kazakh. English is a courtesy
  /// translation, offered only in the English interface (BRQ-14 S2.1, R4).
  List<LegalDocumentTranslation> languagesFor(String interfaceLanguage) {
    final byLanguage = {
      for (final translation in translations) translation.language: translation,
      language: LegalDocumentTranslation(
        language: language,
        documentId: documentId,
      ),
    };
    return [
      for (final code in {interfaceLanguage, 'ru', 'kk'}) ?byLanguage[code],
    ];
  }

  @override
  List<Object?> get props => [
    documentId,
    documentType,
    language,
    version,
    status,
    title,
    summary,
    body,
    effectiveAt,
    translations,
  ];
}
