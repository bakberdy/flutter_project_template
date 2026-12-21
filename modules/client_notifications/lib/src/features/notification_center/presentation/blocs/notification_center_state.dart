part of 'notification_center_bloc.dart';

class NotificationCenterState extends Equatable {
  const NotificationCenterState({
    this.status = const StateStatus.initial(),
    this.list = const NotificationList(items: []),
    this.nextPageStatus = const StateStatus.initial(),
    this.nextPageButton = ButtonStatus.disabled,
    this.loadMoreButton = ButtonStatus.enabled,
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

  /// Reading the next page as the end of the list comes into view: enabled
  /// while a next page can be read, loading while it is, disabled after a
  /// failure until "Load more" is pressed.
  final ButtonStatus nextPageButton;

  /// "Load more", shown after the next page failed.
  final ButtonStatus loadMoreButton;

  /// Retry on the load error.
  final ButtonStatus retryButton;

  /// "Read all": enabled while some item is unread.
  final ButtonStatus markAllButton;

  /// A failed "Read all", shown once.
  final Failure? markAllFailure;

  /// The screen a tap opens, once.
  final NotificationTarget? opening;

  NotificationCenterState copyWith({
    StateStatus? status,
    NotificationList? list,
    StateStatus? nextPageStatus,
    ButtonStatus? nextPageButton,
    ButtonStatus? loadMoreButton,
    ButtonStatus? retryButton,
    ButtonStatus? markAllButton,
    Failure? markAllFailure,
    bool clearMarkAllFailure = false,
    NotificationTarget? opening,
    bool clearOpening = false,
  }) => NotificationCenterState(
    status: status ?? this.status,
    list: list ?? this.list,
    nextPageStatus: nextPageStatus ?? this.nextPageStatus,
    nextPageButton: nextPageButton ?? this.nextPageButton,
    loadMoreButton: loadMoreButton ?? this.loadMoreButton,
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
    nextPageButton,
    loadMoreButton,
    retryButton,
    markAllButton,
    markAllFailure,
    opening,
  ];
}
