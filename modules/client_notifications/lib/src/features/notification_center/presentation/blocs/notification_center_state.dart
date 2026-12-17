part of 'notification_center_bloc.dart';

enum NotificationCenterStatus { loading, ready, failed }

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.status = NotificationCenterStatus.loading,
    this.items = const [],
    this.fromCache = false,
    this.failure,
    this.opening,
    this.markingAll = false,
    this.markAllFailed = false,
  });

  final NotificationCenterStatus status;

  /// Newest first.
  final List<AppNotification> items;

  /// The list is the copy kept on the device (BRQ-10 A9).
  final bool fromCache;
  final Failure? failure;

  /// The screen a tap opens, once.
  final String? opening;

  /// "Mark all as read" is on its way.
  final bool markingAll;

  /// "Mark all as read" failed; shown once.
  final bool markAllFailed;

  NotificationCenterState copyWith({
    NotificationCenterStatus? status,
    List<AppNotification>? items,
    bool? fromCache,
    Failure? failure,
    String? opening,
    bool clearOpening = false,
    bool? markingAll,
    bool? markAllFailed,
  }) => NotificationCenterState(
    status: status ?? this.status,
    items: items ?? this.items,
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
    fromCache,
    failure,
    opening,
    markingAll,
    markAllFailed,
  ];
}
