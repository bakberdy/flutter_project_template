import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/entities/sessions_change.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_other_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'sessions_bloc.freezed.dart';
part 'sessions_event.dart';
part 'sessions_state.dart';

/// Devices and sessions: the list, a revoke of one session and
/// "Sign out all other devices". Maps events to states; each event calls one
/// use case. While a revoke runs, every revoke control is disabled.
@injectable
class SessionsBloc extends Bloc<SessionsEvent, SessionsState> {
  SessionsBloc(this._get, this._revoke, this._revokeOthers)
    : super(const SessionsState()) {
    on<_Started>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(listStatus: const StateStatus.loading()),
      ),
      transformer: restartable(),
    );
    on<_Refreshed>(
      (event, emit) => _onLoad(
        emit,
        state.copyWith(listStatus: const StateStatus.loading()),
      ),
      transformer: restartable(),
    );
    on<_Retried>(
      (event, emit) =>
          _onLoad(emit, state.copyWith(retryButton: ButtonStatus.loading)),
      transformer: restartable(),
    );
    on<_SessionRevokeRequested>(_onRevoke, transformer: droppable());
    on<_RevokeOthersRequested>(_onRevokeOthers, transformer: droppable());
    on<_TransientFailureAcknowledged>(
      (event, emit) => emit(state.copyWith(transientActionFailure: null)),
    );
  }

  final GetSessionsUseCase _get;
  final RevokeSessionUseCase _revoke;
  final RevokeOtherSessionsUseCase _revokeOthers;

  Future<void> _onLoad(
    Emitter<SessionsState> emit,
    SessionsState loading,
  ) async {
    emit(loading.copyWith(transientActionFailure: null));
    final result = await _get(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          listStatus: StateStatus.error(failure),
          retryButton: ButtonStatus.enabled,
        ),
      ),
      (sessions) => emit(_shown(sessions)),
    );
  }

  Future<void> _onRevoke(
    _SessionRevokeRequested event,
    Emitter<SessionsState> emit,
  ) async {
    emit(_running());
    final result = await _revoke(
      RevokeSessionParams(sessions: state.sessions, sessionId: event.sessionId),
    );
    result.fold(
      (failure) => emit(
        _shown(state.sessions).copyWith(transientActionFailure: failure),
      ),
      (change) => emit(_changed(change)),
    );
  }

  Future<void> _onRevokeOthers(
    _RevokeOthersRequested event,
    Emitter<SessionsState> emit,
  ) async {
    emit(_running());
    final result = await _revokeOthers(state.sessions);
    result.fold(
      (failure) => emit(
        _shown(state.sessions).copyWith(transientActionFailure: failure),
      ),
      (change) => emit(_changed(change)),
    );
  }

  SessionsState _running() => state.copyWith(
    transientActionFailure: null,
    revokeButtons: {
      for (final session in state.sessions.all)
        session.id: ButtonStatus.disabled,
    },
    revokeOthersButton: ButtonStatus.disabled,
    confirmButton: ButtonStatus.loading,
    cancelButton: ButtonStatus.disabled,
  );

  SessionsState _changed(SessionsChange change) =>
      _shown(change.sessions).copyWith(
        signedOutThisDevice: change.signedOutThisDevice,
        transientActionFailure: change.failure,
      );

  SessionsState _shown(SessionList sessions) => state.copyWith(
    sessions: sessions,
    listStatus: const StateStatus.success(),
    listShown: true,
    retryButton: ButtonStatus.enabled,
    revokeButtons: {
      for (final session in sessions.all) session.id: ButtonStatus.enabled,
    },
    revokeOthersButton: ButtonStatus.fromEnabled(
      enabled: sessions.canRevokeOthers,
    ),
    confirmButton: ButtonStatus.enabled,
    cancelButton: ButtonStatus.enabled,
  );
}
