import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:shared/src/features/catalogs/data/datasources/catalog_remote_data_source.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_category.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_city.dart';
import 'package:shared/src/features/catalogs/domain/repositories/catalog_repository.dart';

/// Reads the catalogs from the backend (`catalogs_list_cities`,
/// `catalogs_list_categories`); names come localized for the requested
/// language through `Accept-Language`.
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._remote);

  final CatalogRemoteDataSource _remote;

  @override
  FutureEither<List<CatalogCity>> cities({required String languageCode}) =>
      _run('cities', () async {
        final json = await _remote.cities(languageCode: languageCode);
        return [
          for (final raw in _items(json))
            if (raw['id'] case final String id)
              if (raw['slug'] case final String slug)
                CatalogCity(
                  id: id,
                  slug: slug,
                  name: raw['name'] as String? ?? slug,
                  isDefault: raw['is_default'] as bool? ?? false,
                ),
        ];
      });

  @override
  FutureEither<List<CatalogCategory>> categories({
    required String languageCode,
  }) => _run('categories', () async {
    final json = await _remote.categories(languageCode: languageCode);
    return [
      for (final (index, raw) in _items(json).indexed)
        if (raw['id'] case final String id)
          if (raw['slug'] case final String slug)
            CatalogCategory(
              id: id,
              slug: slug,
              name: raw['name'] as String? ?? slug,
              position: raw['position'] as int? ?? index,
            ),
    ]..sort((a, b) => a.position.compareTo(b.position));
  });

  static Iterable<DataMap> _items(DataMap json) =>
      (json['items'] as List? ?? const []).whereType<DataMap>();

  FutureEither<T> _run<T>(String operation, Future<T> Function() body) async {
    try {
      return Right(await body());
    } on Exception catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.$operation'));
    }
  }
}
