import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:core/core.dart';

/// The published legal documents; no sign-in is needed.
///
/// Without a connection both answer with the last downloaded content, marked
/// as saved, or with the failure when nothing was downloaded.
abstract interface class LegalDocumentsRepository {
  /// The documents in force, in the order of the data source.
  FutureEither<LegalDocumentsList> list({required String languageCode});

  /// The document [code] in [languageCode].
  FutureEither<LegalDocumentDetails> document({
    required String code,
    required String languageCode,
  });
}
