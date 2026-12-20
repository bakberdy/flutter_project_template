// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/data/models/consent_document_model/consent_document_model.dart';
import 'package:client_test_support/src/client_auth/sample/sample_consent_catalog.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';

/// [LegalDocumentsRemoteDataSource] on memory: the consents of
/// [SampleConsentCatalog] at its current version.
class SampleLegalDocumentsDataSource implements LegalDocumentsRemoteDataSource {
  SampleLegalDocumentsDataSource(this.catalog);

  static const listConsentsOp = 'legal_documents.list_consents';

  final SampleConsentCatalog catalog;
  final SampleCalls behavior = SampleCalls();

  /// The language codes the app asked in, oldest first.
  final List<String> askedLanguages = [];

  @override
  Future<List<ConsentDocumentModel>> listConsents({
    required String languageCode,
  }) async {
    await behavior.enter(listConsentsOp);
    askedLanguages.add(languageCode);
    return [
      for (final consent in catalog.consents)
        ConsentDocumentModel(
          id: consent.id,
          version: catalog.currentVersion,
          title: consent.titles[languageCode] ?? consent.titles['en'] ?? '',
          isRequired: consent.isRequired,
        ),
    ];
  }
}
