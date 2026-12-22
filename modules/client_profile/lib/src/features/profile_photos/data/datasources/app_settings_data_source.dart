import 'package:app_settings/app_settings.dart';
import 'package:injectable/injectable.dart';

/// Opens the system settings page of the app with the `app_settings` plugin.
abstract interface class AppSettingsDataSource {
  /// Throws when the platform fails.
  Future<void> open();
}

@Singleton(as: AppSettingsDataSource)
class AppSettingsDataSourceImpl implements AppSettingsDataSource {
  const AppSettingsDataSourceImpl();

  @override
  Future<void> open() => AppSettings.openAppSettings();
}
