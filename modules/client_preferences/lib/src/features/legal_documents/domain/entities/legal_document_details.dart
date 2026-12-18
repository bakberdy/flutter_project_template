import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:equatable/equatable.dart';

/// What the document page shows.
class LegalDocumentDetails extends Equatable {
  const LegalDocumentDetails({required this.document, this.isSaved = false});

  final LegalDocument document;

  /// There is no connection: this is the last downloaded version.
  final bool isSaved;

  @override
  List<Object?> get props => [document, isSaved];
}
