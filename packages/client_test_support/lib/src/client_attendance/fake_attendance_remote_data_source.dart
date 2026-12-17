// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_attendance/src/common/attendance/data/api/attendance_api.dart';
import 'package:client_attendance/src/common/data/datasources/attendance_remote_data_source.dart';
import 'package:client_test_support/src/client_attendance/fake_attendance_event.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// The six `attendances_*` operations (BRQ-06) with the server's rules: who
/// may see the code and the roster (the Organizer of the event only), the QR
/// window [start - 1 h, end + 2 h], the check-off window [start, end + 24 h],
/// joining from the scanner (Open event, before the start, free seat), the
/// merge of methods into one record, and the confirmation that removes a
/// record made by a scan. "Now" is `ClientViewerSession.now`.
class FakeAttendanceRemoteDataSource implements AttendanceRemoteDataSource {
  FakeAttendanceRemoteDataSource(this._session);

  final ClientViewerSession _session;

  static const qrOp = 'attendance.get_qr';
  static const summaryOp = 'attendance.get_summary';
  static const scanOp = 'attendance.submit_scan';
  static const rosterOp = 'attendance.list_roster';
  static const checkOffOp = 'attendance.submit_check_off';

  final Map<String, FakeAttendanceEvent> _events = {};

  /// The idempotency keys already answered, with their answer.
  final Map<String, String> _answered = {};

  /// The scan requests the server took: `(event, joinAndCheckIn, key)`.
  final List<({String eventId, bool join, String key})> scans = [];

  /// The last check-off body: `(mark, unmark, confirmQrRemoval)`.
  ({List<String> mark, List<String> unmark, bool confirm})? lastCheckOff;

  DateTime get _now => _session.now();

  /// Seeds an event the viewer organizes when [organizerId] is omitted.
  /// [startsAt] defaults to 30 minutes ago, [endsAt] to 2 hours from now.
  FakeAttendanceEvent seedEvent({
    String id = 'e-1',
    String? organizerId,
    DateTime? startsAt,
    DateTime? endsAt,
    bool cancelled = false,
    FakeJoinMode joinMode = FakeJoinMode.open,
    int capacity = 50,
    List<FakeAttendee>? attendees,
  }) {
    final event = FakeAttendanceEvent(
      id: id,
      organizerId: organizerId ?? _session.viewer.userId ?? 'user-1',
      startsAt: startsAt ?? _now.subtract(const Duration(minutes: 30)),
      endsAt: endsAt ?? _now.add(const Duration(hours: 2)),
      cancelled: cancelled,
      joinMode: joinMode,
      capacity: capacity,
      attendees: attendees,
    );
    _events[id] = event;
    return event;
  }

  /// The event as the server holds it.
  FakeAttendanceEvent event(String id) =>
      _events[id] ?? (throw StateError('No event $id seeded'));

  /// Whether [userId] has a record in [eventId].
  bool hasRecord(String eventId, String userId) =>
      event(eventId).attendees
          .any((a) => a.userId == userId && a.methods.isNotEmpty);

  Never _fail(String path, int status, String code, [String method = 'GET']) =>
      throw fakeClientApiError(
        path: path,
        method: method,
        statusCode: status,
        errorCode: code,
      );

  String get _userId {
    final viewer = _session.viewer;
    return viewer.userId ?? '';
  }

  FakeAttendanceEvent _organizerEvent(String id, String path, String method) {
    if (!_session.viewer.isSignedIn) {
      _fail(path, 401, 'UNAUTHORIZED', method);
    }
    final event = _events[id];
    if (event == null) _fail(path, 404, 'EVENT_NOT_FOUND', method);
    if (event.organizerId != _userId) {
      _fail(path, 403, 'NOT_EVENT_ORGANIZER', method);
    }
    if (event.cancelled) _fail(path, 409, 'ATTENDANCE_NOT_AVAILABLE', method);
    return event;
  }

  String _phase(FakeAttendanceEvent e) {
    if (_now.isBefore(e.startsAt)) return 'before_start';
    return _now.isBefore(e.checkOffCloses) ? 'marking' : 'closed';
  }

  AttendanceSummaryResponse _summary(FakeAttendanceEvent e) {
    final participants = e.attendees.where((a) => a.isParticipant).toList();
    final marked = participants.where((a) => a.methods.isNotEmpty).length;
    final phase = _phase(e);
    return AttendanceSummaryResponse(
      markedCount: marked + 1,
      totalCount: participants.length + 1,
      phase: phase,
      checkOffOpensAt: e.startsAt,
      checkOffClosesAt: e.checkOffCloses,
      recordingStatus: phase != 'closed'
          ? 'pending'
          : (marked == 0 ? 'not_recorded' : 'recorded'),
    );
  }

  @override
  Future<AttendanceQrCodeResponse> getQrCode(String eventId) async {
    await FakeCallControl.instance.enter(qrOp);
    final e = _organizerEvent(
      eventId,
      '/v1/events/$eventId/attendance/qr',
      'GET',
    );
    final state = _now.isBefore(e.qrFrom)
        ? 'not_yet_valid'
        : (_now.isAfter(e.qrTo) ? 'expired' : 'active');
    final participants = e.attendees.where((a) => a.isParticipant).toList();
    return AttendanceQrCodeResponse(
      token: e.token,
      validFrom: e.qrFrom,
      validTo: e.qrTo,
      state: state,
      participantRecordsCount: participants
          .where((a) => a.methods.isNotEmpty)
          .length,
      participantsCount: participants.length,
    );
  }

  @override
  Future<AttendanceSummaryResponse> getSummary(String eventId) async {
    await FakeCallControl.instance.enter(summaryOp);
    return _summary(
      _organizerEvent(eventId, '/v1/events/$eventId/attendance/summary', 'GET'),
    );
  }

  @override
  Future<AttendanceRosterPageResponse> listRoster(
    String eventId, {
    required int page,
    required int limit,
  }) async {
    await FakeCallControl.instance.enter(rosterOp);
    final path = '/v1/events/$eventId/attendance/roster';
    final e = _organizerEvent(eventId, path, 'GET');
    final phase = _phase(e);
    if (phase == 'before_start') _fail(path, 409, 'CHECK_OFF_NOT_OPEN');
    final open = phase == 'marking';
    final rows = <AttendanceRosterItem>[
      AttendanceRosterItem(
        person: PersonRef(userId: e.organizerId, displayName: 'Organizer'),
        isOrganizer: true,
        attended: true,
        locked: true,
        methods: const ['author'],
        editable: false,
      ),
      for (final a in e.attendees.where((a) => a.isParticipant))
        AttendanceRosterItem(
          person: PersonRef(userId: a.userId, displayName: a.name),
          isOrganizer: false,
          attended: a.methods.isNotEmpty,
          locked: false,
          methods: a.methods.toList(),
          editable: open,
        ),
    ];
    final from = (page - 1) * limit;
    final slice = rows.skip(from).take(limit).toList();
    return AttendanceRosterPageResponse(
      items: slice,
      pagination: PaginationMeta(
        page: page,
        limit: limit,
        totalItems: rows.length,
        totalPages: (rows.length / limit).ceil(),
        hasNext: from + limit < rows.length,
        hasPrevious: page > 1,
      ),
    );
  }

  @override
  Future<AttendanceSummaryResponse> submitCheckOff(
    String eventId, {
    required List<String> markUserIds,
    required List<String> unmarkUserIds,
    required bool confirmQrRemoval,
  }) async {
    await FakeCallControl.instance.enter(checkOffOp);
    final path = '/v1/events/$eventId/attendance/check-off';
    final e = _organizerEvent(eventId, path, 'POST');
    final phase = _phase(e);
    if (phase == 'before_start') _fail(path, 409, 'CHECK_OFF_NOT_OPEN', 'POST');
    if (phase == 'closed') _fail(path, 409, 'CHECK_OFF_WINDOW_CLOSED', 'POST');
    lastCheckOff = (
      mark: markUserIds,
      unmark: unmarkUserIds,
      confirm: confirmQrRemoval,
    );
    final byId = {
      for (final a in e.attendees)
        if (a.isParticipant) a.userId: a,
    };

    for (final id in [...markUserIds, ...unmarkUserIds]) {
      if (id == e.organizerId) {
        _fail(path, 409, 'ATTENDANCE_AUTHOR_RECORD_LOCKED', 'POST');
      }
      if (!byId.containsKey(id)) {
        _fail(path, 409, 'ATTENDANCE_USER_NOT_PARTICIPANT', 'POST');
      }
    }
    if (!confirmQrRemoval &&
        unmarkUserIds.any((id) => byId[id]?.methods.contains('qr') ?? false)) {
      _fail(path, 409, 'ATTENDANCE_QR_REMOVAL_CONFIRMATION_REQUIRED', 'POST');
    }
    for (final id in markUserIds) {
      byId[id]?.methods.add('checkoff');
    }
    for (final id in unmarkUserIds) {
      byId[id]?.methods.clear();
    }
    return _summary(e);
  }

  @override
  Future<AttendanceScanResponse> submitScan(
    String eventId, {
    required String token,
    required bool joinAndCheckIn,
    required String idempotencyKey,
  }) async {
    await FakeCallControl.instance.enter(scanOp);
    final path = '/v1/events/$eventId/attendance/scan';
    if (!_session.viewer.isSignedIn) _fail(path, 401, 'UNAUTHORIZED', 'POST');
    final replay = _answered[idempotencyKey];
    if (replay != null) return AttendanceScanResponse(result: replay);
    final e = _events[eventId];
    if (e == null) _fail(path, 404, 'EVENT_NOT_FOUND', 'POST');
    final tokenEvent = _events.values
        .where((x) => x.token == token)
        .cast<FakeAttendanceEvent?>()
        .firstOrNull;
    if (tokenEvent == null) _fail(path, 422, 'QR_CODE_INVALID', 'POST');
    if (tokenEvent.id != eventId) {
      _fail(path, 422, 'QR_CODE_OTHER_EVENT', 'POST');
    }
    if (e.cancelled) _fail(path, 409, 'ATTENDANCE_NOT_AVAILABLE', 'POST');
    if (_now.isBefore(e.qrFrom)) {
      _fail(path, 422, 'QR_CODE_NOT_YET_VALID', 'POST');
    }
    if (_now.isAfter(e.qrTo)) _fail(path, 422, 'QR_CODE_EXPIRED', 'POST');
    if (e.organizerId == _userId) {
      _fail(path, 409, 'ORGANIZER_CANNOT_SCAN', 'POST');
    }
    scans.add((eventId: eventId, join: joinAndCheckIn, key: idempotencyKey));

    String answer(String result) {
      _answered[idempotencyKey] = result;
      return result;
    }

    FakeAttendee? me;
    for (final a in e.attendees) {
      if (a.userId == _userId) me = a;
    }
    if (me != null && me.isParticipant) {
      if (me.methods.contains('qr')) {
        return AttendanceScanResponse(result: answer('already_recorded'));
      }
      me.methods.add('qr');
      return AttendanceScanResponse(result: answer('checked_in'));
    }
    // Not a participant (A2).
    if (!_now.isBefore(e.startsAt)) {
      _fail(path, 409, 'SCAN_JOIN_EVENT_STARTED', 'POST');
    }
    if (e.joinMode != FakeJoinMode.open) {
      _fail(path, 409, 'SCAN_JOIN_APPROVAL_ONLY', 'POST');
    }
    if (e.seatsTaken >= e.capacity) _fail(path, 409, 'EVENT_FULL', 'POST');
    if (!joinAndCheckIn) {
      return const AttendanceScanResponse(result: 'join_available');
    }
    e.attendees.removeWhere((a) => a.userId == _userId);
    e.attendees.add(
      FakeAttendee(
        userId: _userId,
        name: 'Me',
        methods: {'qr'},
      ),
    );
    return AttendanceScanResponse(result: answer('joined_and_checked_in'));
  }
}
