import 'package:client_profile/src/features/my_requests/domain/entities/request_action_kind.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:client_profile/src/features/my_requests/domain/usecases/download_request_export_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'request_action_bloc.freezed.dart';
part 'request_action_event.dart';
part 'request_action_state.dart';

/// The actions of a request that send something (BRQ-02 S8 step 4): Cancel
/// request and Download. Maps each event to its use case and tells the screen
/// whether the request changed. One action runs at a time; a tap that comes
/// while one runs is ignored.
@injectable
class RequestActionBloc extends Bloc<RequestActionEvent, RequestActionState> {
  RequestActionBloc(this._cancel, this._download)
    : super(const RequestActionState()) {
    on<_CancelRequested>(_onCancelRequested);
    on<_DownloadRequested>(_onDownloadRequested);
  }

  final CancelRequestUseCase _cancel;
  final DownloadRequestExportUseCase _download;

  Future<void> _onCancelRequested(
    _CancelRequested event,
    Emitter<RequestActionState> emit,
  ) => _run(
    emit,
    RequestActionKind.cancelJoinRequest,
    () => _cancel(event.eventId),
  );

  Future<void> _onDownloadRequested(
    _DownloadRequested event,
    Emitter<RequestActionState> emit,
  ) => _run(
    emit,
    RequestActionKind.downloadExport,
    () => _download(event.exportId),
  );

  Future<void> _run(
    Emitter<RequestActionState> emit,
    RequestActionKind kind,
    FutureEither<bool> Function() action,
  ) async {
    if (state.running != null) return;
    emit(
      RequestActionState(status: const StateStatus.loading(), running: kind),
    );
    final result = await action();
    result.fold(
      (failure) => emit(RequestActionState(status: StateStatus.error(failure))),
      (changed) => emit(
        RequestActionState(
          status: const StateStatus.success(),
          requestChanged: changed,
        ),
      ),
    );
  }
}
