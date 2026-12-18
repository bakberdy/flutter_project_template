import 'package:client_auth/src/common/data/sample/sample_behavior.dart';
import 'package:client_auth/src/common/data/sample/sample_consent_catalog.dart';
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_model.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// [LegalDocumentsRemoteDataSource] on memory: the consents of
/// [SampleConsentCatalog] at its current version.
@Singleton(as: LegalDocumentsRemoteDataSource)
class SampleLegalDocumentsDataSource
    implements LegalDocumentsRemoteDataSource, SampleDataSource {
  SampleLegalDocumentsDataSource(this.catalog);

  static const listConsentsOp = 'legal_documents.list_consents';

  final SampleConsentCatalog catalog;
  final SampleBehavior behavior = SampleBehavior();

  /// The language codes the app asked in, oldest first.
  final List<String> askedLanguages = [];

  @override
  Future<List<ConsentModel>> listConsents({
    required String languageCode,
  }) async {
    await behavior.enter(listConsentsOp);
    askedLanguages.add(languageCode);
    return [
      for (final consent in catalog.consents)
        ConsentModel(
          id: consent.id,
          version: catalog.currentVersion,
          title: consent.titles[languageCode] ?? consent.titles['en'] ?? '',
          isRequired: consent.isRequired,
        ),
    ];
  }
}
