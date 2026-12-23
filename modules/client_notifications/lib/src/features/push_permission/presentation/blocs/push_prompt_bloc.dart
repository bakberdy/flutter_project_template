import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_notifications/src/features/push_permission/domain/entities/push_prompt.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/dismiss_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/enable_push_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/get_push_prompt_use_case.dart';
import 'package:client_notifications/src/features/push_permission/domain/usecases/open_push_settings_use_case.dart';
import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'push_prompt_event.dart';
part 'push_prompt_state.dart';

/// The push explanation and the denied banner of the notification center.
/// Each event calls one use case.
@injectable
class PushPromptBloc extends Bloc<PushPromptEvent, PushPromptState> {
  PushPromptBloc(this._get, this._enable, this._dismiss, this._openSettings)
    : super(const PushPromptState()) {
    on<PushPromptChecked>(_onChecked, transformer: restartable());
    on<PushEnablePressed>(_onEnable, transformer: droppable());
    on<PushPromptDismissed>(_onDismissed, transformer: droppable());
    on<PushSettingsPressed>(_onSettings, transformer: droppable());
  }

  final GetPushPromptUseCase _get;
  final EnablePushUseCase _enable;
  final DismissPushPromptUseCase _dismiss;
  final OpenPushSettingsUseCase _openSettings;

  Future<void> _onChecked(
    PushPromptChecked event,
    Emitter<PushPromptState> emit,
  ) async {
    final result = await _get(const NoParams());
    result.fold((_) {}, (prompt) => emit(PushPromptState(prompt: prompt)));
  }

  Future<void> _onEnable(
    PushEnablePressed event,
    Emitter<PushPromptState> emit,
  ) async {
    emit(
      state.copyWith(
        enableButton: ButtonStatus.loading,
        dismissButton: ButtonStatus.disabled,
      ),
    );
    final result = await _enable(const NoParams());
    result.fold((_) {}, (prompt) => emit(PushPromptState(prompt: prompt)));
  }

  Future<void> _onDismissed(
    PushPromptDismissed event,
    Emitter<PushPromptState> emit,
  ) async {
    final prompt = state.prompt;
    emit(const PushPromptState());
    await _dismiss(prompt);
  }

  Future<void> _onSettings(
    PushSettingsPressed event,
    Emitter<PushPromptState> emit,
  ) async {
    emit(
      state.copyWith(
        settingsButton: ButtonStatus.loading,
        clearSettingsFailure: true,
      ),
    );
    final result = await _openSettings(const NoParams());
    emit(
      state.copyWith(
        settingsButton: ButtonStatus.enabled,
        settingsFailure: result.fold((failure) => failure, (_) => null),
      ),
    );
  }
}
