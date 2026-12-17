import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_photos/domain/entities/photo_kind.dart';
import 'package:client_profile/src/features/profile_photos/domain/failures/photo_access_denied_failure.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/change_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/describe_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/remove_photo_use_case.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/restore_photo_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'profile_photos_bloc.freezed.dart';
part 'profile_photos_event.dart';
part 'profile_photos_state.dart';

/// The avatar and the cover of the own profile (BRQ-02 S9): change,
/// describe, remove with undo. Maps events to states; each event calls one
/// use case. One action at a time: a tap while one runs is dropped.
@injectable
class ProfilePhotosBloc extends Bloc<ProfilePhotosEvent, ProfilePhotosState> {
  ProfilePhotosBloc(
    this._change,
    this._describe,
    this._remove,
    this._restore,
    this._openSettings,
  ) : super(const ProfilePhotosState()) {
    on<_ChangeRequested>(_onChange, transformer: droppable());
    // Progress arrives while the change runs: its own, concurrent handler.
    on<_Progressed>((event, emit) {
      if (state.uploading != null) {
        emit(state.copyWith(progress: event.progress));
      }
    });
    on<_RemoveRequested>(_onRemove, transformer: droppable());
    on<_UndoRequested>(_onUndo, transformer: droppable());
    on<_DescribeRequested>(_onDescribe, transformer: droppable());
    on<_SettingsRequested>((event, emit) => _openSettings(const NoParams()));
  }

  final ChangePhotoUseCase _change;
  final DescribePhotoUseCase _describe;
  final RemovePhotoUseCase _remove;
  final RestorePhotoUseCase _restore;
  final OpenAppSettingsUseCase _openSettings;

  ProfilePhotosState _withOutcome(
    ProfilePhotosState base,
    PhotoOutcome outcome,
  ) => base.copyWith(outcome: outcome, outcomeSerial: base.outcomeSerial + 1);

  Future<void> _onChange(
    _ChangeRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    emit(state.copyWith(uploading: event.kind, progress: null));
    final result = await _change(
      ChangePhotoParams(
        kind: event.kind,
        editorTitle: event.editorTitle,
        onProgress: (progress) {
          if (!isClosed) add(ProfilePhotosEvent.progressed(progress));
        },
      ),
    );
    final idle = state.copyWith(uploading: null, progress: null);
    result.fold(
      (failure) => emit(
        _withOutcome(
          idle,
          failure is PhotoAccessDeniedFailure
              ? const PhotoOutcome.accessDenied()
              : PhotoOutcome.failed(failure),
        ),
      ),
      (outcome) => emit(
        outcome == PhotoChangeOutcome.changed
            ? _withOutcome(
                idle.copyWith(hidden: {...idle.hidden}..remove(event.kind)),
                PhotoOutcome.updated(event.kind),
              )
            : idle,
      ),
    );
  }

  Future<void> _onRemove(
    _RemoveRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    // The photo goes at once; a failure brings it back.
    emit(state.copyWith(hidden: {...state.hidden, event.kind}));
    final result = await _remove(event.kind);
    result.fold(
      (failure) => emit(
        _withOutcome(
          state.copyWith(hidden: {...state.hidden}..remove(event.kind)),
          PhotoOutcome.failed(failure),
        ),
      ),
      (_) => emit(
        _withOutcome(state, PhotoOutcome.removed(event.kind, event.mediaId)),
      ),
    );
  }

  Future<void> _onUndo(
    _UndoRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    final result = await _restore(
      RestorePhotoParams(kind: event.kind, mediaId: event.mediaId),
    );
    result.fold(
      (failure) => emit(_withOutcome(state, PhotoOutcome.failed(failure))),
      (_) =>
          emit(state.copyWith(hidden: {...state.hidden}..remove(event.kind))),
    );
  }

  Future<void> _onDescribe(
    _DescribeRequested event,
    Emitter<ProfilePhotosState> emit,
  ) async {
    emit(state.copyWith(describing: true));
    final result = await _describe(
      DescribePhotoParams(mediaId: event.mediaId, text: event.text),
    );
    emit(
      _withOutcome(
        state.copyWith(describing: false),
        result.fold(PhotoOutcome.failed, (_) => const PhotoOutcome.described()),
      ),
    );
  }
}
