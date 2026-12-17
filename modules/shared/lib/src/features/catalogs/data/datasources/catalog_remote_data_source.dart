import 'package:core/core.dart';

/// `catalogs_list_cities` and `catalogs_list_categories` of the `/v1`
/// contract as decoded JSON pages (`items` plus `pagination`).
abstract interface class CatalogRemoteDataSource {
  Future<DataMap> cities({required String languageCode});

  Future<DataMap> categories({required String languageCode});
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  CatalogRemoteDataSourceImpl(this._client);

  /// The most the contract allows per page; a pilot city has a handful of
  /// categories, so one page holds them.
  static const pageSize = 100;

  static const citiesPath = '/v1/catalogs/cities';
  static const categoriesPath = '/v1/catalogs/categories';

  final ApiClient _client;

  @override
  Future<DataMap> cities({required String languageCode}) =>
      _list(citiesPath, languageCode);

  @override
  Future<DataMap> categories({required String languageCode}) =>
      _list(categoriesPath, languageCode);

  Future<DataMap> _list(String path, String languageCode) async {
    final response = await _client.get<DataMap>(
      path,
      queryParameters: {'page_number': 1, 'limit': pageSize},
      options: ApiOptions(headers: {'Accept-Language': languageCode}),
    );
    return response.data ?? const {};
  }
}
