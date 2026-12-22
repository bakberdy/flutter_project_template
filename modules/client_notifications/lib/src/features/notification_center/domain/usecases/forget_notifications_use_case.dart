import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache_repository.dart';
import 'package:core/core.dart';
import 'package:injectable/injectable.dart';

/// Deletes the notifications kept on the device. The app calls it when nobody
/// is signed in any more, when another user takes over and when an account
/// deletion is requested.
@lazySingleton
class ForgetNotificationsUseCase extends UseCase<void, NoParams> {
  ForgetNotificationsUseCase(this._cache);

  final NotificationCacheRepository _cache;

  @override
  FutureEither<void> call(NoParams params) => _cache.clear();
}
