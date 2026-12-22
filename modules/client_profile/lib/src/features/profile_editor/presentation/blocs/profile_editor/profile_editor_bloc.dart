import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/failures/display_name_failure.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/update_profile_draft_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_editor_bloc.freezed.dart';
part 'profile_editor_event.dart';
part 'profile_editor_state.dart';

/// The profile editor: the display name. Maps events to states; loading and
/// saving each call one use case.
@injectable
class ProfileEditorBloc extends Bloc<ProfileEditorEvent, ProfileEditorState> {
  ProfileEditorBloc(this._load, this._save, this._updateDraft)
    : super(const ProfileEditorState()) {
    on<_Started>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(status: const StateStatus.loading())),
      transformer: droppable(),
    );
    on<_Retried>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(retryButton: ButtonStatus.loading)),
      transformer: droppable(),
    );
    on<_NameChanged>(_onNameChanged);
    // A second tap while the request runs is dropped.
    on<_Saved>(_onSaved, transformer: droppable());
  }

  final LoadProfileEditorUseCase _load;
  final SaveProfileUseCase _save;
  final UpdateProfileDraftUseCase _updateDraft;

  /// A change after a failed save clears the failure.
  Future<void> _onNameChanged(
    _NameChanged event,
    Emitter<ProfileEditorState> emit,
  ) async {
    final saved = state.saved;
    final draft = state.draft;
    if (saved == null || draft == null || state.saveButton.isLoading) return;
    final result = await _updateDraft(
      UpdateProfileDraftParams(saved: saved, draft: draft, name: event.name),
    );
    result.fold(
      (_) {},
      (updated) => emit(
        state.copyWith(
          draft: updated.value,
          name: FieldState(value: event.name, isDirty: true),
          leaveFreely: !updated.dirty,
          saveButton: ButtonStatus.fromEnabled(enabled: updated.dirty),
          status: const StateStatus.success(),
        ),
      ),
    );
  }

  Future<void> _onLoad(
    Emitter<ProfileEditorState> emit,
    ProfileEditorState loading,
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
      (EditableProfile profile) => emit(
        ProfileEditorState(
          status: const StateStatus.success(),
          saved: profile,
          draft: profile,
          name: FieldState(value: profile.displayName),
        ),
      ),
    );
  }

  Future<void> _onSaved(_Saved event, Emitter<ProfileEditorState> emit) async {
    final draft = state.draft;
    if (draft == null || !state.saveButton.isEnabled) return;
    emit(state.copyWith(saveButton: ButtonStatus.loading, leaveFreely: true));
    final result = await _save(draft);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          saveButton: ButtonStatus.enabled,
          leaveFreely: false,
          // A rejected name shows under its field.
          name: switch (failure) {
            DisplayNameFailure() => state.name.copyWith(
              status: FieldStatus.invalid,
              failure: failure,
            ),
            _ => state.name,
          },
        ),
      ),
      (saved) => emit(
        state.copyWith(
          saved: saved,
          draft: saved,
          name: FieldState(value: saved.displayName),
          leaveFreely: true,
          saveButton: ButtonStatus.disabled,
          status: const StateStatus.success(),
        ),
      ),
    );
  }
}
