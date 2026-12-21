import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_preview.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_reason.dart';
import 'package:client_profile/src/features/delete_account/domain/entities/deletion_requested.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/load_deletion_preview_use_case.dart';
import 'package:client_profile/src/features/delete_account/domain/usecases/submit_account_deletion_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'delete_account_bloc.freezed.dart';
part 'delete_account_event.dart';
part 'delete_account_state.dart';

/// Deleting the account: the consequences first, then
/// the request after the user confirmed. Maps events to states; each event
/// calls one use case. A second confirmation while the request runs is
/// dropped.
@injectable
class DeleteAccountBloc extends Bloc<DeleteAccountEvent, DeleteAccountState> {
  DeleteAccountBloc(
    @factoryParam this.reason,
    this._loadPreview,
    this._request,
  ) : super(const DeleteAccountState()) {
    on<_Started>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(status: const StateStatus.loading())),
      transformer: droppable(),
    );
    on<_Retried>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(retryButton: ButtonStatus.loading)),
      transformer: droppable(),
    );
    on<_Confirmed>(_onConfirmed, transformer: droppable());
  }

  /// Why the account is deleted (`consentWithdrawn` records the withdrawal
  /// of consent).
  final DeletionReason reason;
  final LoadDeletionPreviewUseCase _loadPreview;
  final SubmitAccountDeletionUseCase _request;

  Future<void> _onLoad(
    Emitter<DeleteAccountState> emit,
    DeleteAccountState loading,
  ) async {
    emit(loading);
    final result = await _loadPreview(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (DeletionPreview preview) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          preview: preview,
          retryButton: ButtonStatus.enabled,
          deleteButton: ButtonStatus.enabled,
        ),
      ),
    );
  }

  Future<void> _onConfirmed(
    _Confirmed event,
    Emitter<DeleteAccountState> emit,
  ) async {
    if (!state.deleteButton.isEnabled) return;
    emit(
      state.copyWith(
        deleteButton: ButtonStatus.loading,
        cancelButton: ButtonStatus.disabled,
      ),
    );
    final result = await _request(reason);
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: StateStatus.error(failure),
          deleteButton: ButtonStatus.enabled,
          cancelButton: ButtonStatus.enabled,
        ),
      ),
      (DeletionRequested requested) => emit(
        state.copyWith(
          status: const StateStatus.success(),
          requested: requested,
          deleteButton: ButtonStatus.disabled,
          cancelButton: ButtonStatus.enabled,
        ),
      ),
    );
  }
}
