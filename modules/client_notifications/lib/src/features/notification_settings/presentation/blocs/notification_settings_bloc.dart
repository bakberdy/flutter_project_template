import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting_list.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_kind_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'notification_settings_event.dart';
part 'notification_settings_state.dart';

/// The notification settings. Each event calls one use case; a failed change
/// keeps the previous value and shows a snackbar.
@injectable
class NotificationSettingsBloc
    extends Bloc<NotificationSettingsEvent, NotificationSettingsState> {
  NotificationSettingsBloc(this._load, this._setKind)
    : super(const NotificationSettingsState()) {
    on<NotificationSettingsStarted>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(status: const StateStatus.loading())),
      transformer: restartable(),
    );
    on<NotificationSettingsRetried>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(retryButton: ButtonStatus.loading)),
      transformer: restartable(),
    );
    on<NotificationKindToggled>(_onKindToggled, transformer: sequential());
    on<NotificationSettingsNoticeShown>(
      (event, emit) => emit(state.copyWith(clearFailure: true)),
    );
  }

  final LoadNotificationSettingsUseCase _load;
  final SetNotificationKindUseCase _setKind;

  Future<void> _onLoad(
    Emitter<NotificationSettingsState> emit,
    NotificationSettingsState loading,
  ) async {
    emit(loading);
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (settings) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          settings: settings,
          retryButton: ButtonStatus.enabled,
          toggleButtons: {
            for (final setting in settings.optional)
              setting.kind: ButtonStatus.enabled,
          },
        ),
      ),
    );
  }

  Future<void> _onKindToggled(
    NotificationKindToggled event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final kind = event.setting.kind;
    emit(
      state.copyWith(
        toggleButtons: {...state.toggleButtons, kind: ButtonStatus.loading},
      ),
    );
    final result = await _setKind(
      SetNotificationKindParams(
        setting: event.setting,
        enabled: event.enabled,
      ),
    );
    final toggleButtons = {...state.toggleButtons, kind: ButtonStatus.enabled};
    result.fold(
      (failure) => emit(
        state.copyWith(toggleButtons: toggleButtons, failure: failure),
      ),
      (settings) => emit(
        state.copyWith(toggleButtons: toggleButtons, settings: settings),
      ),
    );
  }
}
