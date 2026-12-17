import 'package:equatable/equatable.dart';

/// An event category, also used as a profile interest (contract
/// `CatalogCategory`, BRQ-02 4.7 interests = category ids).
class CatalogCategory extends Equatable {
  const CatalogCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.position,
  });

  /// The catalog id (uuid) the backend accepts in `interest_ids`.
  final String id;

  /// Stable URL segment, for example `volleyball`.
  final String slug;

  /// Localized for the requested language.
  final String name;

  /// Curated order, from 0.
  final int position;

  @override
  List<Object?> get props => [id, slug, name, position];
}
