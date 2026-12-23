import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update.dart';
import 'package:client_auth/src/features/app_update/domain/entities/app_update_check.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_app_update_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/open_store_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'app_update_bloc.freezed.dart';
part 'app_update_event.dart';
part 'app_update_state.dart';

/// The app-update notice: `none`, an optional banner or the
/// mandatory blocking state. Each event calls one use case.
@injectable
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc(this._load, this._dismiss, this._openStore)
    : super(const AppUpdateState()) {
    on<AppUpdateNoticeEvent>(_onNoticeEvent, transformer: sequential());
    // A second tap while the store is being opened is dropped.
    on<_OpenStoreRequested>(_onOpenStoreRequested, transformer: droppable());
  }

  final LoadAppUpdateUseCase _load;
  final DismissAppUpdateUseCase _dismiss;
  final OpenStoreUseCase _openStore;

  Future<void> _onNoticeEvent(
    AppUpdateNoticeEvent event,
    Emitter<AppUpdateState> emit,
  ) => event is _Dismissed ? _onDismissed(emit) : _check(emit);

  /// A check without an answer changes nothing: no banner and no error.
  Future<void> _check(Emitter<AppUpdateState> emit) async {
    final result = await _load((
      check: state.check,
      dismissedVersion: state.dismissedVersion,
    ));
    result.fold((_) {}, (answer) {
      final update = answer.update;
      // The same answer keeps the "Try again" of a failed store launch.
      if (update == null || update == state.update) {
        return emit(state.copyWith(check: answer.check));
      }
      emit(
        AppUpdateState(
          update: update,
          check: answer.check,
          dismissedVersion: state.dismissedVersion,
        ),
      );
    });
  }

  Future<void> _onDismissed(Emitter<AppUpdateState> emit) async {
    final shown = state.update;
    final result = await _dismiss(shown);
    result.fold((_) {}, (left) {
      if (left.update == shown) return;
      emit(
        AppUpdateState(
          update: left.update,
          check: state.check,
          dismissedVersion: left.version,
        ),
      );
    });
  }

  Future<void> _onOpenStoreRequested(
    _OpenStoreRequested event,
    Emitter<AppUpdateState> emit,
  ) async {
    final update = state.update;
    emit(state.copyWith(updateButton: ButtonStatus.loading));
    final result = await _openStore(update);
    // A check may have changed or cleared the notice meanwhile.
    if (state.update != update) {
      emit(state.copyWith(updateButton: ButtonStatus.enabled));
      return;
    }
    emit(
      state.copyWith(
        storeFailed: result.isLeft(),
        updateButton: ButtonStatus.enabled,
      ),
    );
  }
}
