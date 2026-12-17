// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/features/event_page/domain/repositories/event_save_repository.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show DioException;

/// `PUT` and `DELETE /v1/events/{event_id}/saved` (BRQ-03 S1.4, A5): saving
/// is for a signed-in viewer (`UNAUTHORIZED` 401), idempotent, and an event
/// the viewer cannot see is `EVENT_NOT_FOUND`.
///
/// Faked at the repository contract: the module's repository calls the
/// generated client directly, there is no data source contract to replace.
class FakeEventSaveRepository implements EventSaveRepository {
  FakeEventSaveRepository(this._world);

  final FakeEventWorld _world;

  /// The operation a test holds, counts or fails with `FakeCallControl`.
  static const setSavedOp = 'event_save.set_saved';

  /// The `saved` flag of every request, oldest first.
  final List<bool> requests = [];

  @override
  FutureEither<bool> setSaved(String eventId, {required bool saved}) async {
    try {
      await FakeCallControl.instance.enter(setSavedOp);
      requests.add(saved);
      if (!_world.viewer.isSignedIn) {
        throw fakeClientApiError(
          path: '/v1/events/$eventId/saved',
          method: saved ? 'PUT' : 'DELETE',
          statusCode: 401,
          errorCode: 'UNAUTHORIZED',
        );
      }
      final event = _world.event(eventId);
      if (event == null || event.blockedByOrganizer) {
        throw fakeClientApiError(
          path: '/v1/events/$eventId/saved',
          statusCode: 404,
          errorCode: 'EVENT_NOT_FOUND',
        );
      }
      event.isSaved = saved;
      return Right(saved);
    } on DioException catch (error) {
      return Left(await error.toFailure(source: '$runtimeType.setSaved'));
    }
  }
}
