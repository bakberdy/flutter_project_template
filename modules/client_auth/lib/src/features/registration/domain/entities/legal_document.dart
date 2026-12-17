import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:equatable/equatable.dart';

/// The current version of a legal document (contract
/// `LegalDocumentSummary`); a consent lists the exact [version] shown
/// (BRQ-14 S2.3, AC6).
class LegalDocument extends Equatable {
  const LegalDocument({
    required this.type,
    required this.version,
    required this.title,
  });

  final LegalDocumentType type;

  /// For example `1.0`.
  final String version;

  /// Localized for the interface language.
  final String title;

  @override
  List<Object?> get props => [type, version, title];
}
