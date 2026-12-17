// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/common/popular_places/data/api/popular_places_api.dart';
import 'package:client_feed/src/common/popular_places/data/datasources/popular_places_remote_data_source.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/places` ordered by popularity (BRQ-03 A12, BRQ-04 S7): the place
/// catalog of a city. Seeded empty; a test calls [seed].
class FakePopularPlacesRemoteDataSource
    implements PopularPlacesRemoteDataSource {
  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'places.list';

  List<({String id, String name, String? kind, String? street})> _places =
      const [];

  Map<String, int> _upcomingEvents = const {};

  /// Sets the number of upcoming events per place id; a place not named has
  /// none counted.
  // ignore: use_setters_to_change_properties
  void seedUpcomingEvents(Map<String, int> counts) => _upcomingEvents = counts;

  /// The city id of every request, in order.
  final List<String?> cityRequests = [];

  /// Replaces the places the server holds (most popular first).
  // A method reads better than a setter at a call site that seeds.
  // ignore: use_setters_to_change_properties
  void seed(
    List<({String id, String name, String? kind, String? street})> places,
  ) => _places = places;

  @override
  Future<PlaceCardPageResponse> listPlaces({
    required int limit,
    String? cityId,
  }) async {
    cityRequests.add(cityId);
    await FakeCallControl.instance.enter(listOp);
    return PlaceCardPageResponse.fromJson({
      'items': [
        for (final place in _places.take(limit))
          {
            'place_id': place.id,
            'name': place.name,
            'kind_label': ?place.kind,
            if (_upcomingEvents.containsKey(place.id))
              'upcoming_events_count': _upcomingEvents[place.id],
            if (place.street != null) 'address': {'text': place.street},
          },
      ],
    });
  }
}
