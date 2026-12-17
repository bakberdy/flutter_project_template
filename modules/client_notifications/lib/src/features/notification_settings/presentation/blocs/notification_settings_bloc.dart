import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_setting.dart';
import 'package:client_notifications/src/features/notification_settings/domain/entities/notification_settings_data.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/load_notification_settings_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_marketing_consent_use_case.dart';
import 'package:client_notifications/src/features/notification_settings/domain/usecases/set_notification_type_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'notification_settings_event.dart';
part 'notification_settings_state.dart';

/// The notification settings (BRQ-10 R1, S2; Story 110.4). Each event calls
/// one use case; a failed change keeps the previous value and shows a
/// snackbar.
@injectable
class NotificationSettingsBloc
    extends Bloc<NotificationSettingsEvent, NotificationSettingsState> {
  NotificationSettingsBloc(this._load, this._setType, this._setMarketing)
    : super(const NotificationSettingsState()) {
    on<NotificationSettingsStarted>(_onStarted, transformer: restartable());
    on<NotificationTypeToggled>(_onTypeToggled, transformer: sequential());
    on<MarketingConsentToggled>(_onMarketing, transformer: droppable());
    on<NotificationSettingsNoticeShown>(
      (event, emit) => emit(state.copyWith(clearFailure: true)),
    );
  }

  final LoadNotificationSettingsUseCase _load;
  final SetNotificationTypeUseCase _setType;
  final SetMarketingConsentUseCase _setMarketing;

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
      (data) => emit(
        NotificationSettingsState(
          status: NotificationSettingsStatus.ready,
          data: data,
        ),
      ),
    );
  }

  Future<void> _onTypeToggled(
    NotificationTypeToggled event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final data = state.data;
    if (data == null) return;
    emit(state.copyWith(saving: {...state.saving, event.setting.key}));
    final result = await _setType(
      SetNotificationTypeParams(setting: event.setting, enabled: event.enabled),
    );
    final saving = {...state.saving}..remove(event.setting.key);
    final current = state.data ?? data;
    result.fold(
      (failure) => emit(state.copyWith(saving: saving, failure: failure)),
      (settings) => emit(
        state.copyWith(
          saving: saving,
          data: settings == null
              ? current
              : NotificationSettingsData(
                  settings: settings,
                  marketing: current.marketing,
                ),
        ),
      ),
    );
  }

  Future<void> _onMarketing(
    MarketingConsentToggled event,
    Emitter<NotificationSettingsState> emit,
  ) async {
    final data = state.data;
    if (data == null) return;
    emit(state.copyWith(savingMarketing: true));
    final result = await _setMarketing(event.granted);
    final current = state.data ?? data;
    result.fold(
      (failure) =>
          emit(state.copyWith(savingMarketing: false, failure: failure)),
      (consent) => emit(
        state.copyWith(
          savingMarketing: false,
          data: NotificationSettingsData(
            settings: current.settings,
            marketing: consent,
          ),
        ),
      ),
    );
  }
}
