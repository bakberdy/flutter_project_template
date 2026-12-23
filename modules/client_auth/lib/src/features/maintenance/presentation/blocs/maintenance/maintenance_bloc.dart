import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/common/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/maintenance/domain/entities/maintenance_status.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/dismiss_maintenance_banner_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/load_maintenance_use_case.dart';
import 'package:client_auth/src/features/maintenance/domain/usecases/resolve_outage_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'maintenance_bloc.freezed.dart';
part 'maintenance_event.dart';
part 'maintenance_state.dart';

/// Planned maintenance: a dismissible banner
/// and the blocking full-screen state. Each event calls one use case.
@injectable
class MaintenanceBloc extends Bloc<MaintenanceEvent, MaintenanceState> {
  MaintenanceBloc(this._load, this._dismiss, this._resolveOutage)
    : super(const MaintenanceState()) {
    on<_Started>((event, emit) => _check(emit), transformer: sequential());
    on<_Resumed>((event, emit) => _check(emit), transformer: sequential());
    on<_Dismissed>(_onDismissed, transformer: sequential());
    on<_ServiceUnavailable>(_onServiceUnavailable, transformer: droppable());
    on<_RetryRequested>(_onRetry, transformer: droppable());
  }

  final LoadMaintenanceUseCase _load;
  final DismissMaintenanceBannerUseCase _dismiss;
  final ResolveOutageUseCase _resolveOutage;

  /// A failed check changes nothing: the known window and notice stay.
  Future<void> _check(Emitter<MaintenanceState> emit) async {
    final result = await _load(_params());
    result.fold((_) {}, (status) => emit(_show(status)));
  }

  LoadMaintenanceParams _params({bool force = false}) => LoadMaintenanceParams(
    knownWindow: () => state.window,
    dismissedKey: () => state.dismissedKey,
    force: force,
  );

  MaintenanceState _show(MaintenanceStatus status) => state.copyWith(
    notice: status.notice,
    blocking: status.blocking,
    window: status.window,
  );

  Future<void> _onDismissed(
    _Dismissed event,
    Emitter<MaintenanceState> emit,
  ) async {
    final result = await _dismiss(state.notice);
    result.fold(
      (_) {},
      (left) => emit(
        state.copyWith(
          notice: left.notice,
          dismissedKey: left.key ?? state.dismissedKey,
        ),
      ),
    );
  }

  Future<void> _onServiceUnavailable(
    _ServiceUnavailable event,
    Emitter<MaintenanceState> emit,
  ) async {
    final result = await _resolveOutage(
      MaintenanceStatus(
        notice: state.notice,
        blocking: state.blocking,
        window: state.window,
      ),
    );
    result.fold((_) {}, (status) => emit(_show(status)));
  }

  Future<void> _onRetry(
    _RetryRequested event,
    Emitter<MaintenanceState> emit,
  ) async {
    emit(state.copyWith(retryButton: ButtonStatus.loading));
    final result = await _load(_params(force: true));
    result.fold(
      // Still down inside the window: the state stays.
      (_) => emit(state.copyWith(retryButton: ButtonStatus.enabled)),
      (status) =>
          emit(_show(status).copyWith(retryButton: ButtonStatus.enabled)),
    );
  }
}
