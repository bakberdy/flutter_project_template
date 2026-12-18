import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_cache.dart';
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
    this.cursor,
  });

  final String userId;
  final String languageCode;

  /// Null reads the first page; otherwise the cursor of the next page.
  final String? cursor;

  @override
  List<Object?> get props => [userId, languageCode, cursor];
}

/// Reads a page of the notification center, newest first. The first page is
/// kept on the device; when the data source cannot be reached the kept page
/// is returned, marked [NotificationList.fromCache]. Reading the first page
/// also refreshes the Notifications tab badge.
@lazySingleton
class LoadNotificationsUseCase
    extends UseCase<NotificationList, LoadNotificationsParams> {
  LoadNotificationsUseCase(this._repository, this._cache, this._unread);

  final NotificationRepository _repository;
  final NotificationCache _cache;
  final NotificationUnreadTracker _unread;

  @override
  FutureEither<NotificationList> call(LoadNotificationsParams params) async {
    final result = await _repository.page(
      languageCode: params.languageCode,
      cursor: params.cursor,
    );
    if (params.cursor != null) return result;
    final page = result.fold<NotificationList?>((_) => null, (v) => v);
    if (page != null) {
      // A cache that cannot be written only costs the offline copy.
      await _cache.write(params.userId, page.items);
      final count = await _repository.unreadCount();
      count.fold((_) {}, _unread.setCount);
      return Right(page);
    }
    final kept = (await _cache.read(params.userId)).getOrElse(() => null);
    if (kept != null) {
      return Right(NotificationList(items: kept, fromCache: true));
    }
    return result;
  }
}
