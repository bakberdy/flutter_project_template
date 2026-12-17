import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/open_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'data_export_bloc.freezed.dart';
part 'data_export_event.dart';
part 'data_export_state.dart';

/// "Download my data" (BRQ-02 S6, A10, A12, R8): the status of the export,
/// a request, the refresh and the download. Maps events to states; each event
/// calls one use case. One action at a time.
@injectable
class DataExportBloc extends Bloc<DataExportEvent, DataExportState> {
  DataExportBloc(this._load, this._request, this._open)
    : super(const DataExportState()) {
    on<_Started>(_onStarted, transformer: restartable());
    on<_Refreshed>(_onRefreshed, transformer: droppable());
    on<_Requested>(_onRequested, transformer: droppable());
    on<_DownloadRequested>(_onDownload, transformer: droppable());
  }

  final LoadDataExportUseCase _load;
  final RequestDataExportUseCase _request;
  final OpenDataExportUseCase _open;

  Future<void> _onStarted(_Started event, Emitter<DataExportState> emit) async {
    emit(state.copyWith(loadStatus: const StateStatus.loading()));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          loadStatus: StateStatus.error(failure),
          loadFailure: failure,
        ),
      ),
      (export) => emit(
        state.copyWith(
          loadStatus: const StateStatus.success(),
          export: export,
          loadFailure: null,
        ),
      ),
    );
  }

  Future<void> _onRefreshed(
    _Refreshed event,
    Emitter<DataExportState> emit,
  ) async {
    emit(state.copyWith(working: true));
    final result = await _load(const NoParams());
    result.fold(
      (failure) => emit(_failed(failure)),
      (export) => emit(state.copyWith(working: false, export: export)),
    );
  }

  Future<void> _onRequested(
    _Requested event,
    Emitter<DataExportState> emit,
  ) async {
    emit(state.copyWith(working: true));
    final result = await _request(const NoParams());
    result.fold(
      (failure) => emit(_failed(failure)),
      (export) => emit(state.copyWith(working: false, export: export)),
    );
  }

  Future<void> _onDownload(
    _DownloadRequested event,
    Emitter<DataExportState> emit,
  ) async {
    final export = state.export;
    if (export == null || export.status != DataExportStatus.ready) return;
    emit(state.copyWith(working: true));
    final result = await _open(export.id);
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure == null) {
      emit(state.copyWith(working: false));
      return;
    }
    emit(_failed(failure));
    // The link may have expired meanwhile: show where the export is now.
    final code = failure.details?.errorCode;
    if (code == 'DATA_EXPORT_EXPIRED' || code == 'DATA_EXPORT_NOT_READY') {
      final again = await _load(const NoParams());
      again.fold((_) {}, (reloaded) => emit(state.copyWith(export: reloaded)));
    }
  }

  DataExportState _failed(Failure failure) => state.copyWith(
    working: false,
    actionFailure: failure,
    failureSerial: state.failureSerial + 1,
  );
}
