import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// What the document page shows.
class LegalDocumentDetails extends Equatable {
  const LegalDocumentDetails({
    required this.document,
    required this.language,
    this.isSaved = false,
  });

  final LegalDocument document;

  /// `ru`, `kk` or `en`: the language the text was asked in.
  final String language;

  /// There is no connection: this is the last downloaded version.
  final bool isSaved;

  @override
  List<Object?> get props => [document, language, isSaved];
}
