import 'package:equatable/equatable.dart';

/// The same version of a legal document in another language (BRQ-14 S2.1).
class LegalDocumentTranslation extends Equatable {
  const LegalDocumentTranslation({
    required this.language,
    required this.documentId,
  });

  /// `kk`, `ru` or `en`.
  final String language;
  final String documentId;

  @override
  List<Object?> get props => [language, documentId];
}
