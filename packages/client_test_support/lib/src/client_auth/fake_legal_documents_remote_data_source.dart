// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/legal-documents` (the current versions) for the registration
/// (BRQ-01 S5.1, BRQ-14 S2.3): the four documents the registration consents
/// to, at [currentVersion], with a title in the language the app asks for.
/// Drop a type from [served] to play a server that has no current version
/// of it.
class FakeLegalDocumentsRemoteDataSource
    implements LegalDocumentsRemoteDataSource {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listCurrentOp = 'legal_documents.list_current';

  /// The version every current document has; a registration that sends
  /// another one is refused (`DOCUMENT_VERSION_NOT_CURRENT`).
  String currentVersion = '1.0';

  /// The document types the server has a current version of.
  final Set<LegalDocumentType> served = {
    LegalDocumentType.termsOfService,
    LegalDocumentType.privacyPolicy,
    LegalDocumentType.personalDataConsent,
    LegalDocumentType.consentC5Marketing,
    LegalDocumentType.communityRules,
    LegalDocumentType.organizerTerms,
  };

  /// The language codes the app asked in, oldest first.
  final List<String> askedLanguages = [];

  static const _titles =
      <LegalDocumentType, ({String en, String ru, String kk})>{
        LegalDocumentType.termsOfService: (
          en: 'Terms of Service',
          ru: 'Пользовательское соглашение',
          kk: 'Пайдаланушы келісімі',
        ),
        LegalDocumentType.privacyPolicy: (
          en: 'Privacy Policy',
          ru: 'Политика конфиденциальности',
          kk: 'Құпиялылық саясаты',
        ),
        LegalDocumentType.personalDataConsent: (
          en: 'Consent to personal data processing',
          ru: 'Согласие на обработку персональных данных',
          kk: 'Жеке деректерді өңдеуге келісім',
        ),
        LegalDocumentType.consentC5Marketing: (
          en: 'Consent to marketing messages',
          ru: 'Согласие на рекламные сообщения',
          kk: 'Жарнамалық хабарламаларға келісім',
        ),
        LegalDocumentType.communityRules: (
          en: 'Community Rules',
          ru: 'Правила сообщества',
          kk: 'Қауымдастық ережелері',
        ),
        LegalDocumentType.organizerTerms: (
          en: 'Organizer Terms',
          ru: 'Условия для организаторов',
          kk: 'Ұйымдастырушы шарттары',
        ),
      };

  @override
  Future<LegalDocumentPageResponse> listCurrent({
    required String languageCode,
  }) async {
    await FakeCallControl.instance.enter(listCurrentOp);
    askedLanguages.add(languageCode);
    final language = switch (languageCode) {
      'ru' => Language.ru,
      'kk' => Language.kk,
      _ => Language.en,
    };
    final items = [
      for (final MapEntry(key: type, value: names) in _titles.entries)
        if (served.contains(type))
          LegalDocumentSummary(
            documentId: 'doc-${type.value}',
            documentType: type,
            language: language,
            version: currentVersion,
            status: LegalDocumentStatus.effective,
            title: switch (languageCode) {
              'ru' => names.ru,
              'kk' => names.kk,
              _ => names.en,
            },
            effectiveAt: DateTime.utc(2026, 11),
            isAuthoritative: languageCode != 'en',
            upcoming: null,
          ),
    ];
    return LegalDocumentPageResponse(
      items: items,
      pagination: PaginationMeta(
        page: 1,
        limit: 100,
        totalItems: items.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }
}
