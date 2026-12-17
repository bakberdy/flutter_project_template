import 'package:equatable/equatable.dart';

/// A city where the app runs (contract `CatalogCity`); the pilot has only
/// Almaty (BRQ-03 4.3, BRQ-14 A8).
class CatalogCity extends Equatable {
  const CatalogCity({
    required this.id,
    required this.slug,
    required this.name,
    required this.isDefault,
  });

  /// The catalog id (uuid) the backend accepts as `city_id`.
  final String id;

  /// Stable URL segment, for example `almaty`.
  final String slug;

  /// Localized for the requested language.
  final String name;

  /// The default city of guests and new users (Almaty).
  final bool isDefault;

  @override
  List<Object?> get props => [id, slug, name, isDefault];
}
