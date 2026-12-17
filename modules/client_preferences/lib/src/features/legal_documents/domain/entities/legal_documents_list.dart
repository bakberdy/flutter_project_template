import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_summary.dart';
import 'package:equatable/equatable.dart';

/// The legal documents in force.
class LegalDocumentsList extends Equatable {
  const LegalDocumentsList({required this.documents, this.isSaved = false});

  final List<LegalDocumentSummary> documents;

  /// There is no connection: this is the last downloaded list (BRQ-14 A4).
  final bool isSaved;

  @override
  List<Object?> get props => [documents, isSaved];
}
