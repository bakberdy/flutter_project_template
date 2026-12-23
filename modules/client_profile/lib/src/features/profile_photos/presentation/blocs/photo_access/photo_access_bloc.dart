import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/profile_photos/domain/usecases/open_app_settings_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'photo_access_bloc.freezed.dart';
part 'photo_access_event.dart';
part 'photo_access_state.dart';

/// The denied-access state: opens the system settings of the app.
@injectable
class PhotoAccessBloc extends Bloc<PhotoAccessEvent, PhotoAccessState> {
  PhotoAccessBloc(this._openSettings) : super(const PhotoAccessState()) {
    on<_SettingsPressed>(_onSettingsPressed, transformer: droppable());
  }

  final OpenAppSettingsUseCase _openSettings;

  Future<void> _onSettingsPressed(
    _SettingsPressed event,
    Emitter<PhotoAccessState> emit,
  ) async {
    emit(
      const PhotoAccessState(
        status: StateStatus.loading(),
        settingsButton: ButtonStatus.loading,
      ),
    );
    final result = await _openSettings(const NoParams());
    emit(
      PhotoAccessState(
        status: result.fold(
          StateStatus.error,
          (_) => const StateStatus.success(),
        ),
      ),
    );
  }
}
