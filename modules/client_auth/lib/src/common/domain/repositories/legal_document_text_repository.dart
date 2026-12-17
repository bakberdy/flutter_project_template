import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:core/core.dart';

/// `legal_documents_list_current` (to find the id) and
/// `legal_documents_get_document` (the text).
abstract interface class LegalDocumentTextRepository {
  /// The id of the current document of [type], the wire value of the
  /// contract's `LegalDocumentType` (for example `terms_of_service`).
  FutureEither<String> currentDocumentId({
    required String type,
    required String languageCode,
  });

  FutureEither<LegalDocumentText> document({
    required String documentId,
    required String languageCode,
  });
}
