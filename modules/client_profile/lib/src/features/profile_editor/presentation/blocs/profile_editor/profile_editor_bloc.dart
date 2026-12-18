import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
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
  ProfileEditorBloc(this._load, this._save)
    : super(const ProfileEditorState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_NameChanged>(_onNameChanged);
    // A second tap while the request runs is dropped.
    on<_Saved>(_onSaved, transformer: droppable());
  }

  final LoadProfileEditorUseCase _load;
  final SaveProfileUseCase _save;

  /// A change after a failed save clears the failure.
  void _onNameChanged(_NameChanged event, Emitter<ProfileEditorState> emit) {
    final draft = state.draft;
    if (draft == null || state.saveStatus.isLoading) return;
    emit(
      state.copyWith(
        draft: draft.copyWith(displayName: event.name),
        saveStatus: const StateStatus.initial(),
      ),
    );
  }

  Future<void> _onStarted(
    _Started event,
    Emitter<ProfileEditorState> emit,
  ) async {
    emit(state.copyWith(loadStatus: const StateStatus.loading()));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          loadFailure: failure,
        ),
      ),
      (EditableProfile profile) => emit(
        ProfileEditorState(
          loadStatus: const StateStatus.success(),
          saved: profile,
          draft: profile,
        ),
      ),
    );
  }

  Future<void> _onSaved(_Saved event, Emitter<ProfileEditorState> emit) async {
    final draft = state.draft;
    if (state.saved == null || draft == null) return;
    emit(state.copyWith(saveStatus: const StateStatus.loading()));
    final result = await _save(draft);
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: StateStatus.error(failure))),
      (saved) => emit(
        state.copyWith(
          saved: saved,
          draft: saved,
          saveStatus: const StateStatus.success(),
        ),
      ),
    );
  }
}
