import 'package:client_auth/src/features/app_update/domain/entities/app_version_gate.dart';
import 'package:core/core.dart';

/// Reads the app config (`app_configs_get_config`).
abstract interface class AppConfigRepository {
  /// The version gate; null when the server sent none (no platform header).
  FutureEither<AppVersionGate?> versionGate();
}
