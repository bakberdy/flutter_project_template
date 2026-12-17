// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_publish/event_publish_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_publish_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `events_create_event` (BRQ-04 S1.4-S1.5, S4, S5, R1, A12, A24, AC1, AC9,
/// AC11): a guest gets 401; an account under an organizing restriction
/// (suspended or banned) gets `ORGANIZING_RESTRICTED` 403 with the reason and
/// the appeal case it holds; a title or description with [prohibitedTerm] is
/// `EVENT_CONTENT_PROHIBITED` 422 (rule P19). A Private Event is Published;
/// a Public Event is Under review during the pilot ([pilot], the default),
/// Published after it. The same `client_draft_id` answers with the same
/// event (a retry never duplicates).
class FakeEventPublishRemoteDataSource implements EventPublishRemoteDataSource {
  FakeEventPublishRemoteDataSource(this._session, this._events);

  final ClientViewerSession _session;
  final FakeOrganizerEvents _events;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const createOp = 'event_publish.create';

  /// A clear stop-word match (BRQ-04 S5.2).
  static const prohibitedTerm = 'escort';

  /// Whether the pre-publication review of Public Events is on (BRQ-04 S4).
  bool pilot = true;

  /// The requests the server accepted, oldest first.
  final List<EventCreateRequest> requests = [];

  @override
  Future<EventPublishResponse> create(EventCreateRequest request) async {
    await FakeCallControl.instance.enter(createOp);
    const path = '/v1/events';
    final viewer = _session.viewer;
    if (!viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    if (viewer.isRestricted) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 403,
        errorCode: 'ORGANIZING_RESTRICTED',
        statusReason: viewer.restrictionReason,
        appealCaseId: viewer.appealCaseId,
      );
    }
    final text = '${request.title} ${request.description}'.toLowerCase();
    if (text.contains(prohibitedTerm)) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'EVENT_CONTENT_PROHIBITED',
      );
    }
    final existing = _events.created
        .where((event) => event.id == 'draft-${request.clientDraftId}')
        .firstOrNull;
    if (existing != null) {
      return EventPublishResponse(
        event: PublishedEvent(eventId: existing.id, state: existing.state),
        outcome: existing.state,
      );
    }
    requests.add(request);
    final review = request.type == 'public' && pilot;
    final state = review ? 'under_review' : 'published';
    final event = FakeOrganizerEvent(
      id: 'draft-${request.clientDraftId}',
      authorId: viewer.userId ?? 'user-1',
      state: state,
      type: request.type,
      title: request.title,
      description: request.description,
      capacity: request.capacity,
      joinPolicy: request.joinPolicy,
      categoryId: request.categoryId,
      languages: request.languages,
      startAt: DateTime.parse(request.startAt),
      endAt: DateTime.parse(request.endAt),
    );
    _events.add(event);
    return EventPublishResponse(
      event: PublishedEvent(eventId: event.id, state: state),
      outcome: state,
    );
  }
}
