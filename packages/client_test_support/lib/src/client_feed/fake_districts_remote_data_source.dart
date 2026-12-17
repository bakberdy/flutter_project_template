// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/location/data/api/catalog_districts_api.dart';
import 'package:client_feed/src/common/location/data/datasources/districts_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/catalogs/cities/{city_id}/districts` (BRQ-03 S6): the districts
/// of a city, named in the language the app asks for. Seeded with three
/// districts of Almaty.
class FakeDistrictsRemoteDataSource implements DistrictsRemoteDataSource {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'districts.list';

  /// The districts by city id: `id`, and the names in en, ru and kk.
  final Map<String, List<({String id, String en, String ru, String kk})>>
  districtsByCity = {
    'city-almaty': [
      (id: 'd-medeu', en: 'Medeu', ru: 'Медеу', kk: 'Медеу'),
      (id: 'd-bostandyk', en: 'Bostandyk', ru: 'Бостандык', kk: 'Бостандық'),
      (id: 'd-almaly', en: 'Almaly', ru: 'Алмалы', kk: 'Алмалы'),
    ],
  };

  @override
  Future<CatalogDistrictPageResponse> list({
    required String cityId,
    required String languageCode,
  }) async {
    await FakeCallControl.instance.enter(listOp);
    final districts = districtsByCity[cityId] ?? const [];
    return CatalogDistrictPageResponse.fromJson({
      'items': [
        for (final d in districts)
          {
            'id': d.id,
            'city_id': cityId,
            'slug': d.en.toLowerCase(),
            'name': switch (languageCode) {
              'ru' => d.ru,
              'kk' => d.kk,
              _ => d.en,
            },
            'center': {'lat': 43.2, 'lng': 76.9},
          },
      ],
      'pagination': {
        'page': 1,
        'limit': 100,
        'total_items': districts.length,
        'total_pages': 1,
        'has_next': false,
        'has_previous': false,
      },
    });
  }
}
