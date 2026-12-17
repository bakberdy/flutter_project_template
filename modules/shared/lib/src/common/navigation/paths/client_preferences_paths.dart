import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the preferences module that other modules and the app open.
abstract final class ClientPreferencesPaths {
  /// Relative paths (BRQ-02 S1): they open only inside the Profile tab,
  /// through the router of the tab (`context.router.pushPath`), never as root
  /// paths.
  static const String settings = 'settings';
  static const String appearance = 'appearance';
  static const String locale = 'locale';

  /// Root paths: the legal documents, open to a guest as well (BRQ-14 S2.4,
  /// AC5).
  static const String legalDocuments = '/documents';
  static const String legalDocument = '/documents/:documentType/:documentId';

  /// [documentType] is the wire value of the contract's `LegalDocumentType`.
  static String legalDocumentOf({
    required String documentType,
    required String documentId,
  }) => buildClientPath(
    legalDocument,
    params: {'documentType': documentType, 'documentId': documentId},
  );
}
