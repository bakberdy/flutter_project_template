import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:core/core.dart';

/// The current legal documents (`legal_documents_list_current`, BRQ-14
/// S2.1, BRQ-01 S5.1).
abstract interface class LegalDocumentsRepository {
  /// One current version per document type, titles in [languageCode]
  /// (`ru`, `kk` or `en`).
  FutureEither<List<LegalDocument>> currentDocuments({
    required String languageCode,
  });
}
