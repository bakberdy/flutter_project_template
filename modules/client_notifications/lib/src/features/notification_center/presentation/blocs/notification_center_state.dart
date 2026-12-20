part of 'notification_center_bloc.dart';

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.status = const StateStatus.initial(),
    this.list = const NotificationList(items: []),
    this.nextPageStatus = const StateStatus.initial(),
    this.retryButton = ButtonStatus.enabled,
    this.markAllButton = ButtonStatus.disabled,
    this.markAllFailure,
    this.opening,
  });

  /// The first page. An error keeps its failure while Retry runs.
  final StateStatus status;

  /// Newest first, every page read so far.
  final NotificationList list;

  /// The read of the next page; a failure leaves the list as it was.
  final StateStatus nextPageStatus;

  /// Retry on the load error.
  final ButtonStatus retryButton;

  /// "Read all": enabled while some item is unread.
  final ButtonStatus markAllButton;

  /// A failed "Read all", shown once.
  final Failure? markAllFailure;

  /// The screen a tap opens, once.
  final String? opening;

  NotificationCenterState copyWith({
    StateStatus? status,
    NotificationList? list,
    StateStatus? nextPageStatus,
    ButtonStatus? retryButton,
    ButtonStatus? markAllButton,
    Failure? markAllFailure,
    bool clearMarkAllFailure = false,
    String? opening,
    bool clearOpening = false,
  }) => NotificationCenterState(
    status: status ?? this.status,
    list: list ?? this.list,
    nextPageStatus: nextPageStatus ?? this.nextPageStatus,
    retryButton: retryButton ?? this.retryButton,
    markAllButton: markAllButton ?? this.markAllButton,
    markAllFailure: clearMarkAllFailure
        ? null
        : markAllFailure ?? this.markAllFailure,
    opening: clearOpening ? null : opening ?? this.opening,
  );

  @override
  List<Object?> get props => [
    status,
    list,
    nextPageStatus,
    retryButton,
    markAllButton,
    markAllFailure,
    opening,
  ];
}
