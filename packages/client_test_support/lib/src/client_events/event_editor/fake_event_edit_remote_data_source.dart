// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_edit/event_edit_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_edit_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `events_get_event` (the organizer view) and `events_update_event`
/// (BRQ-04 S2, A9, A16, AC6).
///
/// The organizer view is for the organizer only (401 for a guest, 403 for
/// anyone else). An edit is refused for a cancelled or completed event and
/// for one that has started (`EVENT_NOT_EDITABLE` 409), for a capacity below
/// the joined count (`EVENT_CAPACITY_BELOW_PARTICIPANTS` 409) and for a
/// restriction added after people joined (`EVENT_RESTRICTION_AFTER_JOIN`
/// 409). A title or description with [prohibitedTerm] is
/// `EVENT_CONTENT_PROHIBITED` 422 (rule P19); one with [ambiguousTerm] hides
/// the event pending review (`hidden_pending_review`, A16).
class FakeEventEditRemoteDataSource implements EventEditRemoteDataSource {
  FakeEventEditRemoteDataSource(this._events);

  final FakeOrganizerEvents _events;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'event_edit.get';
  static const updateOp = 'event_edit.update';

  /// A clear stop-word match (BRQ-04 S5.2).
  static const prohibitedTerm = 'escort';

  /// An ambiguous stop-word match (BRQ-04 S5.3, A16).
  static const ambiguousTerm = 'partner';

  /// Every update request the server accepted, as JSON.
  final List<Map<String, Object?>> updates = [];

  @override
  Future<EventEditView> get(String eventId) async {
    await FakeCallControl.instance.enter(getOp);
    final event = _events.requireOwn(
      eventId,
      path: '/v1/events/$eventId',
      method: 'GET',
    );
    return EventEditView(
      eventId: event.id,
      type: event.type,
      state: event.state,
      title: event.title,
      description: event.description,
      category: CatalogItem(id: event.categoryId, name: 'Outdoors'),
      languages: event.languages,
      startAt: event.startAt.toIso8601String(),
      endAt: event.endAt.toIso8601String(),
      location: EventLocation(
        address: Address(
          text: event.address,
          point: GeoPoint(lat: event.latitude, lng: event.longitude),
        ),
        city: const CatalogItem(id: 'city-almaty', name: 'Almaty'),
        place: event.placeId == null
            ? null
            : PlaceRef(placeId: event.placeId ?? '', name: event.address),
      ),
      capacity: event.capacity,
      joinedCount: event.roster.length,
      joinPolicy: event.joinPolicy,
      restriction:
          event.restrictionGender == null && event.restrictionAgeMin == null
          ? null
          : Restriction(
              ageMin: event.restrictionAgeMin,
              gender: event.restrictionGender,
              justification: 'comfort_and_trust_in_group',
            ),
      photos: [
        for (final photo in event.photos)
          Photo(
            mediaId: photo.mediaId,
            url: photo.url,
            altText: event.photoAltText,
          ),
      ],
    );
  }

  @override
  Future<EventUpdateResponse> update(
    String eventId,
    EventUpdateRequest body,
  ) async {
    await FakeCallControl.instance.enter(updateOp);
    final path = '/v1/events/$eventId';
    final event = _events.requireOwn(eventId, path: path, method: 'PATCH');
    Never refuse(int status, String code) => throw fakeClientApiError(
      path: path,
      method: 'PATCH',
      statusCode: status,
      errorCode: code,
    );
    if (event.state == 'cancelled' ||
        event.state == 'completed' ||
        event.started) {
      refuse(409, 'EVENT_NOT_EDITABLE');
    }
    final json = body.toJson();
    final capacity = body.capacity;
    // The capacity includes the Organizer (D-4).
    if (capacity != null && capacity - 1 < event.roster.length) {
      refuse(409, 'EVENT_CAPACITY_BELOW_PARTICIPANTS');
    }
    if (json['restriction'] != null &&
        event.restrictionGender == null &&
        event.restrictionAgeMin == null &&
        event.roster.isNotEmpty) {
      refuse(409, 'EVENT_RESTRICTION_AFTER_JOIN');
    }
    final text = '${json['title'] ?? ''} ${json['description'] ?? ''}'
        .toLowerCase();
    if (text.contains(prohibitedTerm)) refuse(422, 'EVENT_CONTENT_PROHIBITED');

    final scheduleChanged =
        (body.startAt != null &&
            DateTime.parse(body.startAt ?? '') != event.startAt) ||
        (body.endAt != null &&
            DateTime.parse(body.endAt ?? '') != event.endAt) ||
        (body.location?.address != null &&
            body.location?.address?.text != event.address);
    final title = json['title'];
    if (title is String) event.title = title;
    final description = json['description'];
    if (description is String) event.description = description;
    if (capacity != null) event.capacity = capacity;
    final policy = body.joinPolicy;
    if (policy != null) event.joinPolicy = policy;
    final start = body.startAt;
    if (start != null) event.startAt = DateTime.parse(start);
    final end = body.endAt;
    if (end != null) event.endAt = DateTime.parse(end);
    final address = body.location?.address;
    if (address != null) event.address = address.text;
    updates.add(json);

    final hidden = text.contains(ambiguousTerm);
    if (hidden) event.state = 'hidden';
    return EventUpdateResponse(
      outcome: hidden ? 'hidden_pending_review' : 'saved',
      participantsNotified: scheduleChanged && event.roster.isNotEmpty,
    );
  }
}
