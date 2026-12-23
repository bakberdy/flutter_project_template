import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/common/domain/entities/notification_target.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_next_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/load_notifications_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/mark_all_notifications_read_use_case.dart';
import 'package:client_notifications/src/features/notification_center/domain/usecases/open_notification_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'notification_center_event.dart';
part 'notification_center_state.dart';

/// The notification center of one signed-in user. Maps events to states; each
/// handler calls one use case.
@injectable
class NotificationCenterBloc
    extends Bloc<NotificationCenterEvent, NotificationCenterState> {
  NotificationCenterBloc(
    @factoryParam String userId,
    this._load,
    this._loadNext,
    this._open,
    this._markAll,
  ) : super(NotificationCenterState(userId: userId)) {
    on<NotificationCenterStarted>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(status: const StateStatus.loading()),
        event.languageCode,
      ),
      transformer: restartable(),
    );
    on<NotificationCenterRefreshed>(
      (event, emit) => _onLoad(
        emit,
        state,
        event.languageCode,
        keepOnFailure: event.silent,
      ),
      transformer: restartable(),
    );
    on<NotificationCenterRetried>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(retryButton: ButtonStatus.loading),
        event.languageCode,
      ),
      transformer: restartable(),
    );
    on<NotificationNextPageRequested>(
      (event, emit) => _onNextPage(
        emit,
        state.copyWith(
          nextPageStatus: const StateStatus.loading(),
          nextPageButton: ButtonStatus.loading,
        ),
        event.languageCode,
      ),
      transformer: droppable(),
    );
    on<NotificationLoadMorePressed>(
      (event, emit) => _onNextPage(
        emit,
        state.copyWith(loadMoreButton: ButtonStatus.loading),
        event.languageCode,
      ),
      transformer: droppable(),
    );
    on<NotificationTapped>(_onTapped, transformer: droppable());
    on<NotificationsMarkAllPressed>(_onMarkAll, transformer: droppable());
    on<NotificationOpenHandled>(
      (event, emit) => emit(state.copyWith(clearOpening: true)),
    );
    on<NotificationMarkAllNoticeShown>(
      (event, emit) => emit(state.copyWith(clearMarkAllFailure: true)),
    );
  }

  final LoadNotificationsUseCase _load;
  final LoadNextNotificationsUseCase _loadNext;
  final OpenNotificationUseCase _open;
  final MarkAllNotificationsReadUseCase _markAll;

  Future<void> _onLoad(
    Emitter<NotificationCenterState> emit,
    NotificationCenterState loading,
    String languageCode, {
    bool keepOnFailure = false,
  }) async {
    emit(loading);
    final result = await _load(
      LoadNotificationsParams(
        userId: state.userId,
        languageCode: languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: keepOnFailure ? state.status : StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (reading) => emit(
        _shown(reading.list, reading.unread).copyWith(
          status: const StateStatus.success(),
          nextPageStatus: const StateStatus.initial(),
          retryButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    Emitter<NotificationCenterState> emit,
    NotificationCenterState loading,
    String languageCode,
  ) async {
    emit(loading);
    final result = await _loadNext(
      LoadNextNotificationsParams(
        shown: state.list,
        languageCode: languageCode,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          nextPageStatus: StateStatus.error(failure),
          nextPageButton: ButtonStatus.disabled,
          loadMoreButton: ButtonStatus.enabled,
        ),
      ),
      (list) => emit(
        _shown(list).copyWith(
          nextPageStatus: const StateStatus.success(),
          loadMoreButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onTapped(
    NotificationTapped event,
    Emitter<NotificationCenterState> emit,
  ) async {
    final result = await _open(
      OpenNotificationParams(shown: state.list, tapped: event.notification),
    );
    result.fold(
      (_) {},
      (opened) => emit(
        _shown(opened.list, opened.unread).copyWith(opening: opened.target),
      ),
    );
  }

  Future<void> _onMarkAll(
    NotificationsMarkAllPressed event,
    Emitter<NotificationCenterState> emit,
  ) async {
    emit(state.copyWith(markAllButton: ButtonStatus.loading));
    final result = await _markAll(state.list);
    result.fold(
      (failure) => emit(
        state.copyWith(
          markAllButton: ButtonStatus.enabled,
          markAllFailure: failure,
        ),
      ),
      (reading) => emit(_shown(reading.list, reading.unread)),
    );
  }

  NotificationCenterState _shown(NotificationList list, [int? unread]) =>
      state.copyWith(
        list: list,
        unread: unread,
        unreadReads: state.unreadReads + (unread == null ? 0 : 1),
        markAllButton: ButtonStatus.fromEnabled(enabled: list.hasUnread),
        nextPageButton: ButtonStatus.fromEnabled(enabled: list.canLoadMore),
      );
}
