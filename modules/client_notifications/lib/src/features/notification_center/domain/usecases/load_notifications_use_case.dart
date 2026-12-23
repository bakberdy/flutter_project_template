import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_reading.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache_repository.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

class LoadNotificationsParams extends Equatable {
  const LoadNotificationsParams({
    required this.userId,
    required this.languageCode,
  });

  final String userId;
  final String languageCode;

  @override
  List<Object?> get props => [userId, languageCode];
}

/// Reads the first page of the notification center, newest first. It is kept
/// on the device; when the data source cannot be reached the kept page is
/// returned, marked [NotificationList.fromCache]. A page that arrives after its
/// user signed out is not kept. It also reads the count for the Notifications
/// tab badge.
@lazySingleton
class LoadNotificationsUseCase
    extends UseCase<NotificationReading, LoadNotificationsParams> {
  const LoadNotificationsUseCase(this._repository, this._cache, this._users);

  final NotificationRepository _repository;
  final NotificationCacheRepository _cache;
  final UserRepository _users;

  @override
  FutureEither<NotificationReading> call(LoadNotificationsParams params) async {
    final result = await _repository.page(languageCode: params.languageCode);
    final page = result.fold<NotificationList?>((_) => null, (v) => v);
    if (page != null) {
      final saved = (await _users.savedUser()).getOrElse(() => null);
      if (saved?.id == params.userId) {
        // A cache that cannot be written only costs the offline copy.
        await _cache.write(params.userId, page.items);
      }
      final unread = await _repository.unreadCount();
      return Right((list: page, unread: unread.toOption().toNullable()));
    }
    final kept = (await _cache.read(params.userId)).getOrElse(() => null);
    if (kept != null) {
      return Right((
        list: NotificationList(items: kept, fromCache: true),
        unread: null,
      ));
    }
    return result.map((page) => (list: page, unread: null));
  }
}
