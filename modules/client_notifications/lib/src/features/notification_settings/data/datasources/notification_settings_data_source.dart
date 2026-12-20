import 'package:client_notifications/src/features/notification_settings/data/models/notification_setting_model/notification_setting_model.dart';

/// Which kinds of notification the signed-in user receives.
///
/// An app connects its backend by implementing this interface and registering
/// the implementation in its dependency injection. Every method throws an
/// `ApiException` of `core` for an expected failure (no connection, timeout, an
/// error answer); the repository maps it to a `Failure`.
abstract interface class NotificationSettingsDataSource {
  /// The switch of every kind, in the order they are shown. A kind the app
  /// does not know is ignored.
  Future<List<NotificationSettingModel>> settings();

  /// Switches one kind on or off and returns every switch after the change.
  ///
  /// Throws an error answer with the status 422 when the kind cannot be
  /// switched off. A kind that is off creates no push and no list entry from
  /// then on.
  Future<List<NotificationSettingModel>> update({
    required String kind,
    required bool enabled,
  });
}
