import 'package:core/core.dart';

/// `CATALOG_ITEM_INVALID`: a chosen interest or city is no longer in the
/// catalog; the editor offers the reloaded catalog.
final class CatalogItemInvalidFailure extends Failure {
  const CatalogItemInvalidFailure({required super.source, super.details});
}
