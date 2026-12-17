import 'package:core/core.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

/// The catalogs of cities and categories, read by the registration, the
/// profile, the feed and the event form from the backend catalogs module.
/// The public client serves guests and signed-in users alike.
@module
abstract class CatalogModule {
  @lazySingleton
  CatalogRepository catalogRepository(
    @Named('publicApiClient') ApiClient client,
  ) => CatalogRepositoryImpl(CatalogRemoteDataSourceImpl(client));
}
