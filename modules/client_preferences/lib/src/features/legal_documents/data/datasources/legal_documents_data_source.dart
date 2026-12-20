import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_model/legal_document_model.dart';
import 'package:client_preferences/src/features/legal_documents/data/models/legal_document_summary_model/legal_document_summary_model.dart';

/// The legal documents in force. They are public: no sign-in is needed.
///
/// An app connects its backend by implementing this interface and registering
/// the implementation in its dependency injection. Every method throws an
/// `ApiException` of `core` for an expected failure (no connection, timeout, an
/// error answer); the repository maps it to a `Failure` and falls back to the
/// copy kept on the device.
abstract interface class LegalDocumentsDataSource {
  /// Every document in force, in the order they are shown, with titles in
  /// [languageCode] (`ru`, `kk` or `en`).
  Future<List<LegalDocumentSummaryModel>> list({required String languageCode});

  /// The text in force of the document [code] in [languageCode].
  ///
  /// Throws an error answer with the status 404 when no such document exists.
  Future<LegalDocumentModel> get({
    required String code,
    required String languageCode,
  });
}
