import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/sessions/domain/entities/device_session.dart';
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

/// Devices and sessions (BRQ-01 A19): the list, a revoke of one session and
/// "Sign out all other devices". Maps events to states; each event calls one
/// use case. One action at a time.
@injectable
class SessionsBloc extends Bloc<SessionsEvent, SessionsState> {
  SessionsBloc(this._get, this._revoke, this._revokeOthers)
    : super(const SessionsState()) {
    on<_Started>(_onLoad, transformer: restartable());
    on<_Refreshed>(_onLoad, transformer: restartable());
    on<_SessionRevokeRequested>(_onRevoke, transformer: droppable());
    on<_RevokeOthersRequested>(_onRevokeOthers, transformer: droppable());
    on<_TransientFailureAcknowledged>(
      (event, emit) => emit(state.copyWith(transientActionFailure: null)),
    );
  }

  final GetSessionsUseCase _get;
  final RevokeSessionUseCase _revoke;
  final RevokeOtherSessionsUseCase _revokeOthers;

  Future<void> _onLoad(SessionsEvent event, Emitter<SessionsState> emit) async {
    emit(
      state.copyWith(
        listStatus: const StateStatus.loading(),
        transientActionFailure: null,
      ),
    );
    final result = await _get(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          listStatus: StateStatus.error(failure),
          listFailure: failure,
        ),
      ),
      (sessions) => emit(
        state.copyWith(
          listStatus: const StateStatus.success(),
          sessions: sessions,
          listFailure: null,
        ),
      ),
    );
  }

  Future<void> _onRevoke(
    _SessionRevokeRequested event,
    Emitter<SessionsState> emit,
  ) async {
    if (state.busy) return;
    final current = state.sessions.any(
      (session) => session.id == event.sessionId && session.isCurrent,
    );
    emit(
      state.copyWith(
        revokingSessionId: event.sessionId,
        transientActionFailure: null,
      ),
    );
    final result = await _revoke(event.sessionId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          revokingSessionId: null,
          transientActionFailure: failure,
        ),
      ),
      (_) => emit(
        state.copyWith(
          revokingSessionId: null,
          signedOutThisDevice: current,
          sessions: [
            for (final session in state.sessions)
              if (session.id != event.sessionId) session,
          ],
        ),
      ),
    );
  }

  Future<void> _onRevokeOthers(
    _RevokeOthersRequested event,
    Emitter<SessionsState> emit,
  ) async {
    if (state.busy || state.others.isEmpty) return;
    emit(state.copyWith(revokingOthers: true, transientActionFailure: null));
    final result = await _revokeOthers(state.sessions);
    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) {
      // Some may be revoked already: show what is left.
      final again = await _get(const NoParams());
      emit(
        state.copyWith(
          revokingOthers: false,
          transientActionFailure: failure,
          sessions: again.getOrElse(() => state.sessions),
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        revokingOthers: false,
        sessions: [
          for (final session in state.sessions)
            if (session.isCurrent) session,
        ],
      ),
    );
  }
}
