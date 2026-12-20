import 'package:client_auth/src/features/registration/data/models/consent_document_model/consent_document_model.dart';

/// The consents the registration asks for.
///
/// Which consents exist and which are required is decided here, not in the
/// app: an app with a single consent, or with none, answers a shorter list.
/// A real implementation needs no session.
///
/// A failed request throws an `Exception` (an `ApiException` or a
/// `DioException`).
abstract interface class LegalDocumentsRemoteDataSource {
  /// The current consents with titles in [languageCode] (`ru`, `kk` or
  /// `en`).
  Future<List<ConsentDocumentModel>> listConsents({
    required String languageCode,
  });
}
