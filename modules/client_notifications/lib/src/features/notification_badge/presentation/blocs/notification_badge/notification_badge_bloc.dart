import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/features/notification_badge/domain/usecases/refresh_notification_badge_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'notification_badge_bloc.freezed.dart';
part 'notification_badge_event.dart';
part 'notification_badge_state.dart';

/// The unread items of the notification center, for the Notifications tab
/// badge. A newer count or a sign-out replaces a read that still runs.
@injectable
class NotificationBadgeBloc
    extends Bloc<NotificationBadgeEvent, NotificationBadgeState> {
  NotificationBadgeBloc(this._refresh) : super(const NotificationBadgeState()) {
    on<NotificationBadgeEvent>(_onEvent, transformer: restartable());
  }

  final RefreshNotificationBadgeUseCase _refresh;

  Future<void> _onEvent(
    NotificationBadgeEvent event,
    Emitter<NotificationBadgeState> emit,
  ) async {
    switch (event) {
      case _RefreshRequested():
        final result = await _refresh(const NoParams());
        // A failed read keeps the last count.
        result.fold((_) {}, (unread) => emit(state.copyWith(unread: unread)));
      case _CountRead(:final unread):
        emit(state.copyWith(unread: unread));
      case _Cleared():
        emit(state.copyWith(unread: 0));
    }
  }
}
