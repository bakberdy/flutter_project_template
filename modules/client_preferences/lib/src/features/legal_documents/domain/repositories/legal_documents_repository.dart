import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_document_details.dart';
import 'package:client_preferences/src/features/legal_documents/domain/entities/legal_documents_list.dart';
import 'package:core/core.dart';

/// The published legal documents; no sign-in is needed (BRQ-14 S2.4).
///
/// Without a connection both answer with the last downloaded content, marked
/// as saved (A4), or with the failure when nothing was downloaded.
abstract interface class LegalDocumentsRepository {
  /// The documents in force, in the order of the server.
  FutureEither<LegalDocumentsList> list({required String languageCode});

  /// The version [documentId] of the document [documentType]. The saved
  /// content is the last downloaded version in force of [documentType] in
  /// [languageCode], whichever version was asked for.
  FutureEither<LegalDocumentDetails> document({
    required String documentType,
    required String documentId,
    required String languageCode,
  });
}
