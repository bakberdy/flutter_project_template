import 'package:core/core.dart';
import 'package:dartz/dartz.dart';

/// The system settings page of the app.
abstract interface class AppSettingsRepository {
  /// Opens the settings page; fails when the system could not open it.
  FutureEither<Unit> open();
}
