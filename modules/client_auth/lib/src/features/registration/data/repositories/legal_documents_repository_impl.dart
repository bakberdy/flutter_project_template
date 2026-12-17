import 'package:client_auth/src/features/registration/data/api/registration_api.dart'
    as api;
import 'package:client_auth/src/features/registration/data/datasources/legal_documents_remote_data_source.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document.dart';
import 'package:client_auth/src/features/registration/domain/entities/legal_document_type.dart';
import 'package:client_auth/src/features/registration/domain/repositories/legal_documents_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

/// Reads the current legal documents from the backend
/// (`legal_documents_list_current`). Types the registration does not use
/// (community rules, moderation policy and so on) are skipped.
@Singleton(as: LegalDocumentsRepository)
class LegalDocumentsRepositoryImpl implements LegalDocumentsRepository {
  LegalDocumentsRepositoryImpl(this._remote);

  final LegalDocumentsRemoteDataSource _remote;

  static const _types = {
    api.LegalDocumentType.termsOfService: LegalDocumentType.termsOfService,
    api.LegalDocumentType.privacyPolicy: LegalDocumentType.privacyPolicy,
    api.LegalDocumentType.personalDataConsent:
        LegalDocumentType.personalDataConsent,
    api.LegalDocumentType.consentC5Marketing:
        LegalDocumentType.consentC5Marketing,
  };

  @override
  FutureEither<List<LegalDocument>> currentDocuments({
    required String languageCode,
  }) async {
    try {
      final page = await _remote.listCurrent(languageCode: languageCode);
      return Right([
        for (final item in page.items)
          if (_types[item.documentType] case final type?)
            LegalDocument(
              type: type,
              version: item.version,
              title: item.title,
            ),
      ]);
    } on Exception catch (error) {
      return Left(
        await error.toFailure(source: '$runtimeType.currentDocuments'),
      );
    }
  }
}
