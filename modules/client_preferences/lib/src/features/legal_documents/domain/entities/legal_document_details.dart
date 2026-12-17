import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:equatable/equatable.dart';

/// What the document page shows.
class LegalDocumentDetails extends Equatable {
  const LegalDocumentDetails({
    required this.document,
    this.isSaved = false,
    this.upcoming,
  });

  final LegalDocument document;

  /// There is no connection: this is the last downloaded version (BRQ-14 A4).
  final bool isSaved;

  /// The announced next version of [document] (A3).
  final LegalDocumentUpcoming? upcoming;

  @override
  List<Object?> get props => [document, isSaved, upcoming];
}
