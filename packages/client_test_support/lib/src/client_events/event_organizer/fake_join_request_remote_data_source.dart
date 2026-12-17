// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_organizer/data/api/event_requests/event_requests_api.dart';
import 'package:client_events/src/features/event_organizer/data/datasources/join_request_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The join request endpoints of an own event (BRQ-05 S2, A5, A7, R5):
/// only the organizer is let in (`UNAUTHORIZED` 401 for a guest, `FORBIDDEN`
/// 403 for anyone else). A cancelled or started event lists none (A7). An
/// approval of a full event answers `waitlisted` and puts the person at the
/// top of the waitlist (A5); a request decided meanwhile is
/// `JOIN_REQUEST_NOT_PENDING` 409; a decision on a started or cancelled event
/// is `EVENT_ALREADY_STARTED` / `EVENT_NOT_JOINABLE` 409.
class FakeJoinRequestRemoteDataSource implements JoinRequestRemoteDataSource {
  FakeJoinRequestRemoteDataSource(this._events);

  final FakeOrganizerEvents _events;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'join_requests.list';
  static const approveOp = 'join_requests.approve';
  static const declineOp = 'join_requests.decline';

  static String _path(String eventId) => '/v1/events/$eventId/requests';

  @override
  Future<JoinRequestPage> list(String eventId) async {
    await FakeCallControl.instance.enter(listOp);
    final event = _events.requireOwn(
      eventId,
      path: _path(eventId),
      method: 'GET',
    );
    final open =
        event.joinPolicy == 'approval' &&
        !event.started &&
        event.state != 'cancelled' &&
        event.state != 'completed';
    return JoinRequestPage(
      items: [
        if (open)
          for (final request in event.requests)
            JoinRequestItem(
              participationId: request.id,
              person: PersonRef(
                userId: 'user-of-${request.id}',
                displayName: request.name,
                avatar: request.avatarUrl == null
                    ? null
                    : MediaImage(url: request.avatarUrl ?? ''),
              ),
              requestedAt: '2026-12-09T10:00:00Z',
            ),
      ],
    );
  }

  Future<RequestDecision> _decide(
    String eventId,
    String participationId, {
    required bool approve,
  }) async {
    final path = '${_path(eventId)}/$participationId';
    final event = _events.requireOwn(eventId, path: path, method: 'POST');
    if (event.started) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_ALREADY_STARTED',
      );
    }
    if (event.state == 'cancelled' || event.state == 'completed') {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_NOT_JOINABLE',
      );
    }
    final index = event.requests.indexWhere(
      (request) => request.id == participationId,
    );
    if (index < 0) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'JOIN_REQUEST_NOT_PENDING',
      );
    }
    final request = event.requests.removeAt(index);
    if (!approve) {
      return RequestDecision(
        participationId: participationId,
        outcome: 'declined',
      );
    }
    if (event.full) {
      event.waitlist.insert(0, request);
      return RequestDecision(
        participationId: participationId,
        outcome: 'waitlisted',
        waitlistPosition: 1,
      );
    }
    event.roster.add(request);
    return RequestDecision(participationId: participationId, outcome: 'going');
  }

  @override
  Future<RequestDecision> approve(
    String eventId,
    String participationId,
  ) async {
    await FakeCallControl.instance.enter(approveOp);
    return _decide(eventId, participationId, approve: true);
  }

  @override
  Future<RequestDecision> decline(
    String eventId,
    String participationId,
  ) async {
    await FakeCallControl.instance.enter(declineOp);
    return _decide(eventId, participationId, approve: false);
  }
}
