import 'package:equatable/equatable.dart';

/// The announced next version of a legal document (BRQ-14 A3).
class LegalDocumentUpcoming extends Equatable {
  const LegalDocumentUpcoming({
    required this.documentId,
    required this.version,
    required this.effectiveAt,
  });

  final String documentId;
  final String version;
  final DateTime effectiveAt;

  @override
  List<Object?> get props => [documentId, version, effectiveAt];
}
