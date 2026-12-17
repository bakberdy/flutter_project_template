// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_editor/data/api/event_cancel/event_cancel_api.dart';
import 'package:client_events/src/features/event_editor/data/datasources/event_cancel_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_organizer/fake_organizer_events.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// `events_cancel_event` (BRQ-04 S3, R9, A10, AC7, AC8): the organizer only
/// (401 for a guest, 403 for anyone else). A cancelled or completed event
/// and one that has started cannot be cancelled (`EVENT_NOT_CANCELLABLE`
/// 409); a reason `other` needs text (`EVENT_CANCEL_REASON_REQUIRED` 422).
/// The cancellation is counted in the 90-day figure only when someone had
/// joined (A10); pending requests and the waitlist close (BRQ-05 A7).
class FakeEventCancelRemoteDataSource implements EventCancelRemoteDataSource {
  FakeEventCancelRemoteDataSource(this._events);

  final FakeOrganizerEvents _events;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const cancelOp = 'event_cancel.cancel';

  /// Every request the server accepted: `(event id, reason code, text)`.
  final List<({String eventId, String reason, String? text})> cancelled = [];

  @override
  Future<EventCancelResponse> cancel(
    String eventId,
    EventCancelRequest body,
  ) async {
    await FakeCallControl.instance.enter(cancelOp);
    final path = '/v1/events/$eventId/cancel';
    final event = _events.requireOwn(eventId, path: path, method: 'POST');
    if (event.state == 'cancelled' ||
        event.state == 'completed' ||
        event.started) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 409,
        errorCode: 'EVENT_NOT_CANCELLABLE',
      );
    }
    if (body.reasonCode == 'other' && (body.reasonText ?? '').trim().isEmpty) {
      throw fakeClientApiError(
        path: path,
        method: 'POST',
        statusCode: 422,
        errorCode: 'EVENT_CANCEL_REASON_REQUIRED',
      );
    }
    final counted = event.roster.isNotEmpty;
    event
      ..state = 'cancelled'
      ..requests.clear()
      ..waitlist.clear();
    cancelled.add((
      eventId: eventId,
      reason: body.reasonCode,
      text: body.reasonText,
    ));
    return EventCancelResponse(countedInReputation: counted);
  }
}
