import 'package:client_preferences/src/common/config/constants/client_preferences_api_endpoints.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// `legal_documents_list_current` and `legal_documents_get_document` of the
/// `/v1` contract as decoded JSON. Both are open to guests (BRQ-14 S2.4).
abstract interface class PublishedLegalDocumentsRemoteDataSource {
  /// Every document in force, in [languageCode] (Russian when a document has
  /// no text in it).
  Future<DataMap> listCurrent({required String languageCode});

  Future<DataMap> get({
    required String documentId,
    required String languageCode,
  });
}

@Singleton(as: PublishedLegalDocumentsRemoteDataSource)
class PublishedLegalDocumentsRemoteDataSourceImpl
    implements PublishedLegalDocumentsRemoteDataSource {
  PublishedLegalDocumentsRemoteDataSourceImpl(
    @Named('publicApiClient') this._client,
  );

  /// The page size limit of the contract; there are eight document types.
  static const _limit = 100;

  final ApiClient _client;

  @override
  Future<DataMap> listCurrent({required String languageCode}) async {
    final response = await _client.get<DataMap>(
      ClientPreferencesApiEndpoints.legalDocuments,
      queryParameters: {'language': languageCode, 'limit': _limit},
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
      ClientPreferencesApiEndpoints.legalDocument(documentId),
      options: ApiOptions(headers: {'Accept-Language': languageCode}),
    );
    return response.data ?? const {};
  }
}
