// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_page/data/api/event_page_api.dart';
import 'package:client_events/src/features/event_page/data/datasources/event_page_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `GET /v1/events/{event_id}` (BRQ-03 A8, BRQ-04 S4, BRQ-05 S6, R11, R12,
/// BRQ-07 A2, BRQ-11 R6) played from the [FakeEventWorld]:
///
/// - an unknown event, an event the Organizer blocked the viewer from, and a
///   Draft, Under review or Hidden event seen by anyone but its Organizer
///   are `EVENT_NOT_FOUND` 404 (the answer never says which);
/// - a guest gets the `guest` view without `viewer`, a signed-in non-member
///   the `public` (Public Event) or `restricted` (Private Event) view with
///   `viewer`, a participant the `member` view and the Organizer the
///   `organizer` view without `viewer`;
/// - the exact Event Location and Meeting Point of a Private Event go only to
///   its members and Organizer (BRQ-05 R12, AC14).
class FakeEventPageRemoteDataSource implements EventPageRemoteDataSource {
  FakeEventPageRemoteDataSource(this._world);

  final FakeEventWorld _world;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getEventOp = 'event_page.get_event';

  @override
  Future<EventDetailResponse> getEvent(String eventId) async {
    await FakeCallControl.instance.enter(getEventOp);
    final viewer = _world.viewer;
    final event = _world.event(eventId);
    final isOrganizer =
        viewer.isSignedIn && event?.relation == FakeEventRelation.organizer;
    if (event == null ||
        (viewer.isSignedIn && event.blockedByOrganizer) ||
        (!isOrganizer &&
            const {'draft', 'under_review', 'hidden'}.contains(event.state))) {
      throw fakeClientApiError(
        path: '/v1/events/$eventId',
        statusCode: 404,
        errorCode: 'EVENT_NOT_FOUND',
      );
    }
    return EventDetailResponse.fromJson(_json(event, _world));
  }
}

Map<String, Object?> _json(FakeEvent event, FakeEventWorld world) {
  final viewer = world.viewer;
  final now = world.now();
  final signedIn = viewer.isSignedIn;
  final relation = signedIn ? event.relation : FakeEventRelation.none;
  final isOrganizer = relation == FakeEventRelation.organizer;
  final isMember = isOrganizer || relation == FakeEventRelation.going;
  final audience = !signedIn
      ? 'guest'
      : isOrganizer
      ? 'organizer'
      : isMember
      ? 'member'
      : event.isPrivate
      ? 'restricted'
      : 'public';
  final showAddress = !event.isPrivate || isMember;
  final participants = event.joinedCount + 1;
  return {
    'event_id': event.eventId,
    'audience': audience,
    'type': event.type,
    'state': event.state,
    'title': event.title,
    'description': event.description,
    'category': {'id': 'c-1', 'name': 'Hiking'},
    'languages': ['ru', 'kk'],
    'start_at': event.startAt.toUtc().toIso8601String(),
    'end_at': event.endAt.toUtc().toIso8601String(),
    if (showAddress)
      'location': {
        'address': {
          'text': event.locationAddress,
          'point': {'lat': 43.19, 'lng': 77.05},
        },
        'city': {'id': 'ci-1', 'name': 'Almaty'},
        'district': {'id': 'd-1', 'name': 'Medeu'},
        'place': event.hasPlace
            ? {'name': 'Medeu rink', 'kind_label': 'Venue · sports'}
            : null,
      },
    if (showAddress)
      'meeting_point': {
        'address': {
          'text': event.meetingAddress,
          'point': {'lat': 43.15, 'lng': 77.06},
        },
        'note': 'at the main gate',
      },
    'capacity': event.capacity,
    'joined_count': event.joinedCount,
    'seats_left': (event.capacity - participants).clamp(0, event.capacity),
    'is_full': event.isFull,
    'join_policy': event.joinPolicy,
    if (event.restrictionLabel != null)
      'restriction': {
        'label': event.restrictionLabel,
        'justification_text': 'Sport',
      },
    'attributes': {
      'skill_level': 'beginner',
      'equipment': 'Trekking shoes',
      'cost_outside': null,
    },
    'photos': <Object?>[],
    'organizer': {
      'person': {
        'user_id': 'u-9',
        'display_name': event.organizerName,
        'avatar': null,
        'is_deleted': false,
      },
      'is_commercial': false,
      'events_created': 6,
      'events_attended': 11,
      'attendance_rate_percent': 80,
      'cancellations_90d': 0,
      'force_majeure_cancellations_90d': 0,
    },
    if (isOrganizer) 'available_actions': _authorActions(event, now),
    if (event.returnReason != null) 'return_reason': event.returnReason,
    'cancellation': event.state == 'cancelled'
        ? {
            'cancelled_at': now.toUtc().toIso8601String(),
            'reason_label': event.cancelReasonLabel,
          }
        : null,
    if (signedIn && !isOrganizer)
      'viewer': {
        'is_saved': event.isSaved,
        'participation_status': switch (relation) {
          FakeEventRelation.going => 'going',
          FakeEventRelation.pending => 'pending',
          _ => null,
        },
        'waitlist_position': relation == FakeEventRelation.waitlisted
            ? event.waitlistPosition
            : null,
        'join_availability': joinAvailability(event, now),
      },
  };
}

/// The `join_availability` the server computes for a signed-in non-organizer
/// (so the page's button and the join cannot disagree).
String joinAvailability(FakeEvent event, DateTime now) {
  if (event.relation != FakeEventRelation.none) return 'member';
  if (event.state != 'published' || event.startedAt(now)) return 'unavailable';
  if (event.isPrivate && !event.hasJoinRight) return 'unavailable';
  if (!event.viewerMeetsRestriction) return 'restriction_not_met';
  if (event.joinPolicy == 'approval' || event.reliabilityRestriction != null) {
    return 'request';
  }
  return event.isFull ? 'join_waitlist' : 'join';
}

List<String> _authorActions(FakeEvent event, DateTime now) =>
    switch (event.state) {
      'published' => [
        'edit',
        'duplicate',
        if (event.isPrivate && !event.startedAt(now)) 'invite_link',
        'cancel',
      ],
      'under_review' => ['edit', 'duplicate', 'cancel'],
      'hidden' => ['edit', 'duplicate'],
      'completed' || 'cancelled' => ['duplicate'],
      _ => const [],
    };
