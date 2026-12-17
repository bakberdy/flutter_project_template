// Test fakes implement contracts that live in another package's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_remote_data_source.dart';
import 'package:client_test_support/src/testing/client_api_error.dart';
import 'package:client_test_support/src/testing/client_viewer.dart';
import 'package:client_test_support/src/testing/fake_call_control.dart';
import 'package:core/core.dart';

/// One notification type of the settings list, as the server sends it.
typedef FakeNotificationSetting = ({
  String type,
  bool enabled,
  bool canDisable,
});

/// `GET` and `PATCH /v1/notifications/settings` (BRQ-10 R1): the per-type
/// switches. Only a signed-in viewer is let in (`UNAUTHORIZED` 401
/// otherwise). Mandatory types (`can_disable` false) stay on; a change of
/// one is `FORBIDDEN` 403.
///
/// Seeded with a typical list; a test replaces it with [seed].
class FakeNotificationSettingsRemoteDataSource
    implements NotificationSettingsRemoteDataSource {
  FakeNotificationSettingsRemoteDataSource(this._session);

  final ClientViewerSession _session;

  /// The operations a test holds, counts or fails with `FakeCallControl`.
  static const getOp = 'notification_settings.get';
  static const updateOp = 'notification_settings.update';

  List<FakeNotificationSetting> _settings = const [
    (type: 'join_request_received', enabled: true, canDisable: true),
    (type: 'join_request_decided', enabled: true, canDisable: true),
    (type: 'waitlist_promoted', enabled: true, canDisable: true),
    (type: 'event_changed', enabled: true, canDisable: true),
    (type: 'reminder_24h', enabled: true, canDisable: true),
    (type: 'chat_message', enabled: false, canDisable: true),
    (type: 'account_security', enabled: true, canDisable: false),
    (type: 'case_update', enabled: true, canDisable: false),
  ];

  /// The settings now, in order.
  List<FakeNotificationSetting> get settings => List.unmodifiable(_settings);

  /// Replaces the list the server holds.
  // A method reads better than a setter at a call site that seeds.
  // ignore: use_setters_to_change_properties
  void seed(List<FakeNotificationSetting> settings) => _settings = settings;

  DataMap _body() => {
    'items': [
      for (final setting in _settings)
        {
          'type': setting.type,
          'enabled': setting.enabled,
          'can_disable': setting.canDisable,
        },
    ],
  };

  void _requireSignedIn(String method) {
    if (_session.viewer.isSignedIn) return;
    throw fakeClientApiError(
      path: '/v1/notifications/settings',
      method: method,
      statusCode: 401,
      errorCode: 'UNAUTHORIZED',
    );
  }

  @override
  Future<DataMap> get() async {
    await FakeCallControl.instance.enter(getOp);
    _requireSignedIn('GET');
    return _body();
  }

  @override
  Future<DataMap> update(DataMap body) async {
    await FakeCallControl.instance.enter(updateOp);
    _requireSignedIn('PATCH');
    final changes = (body['changes'] as List? ?? const [])
        .whereType<Map<String, dynamic>>();
    for (final change in changes) {
      final index = _settings.indexWhere((s) => s.type == change['type']);
      if (index < 0) continue;
      final current = _settings[index];
      if (!current.canDisable) {
        throw fakeClientApiError(
          path: '/v1/notifications/settings',
          method: 'PATCH',
          statusCode: 403,
          errorCode: 'NOTIFICATION_TYPE_MANDATORY',
        );
      }
      _settings = List.of(_settings)
        ..[index] = (
          type: current.type,
          enabled: change['enabled'] as bool? ?? current.enabled,
          canDisable: current.canDisable,
        );
    }
    return _body();
  }
}
