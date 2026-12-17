// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_organizer/data/api/event_requests/event_requests_api.dart';
import 'package:client_events/src/features/event_organizer/data/datasources/event_roster_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The roster, release and waitlist endpoints of an own event (BRQ-05 S3,
/// S4, R2, R4, R5, R8): the organizer only (401 for a guest, 403 for
/// anyone else). Release is allowed from start − 2 h until the start
/// (`RELEASE_NOT_YET_ALLOWED` 409 before, `EVENT_ALREADY_STARTED` after):
/// the unconfirmed leave the roster and take the waitlist in order, and the
/// seats they free go to the waitlist head. Promotion needs a free seat
/// (`EVENT_FULL` 409) and an event that has not started
/// (`EVENT_ALREADY_STARTED` 409).
class FakeEventRosterRemoteDataSource implements EventRosterRemoteDataSource {
  FakeEventRosterRemoteDataSource(this._events);

  final FakeOrganizerEvents _events;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const rosterOp = 'event_roster.roster';
  static const releaseOp = 'event_roster.release';
  static const waitlistOp = 'event_roster.waitlist';
  static const promoteOp = 'event_roster.promote';

  static String _path(String eventId, String tail) =>
      '/v1/events/$eventId/$tail';

  @override
  Future<RosterPage> roster(String eventId) async {
    await FakeCallControl.instance.enter(rosterOp);
    final event = _events.requireOwn(
      eventId,
      path: _path(eventId, 'participants'),
      method: 'GET',
    );
    return RosterPage(
      items: [
        for (final person in event.roster)
          RosterItem(
            participationId: person.id,
            person: PersonRef(
              userId: 'user-of-${person.id}',
              displayName: person.name,
              avatar: person.avatarUrl == null
                  ? null
                  : MediaImage(url: person.avatarUrl ?? ''),
            ),
            confirmationStatus: person.confirmation,
          ),
      ],
    );
  }

  @override
  Future<ReleaseResult> release(String eventId) async {
    await FakeCallControl.instance.enter(releaseOp);
    final path = _path(eventId, 'release-unconfirmed');
    final event = _events.requireOwn(eventId, path: path, method: 'POST');
    final now = DateTime.now().toUtc();
    if (event.started) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_ALREADY_STARTED',
      );
    }
    if (now.isBefore(event.startAt.subtract(const Duration(hours: 2)))) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'RELEASE_NOT_YET_ALLOWED',
      );
    }
    final released = event.roster
        .where((person) => person.confirmation != 'confirmed')
        .toList();
    event.roster.removeWhere((person) => person.confirmation != 'confirmed');
    event.waitlist.addAll(released);
    var promoted = 0;
    while (!event.full && event.waitlist.isNotEmpty) {
      event.roster.add(event.waitlist.removeAt(0));
      promoted += 1;
    }
    return ReleaseResult(
      releasedCount: released.length,
      promotedCount: promoted,
    );
  }

  @override
  Future<WaitlistPage> waitlist(String eventId) async {
    await FakeCallControl.instance.enter(waitlistOp);
    final event = _events.requireOwn(
      eventId,
      path: _path(eventId, 'waitlist'),
      method: 'GET',
    );
    return WaitlistPage(
      items: [
        for (final (index, person) in event.waitlist.indexed)
          WaitlistItem(
            waitlistEntryId: person.id,
            position: index + 1,
            person: PersonRef(
              userId: 'user-of-${person.id}',
              displayName: person.name,
              avatar: person.avatarUrl == null
                  ? null
                  : MediaImage(url: person.avatarUrl ?? ''),
            ),
          ),
      ],
    );
  }

  @override
  Future<Promotion> promote(String eventId, String entryId) async {
    await FakeCallControl.instance.enter(promoteOp);
    final path = _path(eventId, 'waitlist/$entryId/promote');
    final event = _events.requireOwn(eventId, path: path, method: 'POST');
    if (event.started) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_ALREADY_STARTED',
      );
    }
    if (event.full) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_FULL',
      );
    }
    final index = event.waitlist.indexWhere((person) => person.id == entryId);
    if (index < 0) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 404,
        errorCode: 'WAITLIST_ENTRY_NOT_FOUND',
      );
    }
    final person = event.waitlist.removeAt(index);
    event.roster.add(person);
    return Promotion(
      participationId: person.id,
      person: PersonRef(
        userId: 'user-of-${person.id}',
        displayName: person.name,
      ),
    );
  }
}
