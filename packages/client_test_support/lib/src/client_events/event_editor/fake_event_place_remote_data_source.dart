// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_places/event_places_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_place_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// A place of the curated catalog the picker lists (BRQ-04 S7, R13, R14).
class FakeCatalogPlace {
  FakeCatalogPlace({
    required this.id,
    required this.name,
    required this.isNature,
    required this.address,
    this.district,
    this.kindLabel,
    this.categoryIds = const [],
    this.opens,
    this.closes,
    this.closedForSeason = false,
    this.passRequired = false,
    this.description,
    this.latitude = 43.2,
    this.longitude = 77,
  });

  final String id;
  final String name;
  final bool isNature;
  final String address;
  final String? district;
  final String? kindLabel;
  final List<String> categoryIds;

  /// Opening hours of a venue every day, `HH:MM`.
  final String? opens;
  final String? closes;

  /// A nature place closed for the season (BRQ-04 A19).
  final bool closedForSeason;
  final bool passRequired;
  final String? description;
  final double latitude;
  final double longitude;
}

/// A result of the address search.
typedef FakeAddressResult = ({
  String label,
  String text,
  double latitude,
  double longitude,
});

/// The places and the address search of the Event Location picker (BRQ-04
/// S7, A19, A21): the catalog is public (no 401), searched by name and
/// filtered by category; with an event time the place says whether it is
/// open then (`availability` `open`, `closed`, `closed_for_season`) against
/// its daily hours in Almaty time (UTC+5). The address search needs a
/// signed-in user (the geo endpoint takes a bearer).
class FakeEventPlaceRemoteDataSource implements EventPlaceRemoteDataSource {
  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listPlacesOp = 'event_places.list';
  static const getPlaceOp = 'event_places.get';
  static const listPlaceEventsOp = 'event_places.list_events';
  static const searchAddressesOp = 'event_places.search_addresses';

  /// The catalog, in popularity order.
  final List<FakeCatalogPlace> places = [
    FakeCatalogPlace(
      id: 'place-kz',
      name: 'Kok-Zhailau',
      isNature: true,
      kindLabel: 'Mountain',
      district: 'Medeu',
      address: 'Almaty, Kok-Zhailau',
      categoryIds: ['cat-outdoors'],
      passRequired: true,
      description: 'A plateau above the city.',
    ),
    FakeCatalogPlace(
      id: 'place-tea',
      name: 'Tea House',
      isNature: false,
      kindLabel: 'Cafe',
      address: 'Abay Avenue 10, Almaty',
      categoryIds: ['cat-food', 'cat-board-games'],
      opens: '10:00',
      closes: '22:00',
      description: 'A quiet tea house with board games.',
      latitude: 43.24,
      longitude: 76.94,
    ),
  ];

  /// What the address search finds.
  final List<FakeAddressResult> addresses = [
    (
      label: 'Abay Avenue 10',
      text: 'Abay Avenue 10, Almaty',
      latitude: 43.24,
      longitude: 76.94,
    ),
    (
      label: 'Dostyk Avenue 5',
      text: 'Dostyk Avenue 5, Almaty',
      latitude: 43.23,
      longitude: 76.95,
    ),
  ];

  /// The upcoming events at each place by its id, nearest start first; a
  /// place has none until a test adds them.
  final Map<String, List<PlaceEventCardResponse>> eventsAtPlace = {};

  static const _almatyOffset = Duration(hours: 5);

  String? _availability(FakeCatalogPlace place, String? startAt) {
    if (startAt == null) return null;
    if (place.closedForSeason) return 'closed_for_season';
    final opens = place.opens;
    final closes = place.closes;
    if (opens == null || closes == null) return 'open';
    final local = DateTime.parse(startAt).toUtc().add(_almatyOffset);
    final minutes = local.hour * 60 + local.minute;
    int at(String value) {
      final parts = value.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    return minutes >= at(opens) && minutes < at(closes) ? 'open' : 'closed';
  }

  DayHours? _hours(FakeCatalogPlace place) {
    final opens = place.opens;
    final closes = place.closes;
    if (opens == null || closes == null) return null;
    return DayHours(
      isClosed: false,
      intervals: [TimeInterval(opens: opens, closes: closes)],
    );
  }

  AccessRule? _access(FakeCatalogPlace place) => place.isNature
      ? AccessRule(
          seasonText: 'May to October',
          entryText: 'Free entry',
          passRequired: place.passRequired,
        )
      : null;

  Address _address(FakeCatalogPlace place) => Address(
    text: place.address,
    point: GeoPoint(lat: place.latitude, lng: place.longitude),
  );

  @override
  Future<PlaceCardPage> listPlaces({
    String? query,
    String? categoryId,
    String? startAt,
    String? endAt,
  }) async {
    await FakeCallControl.instance.enter(listPlacesOp);
    final needle = (query ?? '').trim().toLowerCase();
    return PlaceCardPage(
      items: [
        for (final place in places)
          if ((needle.isEmpty || place.name.toLowerCase().contains(needle)) &&
              (categoryId == null || place.categoryIds.contains(categoryId)))
            PlaceCard(
              placeId: place.id,
              name: place.name,
              kind: place.isNature ? 'nature' : 'venue',
              kindLabel: place.kindLabel,
              district: place.district == null
                  ? null
                  : CatalogItem(
                      id: 'd-${place.id}',
                      name: place.district ?? '',
                    ),
              address: _address(place),
              shortDescription: place.description,
              hoursOnDate: _hours(place),
              access: _access(place),
              availability: _availability(place, startAt),
              checkedAt: '2026-11-12',
              upcomingEventsCount: 3,
            ),
      ],
    );
  }

  @override
  Future<PlaceDetail> getPlace(
    String placeId, {
    String? startAt,
    String? endAt,
  }) async {
    await FakeCallControl.instance.enter(getPlaceOp);
    final place = places.where((place) => place.id == placeId).firstOrNull;
    if (place == null) {
      throw fakeClientApiError(
        path: '/v1/places/$placeId',
        statusCode: 404,
        errorCode: 'PLACE_NOT_FOUND',
      );
    }
    final opens = place.opens;
    final closes = place.closes;
    final week = opens == null || closes == null
        ? null
        : [TimeInterval(opens: opens, closes: closes)];
    return PlaceDetail(
      placeId: place.id,
      name: place.name,
      kind: place.isNature ? 'nature' : 'venue',
      kindLabel: place.kindLabel,
      district: place.district == null
          ? null
          : CatalogItem(id: 'd-${place.id}', name: place.district ?? ''),
      address: _address(place),
      shortDescription: place.description,
      hoursOnDate: _hours(place),
      access: _access(place),
      availability: _availability(place, startAt),
      checkedAt: '2026-11-12',
      upcomingEventsCount: 3,
      description: place.description,
      weeklyHours: week == null
          ? null
          : WeeklyHours(
              monday: week,
              tuesday: week,
              wednesday: week,
              thursday: week,
              friday: week,
              saturday: week,
              sunday: week,
            ),
      howToGet: 'Take bus 12.',
      tips: 'Bring water.',
    );
  }

  @override
  Future<EventViewerCardPage> listPlaceEvents(
    String placeId, {
    required int page,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(listPlaceEventsOp);
    final events = eventsAtPlace[placeId] ?? const [];
    final start = (page - 1) * limit;
    return EventViewerCardPage(
      items: events.skip(start).take(limit).toList(),
      pagination: PaginationMeta(
        page: page,
        hasNext: start + limit < events.length,
        totalItems: events.length,
      ),
    );
  }

  @override
  Future<GeoAddressPage> searchAddresses(String query) async {
    await FakeCallControl.instance.enter(searchAddressesOp);
    final needle = query.trim().toLowerCase();
    return GeoAddressPage(
      items: [
        for (final result in addresses)
          if (result.text.toLowerCase().contains(needle))
            GeoAddressResult(
              label: result.label,
              address: Address(
                text: result.text,
                point: GeoPoint(lat: result.latitude, lng: result.longitude),
              ),
            ),
      ],
    );
  }
}
