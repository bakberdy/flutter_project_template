// The contract lives in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_plans/src/common/plans/data/api/plans_api.dart' as api;
import 'package:client_plans/src/features/my_events/data/datasources/saved_events_remote_data_source.dart';
import 'package:client_test_support/src/client_plans/fake_saved_event.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The saved-events operations of `/v1/events` (Q-SAVE): the list of the
/// viewer's saved events (newest saved first, as seeded), `POST` and
/// `DELETE` `/v1/events/{id}/save`. Only a signed-in viewer (a guest gets
/// `401`). An unsave removes the event from the held list; a save puts a
/// known event back at the top.
class FakeSavedEventsRemoteDataSource implements SavedEventsRemoteDataSource {
  FakeSavedEventsRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const listOp = 'saved_events.list';
  static const saveOp = 'saved_events.save';
  static const unsaveOp = 'saved_events.unsave';

  final List<FakeSavedEvent> _saved = [];
  final Map<String, FakeSavedEvent> _known = {};

  /// The event ids of every save (`true`) and unsave (`false`) request.
  final List<({String eventId, bool saved})> requests = [];

  /// The event ids saved right now, in list order.
  List<String> get savedIds => [for (final event in _saved) event.eventId];

  /// Sets the saved list, newest saved first.
  void seed(List<FakeSavedEvent> events) {
    _saved
      ..clear()
      ..addAll(events);
    for (final event in events) {
      _known[event.eventId] = event;
    }
  }

  void _requireSignedIn(String path, String method) {
    if (!_session.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
  }

  @override
  Future<api.EventViewerCardPageResponse> listSaved() async {
    await FakeCallControl.instance.enter(listOp);
    _requireSignedIn('/v1/events/saved', 'GET');
    return api.EventViewerCardPageResponse(
      items: [for (final event in _saved) event.toApi()],
      pagination: api.PaginationMeta(
        page: 1,
        limit: 100,
        totalItems: _saved.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  @override
  Future<void> save(String eventId) async {
    requests.add((eventId: eventId, saved: true));
    await FakeCallControl.instance.enter(saveOp);
    _requireSignedIn('/v1/events/$eventId/save', 'POST');
    final event = _known[eventId];
    if (event != null && !_saved.any((e) => e.eventId == eventId)) {
      _saved.insert(0, event);
    }
  }

  @override
  Future<void> unsave(String eventId) async {
    requests.add((eventId: eventId, saved: false));
    await FakeCallControl.instance.enter(unsaveOp);
    _requireSignedIn('/v1/events/$eventId/save', 'DELETE');
    _saved.removeWhere((event) => event.eventId == eventId);
  }
}
