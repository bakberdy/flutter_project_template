import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:equatable/equatable.dart';

/// What the registration shows: the current legal documents.
class RegistrationData extends Equatable {
  const RegistrationData({required this.documents});

  /// One per [LegalDocumentType], each required type present.
  final List<LegalDocument> documents;

  /// The current version of [type].
  LegalDocument? document(LegalDocumentType type) {
    for (final document in documents) {
      if (document.type == type) return document;
    }
    return null;
  }

  @override
  List<Object?> get props => [documents];
}
