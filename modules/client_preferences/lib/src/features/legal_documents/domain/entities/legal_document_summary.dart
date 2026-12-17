import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_upcoming.dart';
import 'package:equatable/equatable.dart';

/// A legal document in force, as a row of the list (BRQ-14 S2).
class LegalDocumentSummary extends Equatable {
  const LegalDocumentSummary({
    required this.documentId,
    required this.documentType,
    required this.version,
    required this.title,
    required this.effectiveAt,
    this.upcoming,
  });

  /// The id of the text of this version in one language.
  final String documentId;

  /// Wire value of the contract's `LegalDocumentType`, for example
  /// `privacy_policy`.
  final String documentType;
  final String version;
  final String title;
  final DateTime effectiveAt;

  /// The announced next version, if any (A3).
  final LegalDocumentUpcoming? upcoming;

  @override
  List<Object?> get props => [
    documentId,
    documentType,
    version,
    title,
    effectiveAt,
    upcoming,
  ];
}
