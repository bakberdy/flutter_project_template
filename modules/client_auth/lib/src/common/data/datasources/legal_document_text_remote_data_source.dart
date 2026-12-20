import 'package:client_auth/src/common/data/models/legal_document_text_model/legal_document_text_model.dart';

/// The text of the current version of a consent document, as a link in the
/// registration or in the settings opens it.
///
/// A real implementation needs no session. A document that does not exist
/// throws an `Exception` (an `ApiException` or a `DioException` with status
/// 404); a failed request throws the same way.
abstract interface class LegalDocumentTextRemoteDataSource {
  /// The text of the document [documentId] (the id of its consent) in
  /// [languageCode].
  Future<LegalDocumentTextModel> getCurrent({
    required String documentId,
    required String languageCode,
  });
}
