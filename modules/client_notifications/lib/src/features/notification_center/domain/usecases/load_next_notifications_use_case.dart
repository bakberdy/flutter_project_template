import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/repositories/notification_repository.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class LoadNextNotificationsParams extends Equatable {
  const LoadNextNotificationsParams({
    required this.shown,
    required this.languageCode,
  });

  /// The list on screen.
  final NotificationList shown;
  final String languageCode;

  @override
  List<Object?> get props => [shown, languageCode];
}

/// Reads the next page and returns the list shown with it added. A list
/// with no next page, or the copy kept on the device, comes back as it is.
@lazySingleton
class LoadNextNotificationsUseCase
    extends UseCase<NotificationList, LoadNextNotificationsParams> {
  LoadNextNotificationsUseCase(this._repository);

  final NotificationRepository _repository;

  @override
  FutureEither<NotificationList> call(
    LoadNextNotificationsParams params,
  ) async {
    final shown = params.shown;
    final cursor = shown.nextCursor;
    if (cursor == null || !shown.canLoadMore) return Right(shown);
    final result = await _repository.page(
      languageCode: params.languageCode,
      cursor: cursor,
    );
    return result.map(
      (page) => NotificationList(
        items: [...shown.items, ...page.items],
        nextCursor: page.nextCursor,
      ),
    );
  }
}
