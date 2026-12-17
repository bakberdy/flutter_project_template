// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_profile/src/features/sessions/data/api/exports.dart';
import 'package:client_profile/src/features/sessions/data/datasources/sessions_remote_data_source.dart';
import 'package:client_test_support/src/client_profile/account/fake_account_access.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';

/// One device session the server holds.
typedef FakeDeviceSession = ({
  String id,
  ClientPlatform platform,
  String? deviceLabel,
  String? appVersion,
  DateTime lastActiveAt,
  bool isCurrent,
});

/// `auth_list_sessions` and `auth_revoke_session` (BRQ-01 A19, Story 102.6).
/// A live session is needed (see `requireAccountSession`); a session that is
/// not there answers `SESSION_NOT_FOUND` 404.
///
/// Seeded with this device and two others; a test replaces the list with
/// [seed].
class FakeSessionsRemoteDataSource implements SessionsRemoteDataSource {
  FakeSessionsRemoteDataSource(this._session);

  final ClientViewerSession _session;

  static const listOp = 'sessions.list';
  static const revokeOp = 'sessions.revoke';

  late List<FakeDeviceSession> _sessions = [
    session(id: 'this', current: true, label: 'Pixel 9', hoursAgo: 0),
    session(
      id: 'other-1',
      platform: ClientPlatform.ios,
      label: 'iPhone 15',
      hoursAgo: 5,
    ),
    session(id: 'other-2', platform: ClientPlatform.web, hoursAgo: 1),
  ];

  /// The sessions the server holds now.
  List<FakeDeviceSession> get sessions => List.unmodifiable(_sessions);

  /// A session value for [seed]; [hoursAgo] is its last activity.
  FakeDeviceSession session({
    required String id,
    ClientPlatform platform = ClientPlatform.android,
    String? label,
    String? appVersion = '1.4.0',
    int hoursAgo = 2,
    bool current = false,
  }) => (
    id: id,
    platform: platform,
    deviceLabel: label,
    appVersion: appVersion,
    lastActiveAt: _session.now().subtract(Duration(hours: hoursAgo)),
    isCurrent: current,
  );

  /// Replaces the sessions the server holds.
  // A method reads better than a setter at a call site that seeds.
  // ignore: use_setters_to_change_properties
  void seed(List<FakeDeviceSession> sessions) => _sessions = sessions;

  @override
  Future<AuthSessionPageResponse> list() async {
    await FakeCallControl.instance.enter(listOp);
    requireAccountSession(_session, path: '/v1/auth/sessions');
    return AuthSessionPageResponse(
      items: [
        for (final s in _sessions)
          AuthSessionItem(
            sessionId: s.id,
            platform: s.platform,
            deviceLabel: s.deviceLabel,
            appVersion: s.appVersion,
            createdAt: s.lastActiveAt.subtract(const Duration(days: 3)),
            lastActiveAt: s.lastActiveAt,
            isCurrent: s.isCurrent,
          ),
      ],
      pagination: PaginationMeta(
        page: 1,
        limit: 100,
        totalItems: _sessions.length,
        totalPages: 1,
        hasNext: false,
        hasPrevious: false,
      ),
    );
  }

  @override
  Future<void> revoke(String sessionId) async {
    await FakeCallControl.instance.enter(revokeOp);
    requireAccountSession(
      _session,
      path: '/v1/auth/sessions/$sessionId',
      method: 'DELETE',
    );
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index < 0) {
      throw fakeClientApiError(
        path: '/v1/auth/sessions/$sessionId',
        method: 'DELETE',
        statusCode: 404,
        errorCode: 'SESSION_NOT_FOUND',
      );
    }
    _sessions = List.of(_sessions)..removeAt(index);
  }
}
