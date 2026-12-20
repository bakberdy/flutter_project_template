import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_outcome.dart';
import 'package:client_profile/src/features/profile_photos/domain/repositories/profile_photos_repository.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_photos_bloc.freezed.dart';
part 'profile_photos_event.dart';
part 'profile_photos_state.dart';

/// The avatar of the own profile: change and remove. Maps events to states;
/// each event calls one use case. One action at a time: a tap while one runs
/// is dropped.
@injectable
class ProfilePhotosBloc extends Bloc<ProfilePhotosEvent, ProfilePhotosState> {
  ProfilePhotosBloc(this._change, this._remove, this._openSettings)
    : super(const ProfilePhotosState()) {
    on<_ChangeRequested>(_onChange, transformer: droppable());
    // Progress arrives while the change runs: its own, concurrent handler.
    on<_Progressed>((event, emit) {
      if (state.changeButton.isLoading) {
        emit(state.copyWith(progress: event.progress));
      }
    });
    on<_RemoveRequested>(_onRemove, transformer: droppable());
    on<_SettingsRequested>((event, emit) => _openSettings(const NoParams()));
  }

  final ChangePhotoUseCase _change;
  final RemovePhotoUseCase _remove;
  final OpenAppSettingsUseCase _openSettings;

  ProfilePhotosState _withOutcome(
    PhotoOutcome outcome, {
    required bool hiddenBefore,
  }) => state.copyWith(
    hidden: outcome.hidesPhoto(before: hiddenBefore),
    outcome: outcome,
    outcomeSerial: state.outcomeSerial + 1,
  );

  Future<void> _onChange(
    _ChangeRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    // One action at a time: Remove waits.
    emit(
      state.copyWith(
        changeButton: ButtonStatus.loading,
        removeButton: ButtonStatus.disabled,
        progress: null,
      ),
    );
    final result = await _change(
      ChangePhotoParams(
        source: event.source,
        editorTitle: event.editorTitle,
        onProgress: (progress) {
          if (!isClosed) add(ProfilePhotosEvent.progressed(progress));
        },
      ),
    );
    final outcome = result.fold(PhotoOutcome.failed, (outcome) => outcome);
    emit(
      _withOutcome(
        outcome,
        hiddenBefore: state.hidden,
      ).copyWith(
        changeButton: ButtonStatus.enabled,
        removeButton: ButtonStatus.enabled,
        progress: null,
      ),
    );
  }

  Future<void> _onRemove(
    _RemoveRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    final hiddenBefore = state.hidden;
    // The photo goes at once; a failure brings it back.
    emit(
      state.copyWith(
        hidden: true,
        removeButton: ButtonStatus.loading,
        changeButton: ButtonStatus.disabled,
      ),
    );
    final result = await _remove(const NoParams());
    final outcome = result.fold(
      PhotoOutcome.failed,
      (_) => const PhotoOutcome.removed(),
    );
    emit(
      _withOutcome(
        outcome,
        hiddenBefore: hiddenBefore,
      ).copyWith(
        removeButton: ButtonStatus.enabled,
        changeButton: ButtonStatus.enabled,
      ),
    );
  }
}
