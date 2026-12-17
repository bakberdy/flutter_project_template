abstract final class ClientPreferencesApiEndpoints {
  static const String legalDocuments = '/v1/legal-documents';

  static String legalDocument(String documentId) =>
      '$legalDocuments/${Uri.encodeComponent(documentId)}';
}
