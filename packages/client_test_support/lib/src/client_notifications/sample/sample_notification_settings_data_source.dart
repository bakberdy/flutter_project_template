// The contracts this sample implements live in the module's src/.
// ignore_for_file: implementation_imports

import 'package:client_notifications/src/features/notification_settings/data/datasources/notification_settings_data_source.dart';
import 'package:client_notifications/src/features/notification_settings/data/models/notification_setting_model.dart';
import 'package:client_test_support/src/core/sample/sample_calls.dart';
import 'package:core/core.dart';

/// The switches of the four kinds in memory, so the app runs without a
/// server. An app replaces it with its own
/// [NotificationSettingsDataSource].
///
/// System and security cannot be switched off; account and general can, and
/// are on at first. A change is kept until the app restarts. The switches are
/// in [calls]; the operations are named by the `...Op` constants.
class SampleNotificationSettingsDataSource
    implements NotificationSettingsDataSource {
  static const settingsOp = 'notification_settings.settings';
  static const updateOp = 'notification_settings.update';

  /// Delays, holds and failures of the calls.
  final SampleCalls calls = SampleCalls();

  final Map<String, bool> _enabled = {
    'system': true,
    'security': true,
    'account': true,
    'general': true,
  };

  static const _locked = {'system', 'security'};

  /// Every change that reached the sample, oldest first, as `kind:enabled`.
  final List<String> updates = [];

  @override
  Future<List<NotificationSettingModel>> settings() async {
    await calls.enter(settingsOp);
    return _all();
  }

  @override
  Future<List<NotificationSettingModel>> update({
    required String kind,
    required bool enabled,
  }) async {
    await calls.enter(updateOp);
    if (!_enabled.containsKey(kind) || (_locked.contains(kind) && !enabled)) {
      throw SampleCalls.backendError(
        statusCode: 422,
        errorCode: 'NOTIFICATION_KIND_NOT_CHANGEABLE',
      );
    }
    _enabled[kind] = enabled;
    updates.add('$kind:$enabled');
    return _all();
  }

  List<NotificationSettingModel> _all() => [
    for (final MapEntry(key: kind, value: enabled) in _enabled.entries)
      NotificationSettingModel(
        kind: kind,
        enabled: enabled,
        canDisable: !_locked.contains(kind),
      ),
  ];
}
