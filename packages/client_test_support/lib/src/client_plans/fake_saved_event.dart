// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_plans/src/common/plans/data/api/plans_api.dart' as api;

/// One saved event as the fake server returns it (Q-SAVE).
class FakeSavedEvent {
  const FakeSavedEvent({
    required this.eventId,
    required this.title,
    required this.startAt,
    this.endAt,
    this.state = 'published',
    this.locationLabel = 'Panfilov Park',
    this.capacity = 10,
    this.joinedCount = 4,
    this.going = false,
  });

  final String eventId;
  final String title;
  final DateTime startAt;
  final DateTime? endAt;

  /// `published`, `cancelled`, `completed`, `hidden`...
  final String state;
  final String locationLabel;
  final int capacity;
  final int joinedCount;

  /// The viewer has joined this event.
  final bool going;

  api.EventViewerCard toApi() => api.EventViewerCard(
    eventId: eventId,
    type: const api.EventType('public'),
    state: api.EventState(state),
    title: title,
    startAt: startAt.toUtc(),
    endAt: (endAt ?? startAt.add(const Duration(hours: 2))).toUtc(),
    timeGroup: const api.EventTimeGroup('later'),
    cover: null,
    category: const api.CatalogItem(id: 'cat-sport', name: 'Sport'),
    city: const api.CatalogItem(id: 'city-almaty', name: 'Almaty'),
    district: null,
    locationLabel: locationLabel,
    capacity: capacity,
    joinedCount: joinedCount,
    seatsLeft: capacity - joinedCount < 0 ? 0 : capacity - joinedCount,
    isFull: joinedCount >= capacity,
    restrictionLabel: null,
    organizer: const api.EventOrganizer(
      person: api.PersonRef(
        userId: 'organizer-1',
        displayName: 'Aigerim',
        avatar: null,
        isDeleted: false,
      ),
      isCommercial: false,
      eventsCreated: 5,
      eventsAttended: 0,
      attendanceRatePercent: null,
      cancellations90d: 0,
      forceMajeureCancellations90d: 0,
    ),
    viewer: api.EventCardViewer(
      isSaved: true,
      participationStatus: going
          ? const api.ParticipationStatus('going')
          : null,
      waitlistPosition: null,
    ),
  );
}
