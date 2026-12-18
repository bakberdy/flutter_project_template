import 'package:shared/src/common/navigation/paths/client_path_builder.dart';

/// Pages of the preferences module that other modules and the app open.
abstract final class ClientPreferencesPaths {
  /// Relative paths: they open only inside the Profile tab,
  /// through the router of the tab (`context.router.pushPath`), never as root
  /// paths.
  static const String settings = 'settings';
  static const String appearance = 'appearance';
  static const String locale = 'locale';

  /// Root paths: the legal documents, open without a signed-in user as well.
  static const String legalDocuments = '/documents';
  static const String legalDocument = '/documents/:code';

  /// [code] is the code the legal documents data source gives the document.
  static String legalDocumentOf({required String code}) =>
      buildClientPath(legalDocument, params: {'code': code});
}
