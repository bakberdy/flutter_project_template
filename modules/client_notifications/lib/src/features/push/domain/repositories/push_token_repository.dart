import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:core/core.dart';

/// Registers this device's push token with the backend, and removes it.
abstract interface class PushTokenRepository {
  FutureEither<void> register({
    required String token,
    required PushPermission permission,
  });

  FutureEither<void> delete();
}
