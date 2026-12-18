part of 'notification_center_bloc.dart';

enum NotificationCenterStatus { loading, ready, failed }

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.status = NotificationCenterStatus.loading,
    this.items = const [],
    this.nextCursor,
    this.loadingMore = false,
    this.loadMoreFailed = false,
    this.fromCache = false,
    this.failure,
    this.opening,
    this.markingAll = false,
    this.markAllFailed = false,
  });

  final NotificationCenterStatus status;

  /// Newest first, every page read so far.
  final List<AppNotification> items;

  /// The cursor of the next page; null when every page was read.
  final String? nextCursor;

  /// The next page is on its way.
  final bool loadingMore;

  /// The last read of the next page failed; the list stays as it was.
  final bool loadMoreFailed;

  /// The list is the copy kept on the device.
  final bool fromCache;
  final Failure? failure;

  /// The screen a tap opens, once.
  final String? opening;

  /// "Read all" is on its way.
  final bool markingAll;

  /// "Read all" failed; shown once.
  final bool markAllFailed;

  NotificationCenterState copyWith({
    NotificationCenterStatus? status,
    List<AppNotification>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? loadingMore,
    bool? loadMoreFailed,
    bool? fromCache,
    Failure? failure,
    String? opening,
    bool clearOpening = false,
    bool? markingAll,
    bool? markAllFailed,
  }) => NotificationCenterState(
    status: status ?? this.status,
    items: items ?? this.items,
    nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
    loadingMore: loadingMore ?? this.loadingMore,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    fromCache: fromCache ?? this.fromCache,
    failure: status == NotificationCenterStatus.ready
        ? null
        : failure ?? this.failure,
    opening: clearOpening ? null : opening ?? this.opening,
    markingAll: markingAll ?? this.markingAll,
    markAllFailed: markAllFailed ?? this.markAllFailed,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    loadingMore,
    loadMoreFailed,
    fromCache,
    failure,
    opening,
    markingAll,
    markAllFailed,
  ];
}
