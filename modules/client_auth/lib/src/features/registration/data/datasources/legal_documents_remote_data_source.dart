import 'package:client_auth/src/features/registration/data/api/registration_api.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// `legal_documents_list_current` of the generated `/v1` client.
abstract interface class LegalDocumentsRemoteDataSource {
  Future<LegalDocumentPageResponse> listCurrent({required String languageCode});
}

@Singleton(as: LegalDocumentsRemoteDataSource)
class LegalDocumentsRemoteDataSourceImpl
    implements LegalDocumentsRemoteDataSource {
  LegalDocumentsRemoteDataSourceImpl(this._api);

  /// One row per document type; eight types fit one page.
  static const pageSize = 100;

  final RegistrationApi _api;

  @override
  Future<LegalDocumentPageResponse> listCurrent({
    required String languageCode,
  }) => _api.legalDocuments.legalDocumentsListCurrent(
    pageNumber: 1,
    limit: pageSize,
    options: Options(headers: {'Accept-Language': languageCode}),
  );
}
