// Test fakes implement contracts that live in another package's src/.

import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:shared/shared.dart';

/// The names of one catalog entry in the three interface languages.
typedef FakeCatalogNames = ({String en, String ru, String kk});

/// The seeded city and category catalogs (`/v1/catalogs/cities`,
/// `/v1/catalogs/categories`), localized by the language the app asks for.
///
/// Seeded: three cities (Almaty is the default) and eight categories, with
/// names in ru, kk and en. A test adds more with [seededCities] and
/// [seededCategories].
class FakeCatalogRemoteDataSource implements CatalogRemoteDataSource {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const citiesOp = 'catalog.cities';
  static const categoriesOp = 'catalog.categories';

  /// The cities in order: `id`, `slug`, names, whether it is the default.
  final List<({String id, String slug, FakeCatalogNames names, bool isDefault})>
  seededCities = [
    (
      id: 'city-almaty',
      slug: 'almaty',
      names: (en: 'Almaty', ru: 'Алматы', kk: 'Алматы'),
      isDefault: true,
    ),
    (
      id: 'city-astana',
      slug: 'astana',
      names: (en: 'Astana', ru: 'Астана', kk: 'Астана'),
      isDefault: false,
    ),
    (
      id: 'city-shymkent',
      slug: 'shymkent',
      names: (en: 'Shymkent', ru: 'Шымкент', kk: 'Шымкент'),
      isDefault: false,
    ),
  ];

  /// The categories in order: `id`, `slug`, names.
  final List<({String id, String slug, FakeCatalogNames names})>
  seededCategories = [
    (
      id: 'cat-sport',
      slug: 'sport',
      names: (en: 'Sport', ru: 'Спорт', kk: 'Спорт'),
    ),
    (
      id: 'cat-music',
      slug: 'music',
      names: (en: 'Music', ru: 'Музыка', kk: 'Музыка'),
    ),
    (
      id: 'cat-board-games',
      slug: 'board-games',
      names: (en: 'Board games', ru: 'Настольные игры', kk: 'Үстел ойындары'),
    ),
    (
      id: 'cat-outdoors',
      slug: 'outdoors',
      names: (en: 'Outdoors', ru: 'Активный отдых', kk: 'Табиғатта демалу'),
    ),
    (
      id: 'cat-art',
      slug: 'art',
      names: (en: 'Art and crafts', ru: 'Искусство и ремёсла', kk: 'Өнер'),
    ),
    (
      id: 'cat-food',
      slug: 'food',
      names: (
        en: 'Food and drinks',
        ru: 'Еда и напитки',
        kk: 'Тамақ пен сусын',
      ),
    ),
    (
      id: 'cat-languages',
      slug: 'languages',
      names: (en: 'Languages', ru: 'Языки', kk: 'Тілдер'),
    ),
    (
      id: 'cat-tech',
      slug: 'tech',
      names: (en: 'Technology', ru: 'Технологии', kk: 'Технологиялар'),
    ),
  ];

  String _name(FakeCatalogNames names, String languageCode) =>
      switch (languageCode) {
        'ru' => names.ru,
        'kk' => names.kk,
        _ => names.en,
      };

  @override
  Future<DataMap> cities({required String languageCode}) async {
    await FakeCallControl.instance.enter(citiesOp);
    return {
      'items': [
        for (final city in seededCities)
          {
            'id': city.id,
            'slug': city.slug,
            'name': _name(city.names, languageCode),
            'is_default': city.isDefault,
          },
      ],
    };
  }

  @override
  Future<DataMap> categories({required String languageCode}) async {
    await FakeCallControl.instance.enter(categoriesOp);
    return {
      'items': [
        for (final (index, category) in seededCategories.indexed)
          {
            'id': category.id,
            'slug': category.slug,
            'name': _name(category.names, languageCode),
            'position': index,
          },
      ],
    };
  }
}
