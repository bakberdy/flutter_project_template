import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_notice.dart';
import 'package:client_auth/src/features/app_update/domain/entities/maintenance_window.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/dismiss_maintenance_banner_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/load_maintenance_use_case.dart';
import 'package:client_auth/src/features/app_update/domain/usecases/resolve_outage_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'maintenance_bloc.freezed.dart';
part 'maintenance_event.dart';
part 'maintenance_state.dart';

/// Planned maintenance (BRQ-01 S9 step 5, R19, AC23): a dismissible banner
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
    final result = await _load(const LoadMaintenanceParams());
    result.fold((_) {}, (notice) => _apply(emit, notice));
  }

  void _apply(Emitter<MaintenanceState> emit, MaintenanceNotice notice) {
    // A read that reached the server means it is up again; and a window
    // that is over has nothing to block.
    emit(
      state.copyWith(
        notice: notice,
        blocking: false,
        window: _load.window,
        retrying: false,
      ),
    );
  }

  Future<void> _onDismissed(
    _Dismissed event,
    Emitter<MaintenanceState> emit,
  ) async {
    final notice = state.notice;
    if (notice is! MaintenanceNoticeBanner) return;
    emit(state.copyWith(notice: const MaintenanceNotice.none()));
    await _dismiss(notice.window);
  }

  Future<void> _onServiceUnavailable(
    _ServiceUnavailable event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (state.blocking) return;
    final result = await _resolveOutage(const NoParams());
    final active = result.getOrElse(() => false);
    if (!active) return;
    emit(state.copyWith(blocking: true, window: _load.window));
  }

  Future<void> _onRetry(
    _RetryRequested event,
    Emitter<MaintenanceState> emit,
  ) async {
    if (!state.blocking) return;
    emit(state.copyWith(retrying: true));
    final result = await _load(const LoadMaintenanceParams(force: true));
    result.fold(
      // Still down inside the window: the state stays.
      (_) => emit(state.copyWith(retrying: false)),
      (notice) => _apply(emit, notice),
    );
  }
}
