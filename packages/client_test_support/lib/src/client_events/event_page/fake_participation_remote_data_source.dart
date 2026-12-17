// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_events/src/common/participation/data/api/participation_api.dart';
import 'package:client_events/src/features/event_page/data/datasources/participation_remote_data_source.dart';
import 'package:client_test_support/src/client_events/event_page/fake_event_world.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:dio/dio.dart' show DioException;

/// The `participations_*` operations (BRQ-05 S1-S5, A1-A4, R2-R12) played
/// from the [FakeEventWorld]. Only a signed-in viewer is let in (`UNAUTHORIZED`
/// 401), an event the Organizer blocked the viewer from or that is not
/// visible to them is `EVENT_NOT_FOUND` (A4), and every refusal carries the
/// `error_code` the screens read.
class FakeParticipationRemoteDataSource
    implements ParticipationRemoteDataSource {
  FakeParticipationRemoteDataSource(this._world);

  final FakeEventWorld _world;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getMineOp = 'participation.get_mine';
  static const joinOp = 'participation.join';
  static const cancelJoinRequestOp = 'participation.cancel_join_request';
  static const joinWaitlistOp = 'participation.join_waitlist';
  static const leaveWaitlistOp = 'participation.leave_waitlist';
  static const leaveOp = 'participation.leave';
  static const confirmAttendanceOp = 'participation.confirm_attendance';
  static const declareGenderOp = 'participation.declare_gender';

  @override
  Future<ParticipationMeResponse> getMine(String eventId) async {
    await FakeCallControl.instance.enter(getMineOp);
    return _response(_visible(eventId, 'GET'));
  }

  @override
  Future<ParticipationMeResponse> join(
    String eventId, {
    required String idempotencyKey,
  }) async {
    await FakeCallControl.instance.enter(joinOp);
    _world.joinKeys.add(idempotencyKey);
    final event = _visible(eventId, 'POST');
    final viewer = _world.viewer;
    final now = _world.now();
    if (event.relation == FakeEventRelation.organizer) {
      throw _error(eventId, 403, 'ORGANIZER_CANNOT_JOIN');
    }
    if (!viewer.phoneVerified) {
      throw _error(eventId, 403, 'PHONE_VERIFICATION_REQUIRED');
    }
    if (!viewer.participantRiskAcknowledged) {
      throw _error(eventId, 403, 'RISK_ACKNOWLEDGMENT_REQUIRED');
    }
    if (event.relation != FakeEventRelation.none) {
      throw _error(eventId, 409, 'ALREADY_PARTICIPATING');
    }
    if (event.state != 'published') {
      throw _error(eventId, 409, 'EVENT_NOT_JOINABLE');
    }
    if (event.startedAt(now)) {
      throw _error(eventId, 409, 'EVENT_ALREADY_STARTED');
    }
    if (event.isPrivate && !event.hasJoinRight) {
      throw _error(eventId, 403, 'PRIVATE_EVENT_JOIN_RIGHT_REQUIRED');
    }
    if (!event.viewerMeetsRestriction) {
      throw _error(eventId, 403, 'EVENT_RESTRICTION_NOT_MET');
    }
    if (event.genderRestricted && !_world.genderDeclared) {
      throw _error(eventId, 422, 'GENDER_NOT_DECLARED');
    }
    final asRequest =
        event.joinPolicy == 'approval' || event.reliabilityRestriction != null;
    if (asRequest) {
      event.relation = FakeEventRelation.pending;
    } else if (event.isFull) {
      throw _error(eventId, 409, 'EVENT_FULL');
    } else {
      event.relation = FakeEventRelation.going;
    }
    return _response(event);
  }

  @override
  Future<ParticipationMeResponse> cancelJoinRequest(String eventId) async {
    await FakeCallControl.instance.enter(cancelJoinRequestOp);
    final event = _visible(eventId, 'DELETE');
    if (event.relation != FakeEventRelation.pending) {
      throw _error(eventId, 409, 'JOIN_REQUEST_NOT_PENDING');
    }
    event.relation = FakeEventRelation.none;
    return _response(event);
  }

  @override
  Future<ParticipationMeResponse> joinWaitlist(String eventId) async {
    await FakeCallControl.instance.enter(joinWaitlistOp);
    final event = _visible(eventId, 'POST');
    final viewer = _world.viewer;
    if (!viewer.phoneVerified) {
      throw _error(eventId, 403, 'PHONE_VERIFICATION_REQUIRED');
    }
    if (!viewer.participantRiskAcknowledged) {
      throw _error(eventId, 403, 'RISK_ACKNOWLEDGMENT_REQUIRED');
    }
    if (event.relation == FakeEventRelation.waitlisted) {
      throw _error(eventId, 409, 'ALREADY_WAITLISTED');
    }
    if (event.relation != FakeEventRelation.none) {
      throw _error(eventId, 409, 'ALREADY_PARTICIPATING');
    }
    if (event.joinPolicy == 'approval') {
      throw _error(eventId, 409, 'WAITLIST_REQUIRES_REQUEST');
    }
    if (!event.isFull) throw _error(eventId, 409, 'EVENT_NOT_FULL');
    if (event.startedAt(_world.now())) {
      throw _error(eventId, 409, 'EVENT_ALREADY_STARTED');
    }
    event
      ..relation = FakeEventRelation.waitlisted
      ..waitlistPosition = event.waitlistAhead + 1;
    return _response(event);
  }

  @override
  Future<ParticipationMeResponse> leaveWaitlist(String eventId) async {
    await FakeCallControl.instance.enter(leaveWaitlistOp);
    final event = _visible(eventId, 'DELETE');
    if (event.relation != FakeEventRelation.waitlisted) {
      throw _error(eventId, 409, 'NOT_WAITLISTED');
    }
    event.relation = FakeEventRelation.none;
    return _response(event);
  }

  @override
  Future<ParticipationMeResponse> leave(String eventId) async {
    await FakeCallControl.instance.enter(leaveOp);
    final event = _visible(eventId, 'DELETE');
    if (event.relation != FakeEventRelation.going) {
      throw _error(eventId, 409, 'NOT_PARTICIPATING');
    }
    if (event.startedAt(_world.now())) {
      throw _error(eventId, 409, 'EVENT_ALREADY_STARTED');
    }
    event
      ..relation = FakeEventRelation.none
      ..confirmed = false
      ..confirmationReset = false;
    return _response(event);
  }

  @override
  Future<ParticipationMeResponse> confirmAttendance(String eventId) async {
    await FakeCallControl.instance.enter(confirmAttendanceOp);
    final event = _visible(eventId, 'POST');
    if (event.relation != FakeEventRelation.going) {
      throw _error(eventId, 409, 'NOT_PARTICIPATING');
    }
    final now = _world.now();
    if (event.startedAt(now)) {
      throw _error(eventId, 409, 'CONFIRMATION_WINDOW_CLOSED');
    }
    if (now.isBefore(event.startAt.subtract(const Duration(hours: 24)))) {
      throw _error(eventId, 409, 'CONFIRMATION_WINDOW_NOT_OPEN');
    }
    event
      ..confirmed = true
      ..confirmationReset = false;
    return _response(event);
  }

  @override
  Future<void> declareGender(UserGenderUpdateRequestGender gender) async {
    await FakeCallControl.instance.enter(declareGenderOp);
    if (!_world.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/users/me',
        method: 'PATCH',
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    _world
      ..genderDeclared = true
      ..declaredGenders.add(gender.value);
  }

  /// The event for the signed-in viewer, or the 401 / 404 the server gives.
  FakeEvent _visible(String eventId, String method) {
    if (!_world.viewer.isSignedIn) {
      throw fakeClientApiError(
        path: '/v1/events/$eventId/participations/me',
        method: method,
        statusCode: 401,
        errorCode: 'UNAUTHORIZED',
      );
    }
    final event = _world.event(eventId);
    if (event == null ||
        event.blockedByOrganizer ||
        (event.relation != FakeEventRelation.organizer &&
            const {'draft', 'under_review', 'hidden'}.contains(event.state))) {
      throw _error(eventId, 404, 'EVENT_NOT_FOUND', method: method);
    }
    return event;
  }

  ParticipationMeResponse _response(FakeEvent event) {
    final now = _world.now();
    final relation = switch (event.relation) {
      FakeEventRelation.none => 'none',
      FakeEventRelation.organizer => 'organizer',
      FakeEventRelation.going => 'going',
      FakeEventRelation.pending => 'pending',
      FakeEventRelation.waitlisted => 'waitlisted',
    };
    final restriction = event.reliabilityRestriction;
    return ParticipationMeResponse.fromJson({
      'event_id': event.eventId,
      'relation': relation,
      if (event.relation == FakeEventRelation.going ||
          event.relation == FakeEventRelation.pending)
        'status': relation,
      'join_mode': event.joinPolicy == 'approval' || restriction != null
          ? 'request'
          : 'instant',
      if (event.relation == FakeEventRelation.pending)
        'join_request': {'requested_at': now.toUtc().toIso8601String()},
      if (event.relation == FakeEventRelation.waitlisted)
        'waitlist': {
          'waitlist_entry_id': 'w-1',
          'position': event.waitlistPosition,
        },
      if (event.relation == FakeEventRelation.going) ...{
        'confirmation': {
          'status': event.confirmationReset
              ? 'reset'
              : event.confirmed
              ? 'confirmed'
              : 'none',
        },
        'confirmation_window': {
          'opens_at': event.startAt
              .subtract(const Duration(hours: 24))
              .toUtc()
              .toIso8601String(),
          'closes_at': event.startAt.toUtc().toIso8601String(),
        },
        'leave_is_late_withdrawal':
            event.startAt.difference(now) < const Duration(hours: 2),
      },
      if (restriction != null)
        'reliability_restriction': {
          'restriction_id': 'r-1',
          'decision_id': 'd-1',
          'reason': restriction.reason,
          'appealable': restriction.appealable,
        },
    });
  }

  DioException _error(
    String eventId,
    int status,
    String code, {
    String method = 'POST',
  }) => fakeClientApiError(
    path: '/v1/events/$eventId/participations',
    method: method,
    statusCode: status,
    errorCode: code,
  );
}
