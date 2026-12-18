import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/common/domain/entities/notification_kind.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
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
    on<NotificationSettingsStarted>(_onStarted, transformer: restartable());
    on<NotificationKindToggled>(_onKindToggled, transformer: sequential());
    on<NotificationSettingsNoticeShown>(
      (event, emit) => emit(state.copyWith(clearFailure: true)),
    );
  }

  final LoadNotificationSettingsUseCase _load;
  final SetNotificationKindUseCase _setKind;

  Future<void> _onStarted(
    NotificationSettingsStarted event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    // A retry keeps the load failure, so the error stays on screen (its
    // Retry button shows the loading state) until the answer replaces it.
    emit(NotificationSettingsState(loadFailure: state.loadFailure));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        NotificationSettingsState(
          status: NotificationSettingsStatus.failed,
          loadFailure: failure,
        ),
      ),
      (settings) => emit(
        NotificationSettingsState(
          status: NotificationSettingsStatus.ready,
          settings: settings,
        ),
      ),
    );
  }

  Future<void> _onKindToggled(
    NotificationKindToggled event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    if (state.settings == null) return;
    final kind = event.setting.kind;
    emit(state.copyWith(saving: {...state.saving, kind}));
    final result = await _setKind(
      SetNotificationKindParams(
        setting: event.setting,
        enabled: event.enabled,
      ),
    );
    final saving = {...state.saving}..remove(kind);
    result.fold(
      (failure) => emit(state.copyWith(saving: saving, failure: failure)),
      (settings) => emit(state.copyWith(saving: saving, settings: settings)),
    );
  }
}
