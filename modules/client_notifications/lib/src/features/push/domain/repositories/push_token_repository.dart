import 'package:client_notifications/src/features/push/domain/entities/push_permission.dart';
import 'package:core/core.dart';

/// `notifications_register_push_token` / `notifications_delete_push_token`.
abstract interface class PushTokenRepository {
  FutureEither<void> register({
    required String token,
    required PushPermission permission,
  });

  FutureEither<void> delete();
}
