import 'package:app_settings/app_settings.dart';
import 'package:injectable/injectable.dart';

/// Opens the system settings page of the app with the `app_settings` plugin.
@Singleton()
class AppSettingsDataSource {
  const AppSettingsDataSource();

  /// Throws when the platform fails.
  Future<void> open() => AppSettings.openAppSettings();
}
