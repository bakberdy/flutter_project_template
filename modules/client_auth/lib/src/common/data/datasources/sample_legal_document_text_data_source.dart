import 'package:client_auth/src/common/data/datasources/legal_document_text_remote_data_source.dart';
import 'package:client_auth/src/common/data/models/legal_document_text_model.dart';
import 'package:client_auth/src/common/data/sample/sample_api_error.dart';
import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/common/data/sample/sample_consent_catalog.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// [LegalDocumentTextRemoteDataSource] on memory: a short placeholder text
/// for each consent of `SampleConsentCatalog`, in `en`, `ru` and
/// `kk`. An id no consent has fails with status 404.
@Singleton(as: LegalDocumentTextRemoteDataSource)
class SampleLegalDocumentTextDataSource
    implements LegalDocumentTextRemoteDataSource, SampleDataSource {
  SampleLegalDocumentTextDataSource(this._catalog);

  static const getCurrentOp = 'legal_document_text.get_current';

  final SampleConsentCatalog _catalog;
  final SampleBehavior behavior = SampleBehavior();

  /// The ids asked for, oldest first.
  final List<String> askedIds = [];

  static const _summaries = {
    'en': 'This is a sample document. Replace it with your own text.',
    'ru': 'Это пример документа. Замените его своим текстом.',
    'kk': 'Бұл құжаттың үлгісі. Оны өз мәтініңізбен ауыстырыңыз.',
  };

  static const _bodies = {
    'en': 'The full text of the document goes here.',
    'ru': 'Здесь находится полный текст документа.',
    'kk': 'Құжаттың толық мәтіні осында орналасады.',
  };

  @override
  Future<LegalDocumentTextModel> getCurrent({
    required String documentId,
    required String languageCode,
  }) async {
    await behavior.enter(getCurrentOp);
    askedIds.add(documentId);
    final consent = _catalog.consents
        .where((consent) => consent.id == documentId)
        .firstOrNull;
    if (consent == null) {
      throw sampleApiError(
        path: '/sample/legal-documents/$documentId',
        method: 'GET',
        statusCode: 404,
        errorCode: 'LEGAL_DOCUMENT_NOT_FOUND',
      );
    }
    final language = _summaries.containsKey(languageCode) ? languageCode : 'en';
    return LegalDocumentTextModel(
      title: consent.titles[language] ?? consent.titles['en'] ?? '',
      summary: _summaries[language] ?? '',
      body: _bodies[language] ?? '',
    );
  }
}
