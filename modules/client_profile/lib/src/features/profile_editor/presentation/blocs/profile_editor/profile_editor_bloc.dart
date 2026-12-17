import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/editable_profile.dart';
import 'package:client_profile/src/features/profile_editor/domain/entities/profile_editor_data.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/load_profile_editor_use_case.dart';
import 'package:client_profile/src/features/profile_editor/domain/usecases/save_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_editor_bloc.freezed.dart';
part 'profile_editor_event.dart';
part 'profile_editor_state.dart';

/// The profile editor (BRQ-02 S4.1, R14): name, interests, languages and
/// city. Maps events to states; loading and saving each call one use case.
@injectable
class ProfileEditorBloc extends Bloc<ProfileEditorEvent, ProfileEditorState> {
  ProfileEditorBloc(this._load, this._save)
    : super(const ProfileEditorState()) {
    on<_Started>(_onStarted, transformer: droppable());
    on<_NameChanged>(
      (event, emit) => _edit(emit, (p) => p.copyWith(displayName: event.name)),
    );
    on<_InterestToggled>(
      (event, emit) => _edit(
        emit,
        (p) => p.copyWith(
          interestIds: _toggled(p.interestIds, event.id, event.selected),
        ),
      ),
    );
    on<_LanguageToggled>(
      (event, emit) => _edit(
        emit,
        (p) => p.copyWith(
          languages: _toggled(p.languages, event.code, event.selected),
        ),
      ),
    );
    on<_CityChanged>(
      (event, emit) => _edit(emit, (p) => p.copyWith(cityId: event.cityId)),
    );
    // A second tap while the request runs is dropped.
    on<_Saved>(_onSaved, transformer: droppable());
  }

  final LoadProfileEditorUseCase _load;
  final SaveProfileUseCase _save;

  static List<String> _toggled(List<String> list, String item, bool on) => [
    for (final existing in list)
      if (existing != item) existing,
    if (on) item,
  ];

  /// A change after a failed save clears the failure.
  void _edit(
    Emitter<ProfileEditorState> emit,
    EditableProfile Function(EditableProfile) change,
  ) {
    final draft = state.draft;
    if (draft == null || state.saveStatus.isLoading) return;
    emit(
      state.copyWith(
        draft: change(draft),
        saveStatus: const StateStatus.initial(),
      ),
    );
  }

  Future<void> _onStarted(
    _Started event,
    Emitter<ProfileEditorState> emit,
  ) async {
    emit(state.copyWith(loadStatus: const StateStatus.loading()));
    final result = await _load(event.languageCode);
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          loadFailure: failure,
        ),
      ),
      (ProfileEditorData data) => emit(
        ProfileEditorState(
          loadStatus: const StateStatus.success(),
          data: data,
          draft: data.profile,
        ),
      ),
    );
  }

  Future<void> _onSaved(_Saved event, Emitter<ProfileEditorState> emit) async {
    final data = state.data;
    final draft = state.draft;
    if (data == null || draft == null) return;
    emit(state.copyWith(saveStatus: const StateStatus.loading()));
    final result = await _save(draft);
    result.fold(
      (failure) => emit(state.copyWith(saveStatus: StateStatus.error(failure))),
      (saved) => emit(
        state.copyWith(
          data: ProfileEditorData(
            profile: saved,
            categories: data.categories,
            cities: data.cities,
          ),
          draft: saved,
          saveStatus: const StateStatus.success(),
        ),
      ),
    );
  }
}
