import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// `legal_documents_list_current` (filtered to one type) and
/// `legal_documents_get_document` of the `/v1` contract as decoded JSON.
abstract interface class LegalDocumentTextRemoteDataSource {
  Future<DataMap> listCurrent({
    required String type,
    required String languageCode,
  });

  Future<DataMap> get({
    required String documentId,
    required String languageCode,
  });
}

@Singleton(as: LegalDocumentTextRemoteDataSource)
class LegalDocumentTextRemoteDataSourceImpl
    implements LegalDocumentTextRemoteDataSource {
  LegalDocumentTextRemoteDataSourceImpl(
    @Named('publicApiClient') this._client,
  );

  static const path = '/v1/legal-documents';

  final ApiClient _client;

  @override
  Future<DataMap> listCurrent({
    required String type,
    required String languageCode,
  }) async {
    final response = await _client.get<DataMap>(
      path,
      queryParameters: {'document_type': type, 'limit': 1},
      options: ApiOptions(headers: {'Accept-Language': languageCode}),
    );
    return response.data ?? const {};
  }

  @override
  Future<DataMap> get({
    required String documentId,
    required String languageCode,
  }) async {
    final response = await _client.get<DataMap>(
      '$path/$documentId',
      options: ApiOptions(headers: {'Accept-Language': languageCode}),
    );
    return response.data ?? const {};
  }
}
