// The contract of the data source lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_feed/src/features/feed/data/api/feed_api.dart';
import 'package:client_feed/src/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:client_test_support/src/client_feed/fake_feed_event.dart';
import 'package:client_test_support/src/client_feed/fake_feed_mode_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:clock/clock.dart';

/// The request a feed or search call carried, for a test that checks what
/// the client sent (a guest's device choices, a signed-in user's none).
typedef FakeFeedRequest = ({
  int page,
  String? text,
  String? cityId,
  String? mode,
  List<String> rankingInterestIds,
  List<String> categoryIds,
  String? dateFrom,
  String? dateTo,
  List<String> languages,
  bool? hasFreeSeats,
  String? districtId,
  double? nearLat,
  double? nearLng,
});

/// `GET /v1/events/feed` and `GET /v1/events/search` (BRQ-03 S1, S4), playing
/// the server's rules:
///
/// - only Published, public events of the asked city appear (R1, R2); a
///   guest's request names the city, a signed-in user's request names none
///   and the server uses the profile city (Almaty);
/// - filters: categories, event languages, "has free seats" (no full
///   events, AC5) and dates (Almaty days);
/// - order: by start time in the non-personalized mode (R6: the guest's
///   `mode`, the signed-in user's stored mode); otherwise events of the
///   interests first (the guest's `ranking_interest_ids`, the user's
///   [userInterestIds]), then by start time;
/// - pages of 20 with `has_next`;
/// - a guest's cards have no `viewer`; a signed-in user's cards carry the
///   participation status, the waitlist position and the saved flag.
///
/// Seeded empty; a test calls [seed] or [seedMany].
class FakeFeedRemoteDataSource implements FeedRemoteDataSource {
  FakeFeedRemoteDataSource(this._session, this._modes);

  final ClientViewerSession _session;
  final FakeFeedModeRemoteDataSource _modes;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'feed.list';
  static const searchOp = 'feed.search';

  /// The size of a page (BRQ-03 S1).
  static const pageSize = 20;

  /// The city a signed-in user's profile has.
  static const profileCityId = 'city-almaty';

  List<FakeFeedEvent> _events = const [];

  /// The interests of the signed-in user's profile.
  List<String> userInterestIds = const [];

  /// Every feed request, in order.
  final List<FakeFeedRequest> listRequests = [];

  /// Every search request, in order.
  final List<FakeFeedRequest> searchRequests = [];

  /// The events the server holds now.
  List<FakeFeedEvent> get events => List.unmodifiable(_events);

  /// Replaces the events the server holds.
  // A method reads better than a setter at a call site that seeds.
  // ignore: use_setters_to_change_properties
  void seed(List<FakeFeedEvent> events) => _events = events;

  /// Seeds [count] published Almaty events one hour apart, titled
  /// `'<titlePrefix> <n>'`.
  void seedMany(int count, {String titlePrefix = 'Event'}) {
    final start = clock.now().toUtc().add(const Duration(days: 3));
    _events = [
      for (var i = 1; i <= count; i++)
        FakeFeedEvent(
          id: 'event-$i',
          title: '$titlePrefix $i',
          startAt: start.add(Duration(hours: i)),
        ),
    ];
  }

  /// Saves or removes the event for the signed-in viewer; false when the
  /// server holds no such event.
  bool setSaved(String eventId, {required bool saved}) {
    final index = _events.indexWhere((event) => event.id == eventId);
    if (index < 0) return false;
    _events = List.of(_events)
      ..[index] = _events[index].copyWith(
        viewerSaved: saved,
      );
    return true;
  }

  /// Whether the signed-in viewer saved [eventId].
  bool isSaved(String eventId) =>
      _events.any((event) => event.id == eventId && event.viewerSaved);

  bool get _signedIn => _session.viewer.isSignedIn;

  String get _effectiveMode => _modes.mode;

  /// The events a feed or search call matches, before paging and ordering
  /// for the mode. Used by the count too.
  List<FakeFeedEvent> matching({
    String? cityId,
    String? text,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  }) {
    final city = _signedIn ? profileCityId : (cityId ?? profileCityId);
    // A signed-in user may also filter by a city (the filters sheet).
    final wantedCity = cityId ?? city;
    final needle = text?.trim().toLowerCase();
    return [
      for (final event in _events)
        if (event.state == 'published' &&
            event.isPublic &&
            event.cityId == wantedCity &&
            (categoryIds == null ||
                categoryIds.isEmpty ||
                categoryIds.contains(event.categoryId)) &&
            (languages == null ||
                languages.isEmpty ||
                languages.any(event.languages.contains)) &&
            (hasFreeSeats != true ||
                (!event.isFull && event.joinedCount + 1 < event.capacity)) &&
            (dateFrom == null || _almatyDate(event).compareTo(dateFrom) >= 0) &&
            (dateTo == null || _almatyDate(event).compareTo(dateTo) <= 0) &&
            (needle == null ||
                needle.isEmpty ||
                event.title.toLowerCase().contains(needle) ||
                event.description.toLowerCase().contains(needle)))
          event,
    ];
  }

  static String _almatyDate(FakeFeedEvent event) {
    final t = event.startAt.toUtc().add(const Duration(hours: 5));
    return '${t.year.toString().padLeft(4, '0')}-'
        '${t.month.toString().padLeft(2, '0')}-'
        '${t.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<EventFeedResponse> listFeed({
    required int page,
    required int limit,
    String? cityId,
    String? mode,
    List<String>? rankingInterestIds,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
    String? districtId,
    double? nearLat,
    double? nearLng,
  }) async {
    listRequests.add((
      page: page,
      text: null,
      cityId: cityId,
      mode: mode,
      rankingInterestIds: rankingInterestIds ?? const [],
      categoryIds: categoryIds ?? const [],
      dateFrom: dateFrom,
      dateTo: dateTo,
      languages: languages ?? const [],
      hasFreeSeats: hasFreeSeats,
      districtId: districtId,
      nearLat: nearLat,
      nearLng: nearLng,
    ));
    await FakeCallControl.instance.enter(listOp);
    final matches = matching(
      cityId: cityId,
      categoryIds: categoryIds,
      dateFrom: dateFrom,
      dateTo: dateTo,
      languages: languages,
      hasFreeSeats: hasFreeSeats,
    );
    final nonPersonalized =
        (_signedIn ? _effectiveMode : mode) == 'non_personalized';
    final interests = _signedIn
        ? userInterestIds
        : (rankingInterestIds ?? const <String>[]);
    final ordered = [...matches]
      ..sort((a, b) {
        if (!nonPersonalized) {
          final byInterest = (interests.contains(b.categoryId) ? 1 : 0)
              .compareTo(interests.contains(a.categoryId) ? 1 : 0);
          if (byInterest != 0) return byInterest;
        }
        return a.startAt.compareTo(b.startAt);
      });
    return _page(ordered, page);
  }

  @override
  Future<EventFeedResponse> searchEvents({
    required String text,
    required int page,
    required int limit,
    String? cityId,
    List<String>? categoryIds,
    String? dateFrom,
    String? dateTo,
    List<String>? languages,
    bool? hasFreeSeats,
  }) async {
    searchRequests.add((
      page: page,
      text: text,
      cityId: cityId,
      mode: null,
      rankingInterestIds: const [],
      categoryIds: categoryIds ?? const [],
      dateFrom: dateFrom,
      dateTo: dateTo,
      languages: languages ?? const [],
      hasFreeSeats: hasFreeSeats,
      districtId: null,
      nearLat: null,
      nearLng: null,
    ));
    await FakeCallControl.instance.enter(searchOp);
    final matches = matching(
      cityId: cityId,
      text: text,
      categoryIds: categoryIds,
      dateFrom: dateFrom,
      dateTo: dateTo,
      languages: languages,
      hasFreeSeats: hasFreeSeats,
    );
    return _page(matches, page);
  }

  EventFeedResponse _page(List<FakeFeedEvent> ordered, int page) {
    final from = (page - 1) * pageSize;
    final slice = from >= ordered.length
        ? const <FakeFeedEvent>[]
        : ordered.sublist(
            from,
            from + pageSize > ordered.length ? ordered.length : from + pageSize,
          );
    return EventFeedResponse.fromJson({
      'items': [for (final event in slice) _card(event)],
      'pagination': {
        'page': page,
        'has_next': from + pageSize < ordered.length,
      },
    });
  }

  Map<String, Object?> _card(FakeFeedEvent event) => {
    'event_id': event.id,
    'state': event.state,
    'title': event.title,
    'start_at': event.startAt.toUtc().toIso8601String(),
    'time_group': event.timeGroup,
    'category': {'id': event.categoryId, 'name': event.categoryName},
    'city': {'id': event.cityId, 'name': event.cityName},
    if (event.districtName != null)
      'district': {'id': 'd-${event.id}', 'name': event.districtName},
    'location_label': ?event.locationLabel,
    'capacity': event.capacity,
    'joined_count': event.joinedCount,
    'seats_left': event.capacity - event.joinedCount - 1,
    'is_full': event.isFull,
    'restriction_label': ?event.restrictionLabel,
    'organizer': {
      'person': {
        'user_id': event.organizerId,
        'display_name': event.organizerName,
      },
      'is_commercial': event.organizerCommercial,
      'events_created': event.organizerEventsCreated,
      'attendance_rate_percent': ?event.organizerAttendancePercent,
    },
    // A guest's card has no viewer state (BRQ-03 S1.4).
    if (_signedIn)
      'viewer': {
        'is_saved': event.viewerSaved,
        'participation_status': ?event.viewerParticipation,
        'waitlist_position': ?event.viewerWaitlistPosition,
      },
  };
}
