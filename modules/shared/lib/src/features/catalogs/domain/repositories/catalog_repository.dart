import 'package:core/core.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_category.dart';
import 'package:shared/src/features/catalogs/domain/entities/catalog_city.dart';

/// The read-only catalogs of cities and categories (contract
/// `catalogs_list_cities`, `catalogs_list_categories`), shared by the
/// registration (BRQ-01 S5.4) and the feed.
abstract interface class CatalogRepository {
  /// The active cities, names in [languageCode] (`ru`, `kk` or `en`).
  FutureEither<List<CatalogCity>> cities({required String languageCode});

  /// The active categories in their curated order, names in
  /// [languageCode]; may be empty.
  FutureEither<List<CatalogCategory>> categories({
    required String languageCode,
  });
}
