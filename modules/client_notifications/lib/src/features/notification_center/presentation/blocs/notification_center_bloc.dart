import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/app_notification.dart';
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
    @factoryParam this.userId,
    this._load,
    this._open,
    this._markAll,
  ) : super(const NotificationCenterState()) {
    on<NotificationCenterStarted>(_onStarted, transformer: restartable());
    on<NotificationNextPageRequested>(_onNextPage, transformer: droppable());
    on<NotificationTapped>(_onTapped, transformer: droppable());
    on<NotificationsMarkAllPressed>(_onMarkAll, transformer: droppable());
    on<NotificationOpenHandled>(
      (event, emit) => emit(state.copyWith(clearOpening: true)),
    );
    on<NotificationMarkAllNoticeShown>(
      (event, emit) => emit(state.copyWith(markAllFailed: false)),
    );
  }

  final String userId;
  final LoadNotificationsUseCase _load;
  final OpenNotificationUseCase _open;
  final MarkAllNotificationsReadUseCase _markAll;

  Future<void> _onStarted(
    NotificationCenterStarted event,
    Emitter<NotificationCenterState> emit,
  ) async {
    if (state.status == NotificationCenterStatus.failed) {
      // A retry keeps the error on screen (its Retry button shows the
      // loading state) until the answer replaces it.
      emit(state.copyWith(status: NotificationCenterStatus.loading));
    } else if (state.items.isEmpty && !event.silent) {
      emit(const NotificationCenterState());
    }
    final keepOnFailure =
        event.silent && state.status == NotificationCenterStatus.ready;
    final result = await _load(
      LoadNotificationsParams(userId: userId, languageCode: event.languageCode),
    );
    result.fold(
      (failure) {
        if (keepOnFailure) return;
        emit(
          state.copyWith(
            status: NotificationCenterStatus.failed,
            failure: failure,
          ),
        );
      },
      (list) => emit(
        state.copyWith(
          status: NotificationCenterStatus.ready,
          items: list.items,
          nextCursor: list.nextCursor,
          clearNextCursor: list.nextCursor == null,
          loadingMore: false,
          loadMoreFailed: false,
          fromCache: list.fromCache,
        ),
      ),
    );
  }

  Future<void> _onNextPage(
    NotificationNextPageRequested event,
    Emitter<NotificationCenterState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (cursor == null ||
        state.status != NotificationCenterStatus.ready ||
        state.fromCache) {
      return;
    }
    emit(state.copyWith(loadingMore: true, loadMoreFailed: false));
    final result = await _load(
      LoadNotificationsParams(
        userId: userId,
        languageCode: event.languageCode,
        cursor: cursor,
      ),
    );
    result.fold(
      (_) => emit(state.copyWith(loadingMore: false, loadMoreFailed: true)),
      (list) => emit(
        state.copyWith(
          items: [...state.items, ...list.items],
          nextCursor: list.nextCursor,
          clearNextCursor: list.nextCursor == null,
          loadingMore: false,
        ),
      ),
    );
  }

  Future<void> _onTapped(
    NotificationTapped event,
    Emitter<NotificationCenterState> emit,
  ) async {
    final tapped = event.notification;
    final result = await _open(tapped);
    emit(
      state.copyWith(
        items: [
          for (final item in state.items)
            if (item.id == tapped.id) item.asRead() else item,
        ],
        opening: result.fold((_) => null, (path) => path),
      ),
    );
  }

  Future<void> _onMarkAll(
    NotificationsMarkAllPressed event,
    Emitter<NotificationCenterState> emit,
  ) async {
    emit(state.copyWith(markingAll: true));
    final result = await _markAll(const NoParams());
    result.fold(
      (_) => emit(state.copyWith(markingAll: false, markAllFailed: true)),
      (_) => emit(
        state.copyWith(
          markingAll: false,
          items: [for (final item in state.items) item.asRead()],
        ),
      ),
    );
  }
}
