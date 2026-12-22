import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/data_export/domain/entities/data_export.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/can_request_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/download_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/load_data_export_use_case.dart';
import 'package:client_profile/src/features/data_export/domain/usecases/request_data_export_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'data_export_bloc.freezed.dart';
part 'data_export_event.dart';
part 'data_export_state.dart';

/// "Download my data": the status of the export,
/// a request, the refresh and the download. Maps events to states; each event
/// calls one use case. One action at a time.
@injectable
class DataExportBloc extends Bloc<DataExportEvent, DataExportState> {
  DataExportBloc(this._load, this._request, this._download, this._canRequest)
    : super(const DataExportState()) {
    on<_Started>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(loadStatus: const StateStatus.loading()),
      ),
      transformer: restartable(),
    );
    on<_Retried>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(retryButton: ButtonStatus.loading)),
      transformer: droppable(),
    );
    on<_Refreshed>(_onRefreshed, transformer: droppable());
    on<_Requested>(_onRequested, transformer: droppable());
    on<_DownloadRequested>(_onDownload, transformer: droppable());
  }

  final LoadDataExportUseCase _load;
  final RequestDataExportUseCase _request;
  final DownloadDataExportUseCase _download;
  final CanRequestDataExportUseCase _canRequest;

  /// [export] on screen; "Request" is enabled once a copy can be requested.
  FutureEither<DataExportState> _shown(DataExport? export) async {
    final canRequest = await _canRequest(export);
    return canRequest.map(
      (enabled) => state.copyWith(
        export: export,
        requestButton: ButtonStatus.fromEnabled(enabled: enabled),
      ),
    );
  }

  Future<void> _onLoad(
    Emitter<DataExportState> emit,
    DataExportState loading,
  ) async {
    emit(loading);
    final result = await _load(const NoParams());
    await result.fold(
      (failure) => Future.sync(
        () => emit(
          state.copyWith(
            loadStatus: StateStatus.error(failure),
            retryButton: ButtonStatus.enabled,
          ),
        ),
      ),
      (export) async {
        final shown = await _shown(export);
        shown.fold(
          (_) {},
          (next) => emit(
            next.copyWith(
              loadStatus: const StateStatus.success(),
              retryButton: ButtonStatus.enabled,
            ),
          ),
        );
      },
    );
  }

  Future<void> _onRefreshed(
    _Refreshed event,
    Emitter<DataExportState> emit,
  ) async {
    emit(state.copyWith(refreshButton: ButtonStatus.loading));
    final result = await _load(const NoParams());
    await result.fold(
      (failure) => Future.sync(
        () => emit(
          _failed(failure).copyWith(refreshButton: ButtonStatus.enabled),
        ),
      ),
      (export) async {
        final shown = await _shown(export);
        shown.fold(
          (_) {},
          (next) => emit(next.copyWith(refreshButton: ButtonStatus.enabled)),
        );
      },
    );
  }

  Future<void> _onRequested(
    _Requested event,
    Emitter<DataExportState> emit,
  ) async {
    emit(state.copyWith(requestButton: ButtonStatus.loading));
    final result = await _request(const NoParams());
    await result.fold(
      (failure) => Future.sync(
        () => emit(
          _failed(failure).copyWith(requestButton: ButtonStatus.enabled),
        ),
      ),
      (export) async {
        final shown = await _shown(export);
        shown.fold((_) {}, emit.call);
      },
    );
  }

  Future<void> _onDownload(
    _DownloadRequested event,
    Emitter<DataExportState> emit,
  ) async {
    final export = state.export;
    if (export == null) return;
    emit(state.copyWith(downloadButton: ButtonStatus.loading));
    final result = await _download(export);
    await result.fold(
      (failure) => Future.sync(
        () => emit(
          _failed(failure).copyWith(downloadButton: ButtonStatus.enabled),
        ),
      ),
      (download) async {
        final failure = download.failure;
        final shown = await _shown(download.export);
        shown.fold((_) {}, (next) {
          final done = next.copyWith(downloadButton: ButtonStatus.enabled);
          emit(
            failure == null
                ? done
                : done.copyWith(
                    actionFailure: failure,
                    failureSerial: state.failureSerial + 1,
                  ),
          );
        });
      },
    );
  }

  DataExportState _failed(Failure failure) => state.copyWith(
    actionFailure: failure,
    failureSerial: state.failureSerial + 1,
  );
}
