import 'package:core/core.dart';

/// `CATALOG_ITEM_INVALID`: the city or an interest is not in the catalog.
final class CatalogItemInvalidFailure extends Failure {
  const CatalogItemInvalidFailure({required super.source, super.details});
}
