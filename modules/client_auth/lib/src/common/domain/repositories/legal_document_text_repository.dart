import 'package:client_auth/src/common/domain/entities/legal_document_text.dart';
import 'package:core/core.dart';

/// The text of the current version of a consent document.
abstract interface class LegalDocumentTextRepository {
  FutureEither<LegalDocumentText> document({
    required String documentId,
    required String languageCode,
  });
}
