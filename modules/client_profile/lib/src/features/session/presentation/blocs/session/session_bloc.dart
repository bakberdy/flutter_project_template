import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/usecases/acknowledge_session_notice_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/answer_session_prompt_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/change_session_user_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/close_session_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/end_sign_in_push_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_account_state_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_session_ended_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/request_account_deletion_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/watch_session_phase_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'session_bloc.freezed.dart';
part 'session_event.dart';
part 'session_state.dart';

/// The session of the app: it follows the [SessionPhase] the session use cases
/// keep, as `CurrentUserBloc` follows the user. `SessionScope` creates it once
/// and provides it above the app; it is never a singleton. Each event is one
/// use case; the `SessionListener` runs what a phase calls for.
@injectable
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(
    this._watch,
    this._reportSessionEnded,
    this._answerPrompt,
    this._acknowledgeNotice,
    this._closeFlow,
    this._endSignInPush,
    this._startSession,
    this._changeUser,
    this._reportAccountState,
    this._requestDeletion,
  ) : super(SessionState(phase: _watch.current)) {
    on<SessionStarted>(_onStarted, transformer: restartable());
    on<SessionEnded>(_onSessionEnded, transformer: sequential());
    on<SessionPromptAnswered>(_onPromptAnswered, transformer: sequential());
    on<SessionNoticeAcknowledged>(
      _onNoticeAcknowledged,
      transformer: sequential(),
    );
    on<SessionFlowClosed>(_onFlowClosed, transformer: sequential());
    on<SessionSignInPushEnded>(_onSignInPushEnded, transformer: sequential());
    on<SessionSignedIn>(_onSignedIn, transformer: sequential());
    on<SessionUserChanged>(_onUserChanged, transformer: sequential());
    on<SessionUserReloaded>(_onUserReloaded, transformer: sequential());
    on<SessionAccountStateReported>(
      _onAccountStateReported,
      transformer: sequential(),
    );
    on<SessionDeletionRequested>(
      _onDeletionRequested,
      transformer: sequential(),
    );
  }

  final WatchSessionPhaseUseCase _watch;
  final ReportSessionEndedUseCase _reportSessionEnded;
  final AnswerSessionPromptUseCase _answerPrompt;
  final AcknowledgeSessionNoticeUseCase _acknowledgeNotice;
  final CloseSessionFlowUseCase _closeFlow;
  final EndSignInPushUseCase _endSignInPush;
  final StartSessionUseCase _startSession;
  final ChangeSessionUserUseCase _changeUser;
  final ReportAccountStateUseCase _reportAccountState;
  final RequestAccountDeletionUseCase _requestDeletion;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<SessionState> emit,
  ) async {
    emit(state.copyWith(phase: _watch.current));
    await emit.forEach(
      _watch(),
      onData: (phase) => state.copyWith(phase: phase),
    );
  }

  void _onSessionEnded(SessionEnded event, Emitter<SessionState> emit) {
    final reloads = _reportSessionEnded(
      reason: event.reason,
      userId: event.userId,
      canShow: event.canShow,
    );
    emit(state.copyWith(userReloads: state.userReloads + reloads));
  }

  void _onPromptAnswered(
    SessionPromptAnswered event,
    Emitter<SessionState> emit,
  ) => _answerPrompt(signIn: event.signIn);

  void _onNoticeAcknowledged(
    SessionNoticeAcknowledged event,
    Emitter<SessionState> emit,
  ) => _acknowledgeNotice();

  void _onFlowClosed(SessionFlowClosed event, Emitter<SessionState> emit) =>
      _closeFlow();

  void _onSignInPushEnded(
    SessionSignInPushEnded event,
    Emitter<SessionState> emit,
  ) => _endSignInPush();

  void _onSignedIn(SessionSignedIn event, Emitter<SessionState> emit) =>
      _startSession();

  void _onUserChanged(SessionUserChanged event, Emitter<SessionState> emit) =>
      _changeUser(userId: event.userId, load: event.load);

  void _onUserReloaded(
    SessionUserReloaded event,
    Emitter<SessionState> emit,
  ) => _changeUser(userId: event.userId, load: event.load, reloaded: true);

  void _onAccountStateReported(
    SessionAccountStateReported event,
    Emitter<SessionState> emit,
  ) {
    final reloads = _reportAccountState(
      report: event.report,
      userShown: event.userShown,
      userLoading: event.userLoading,
      shownRestriction: event.shownRestriction,
    );
    emit(state.copyWith(userReloads: state.userReloads + reloads));
  }

  Future<void> _onDeletionRequested(
    SessionDeletionRequested event,
    Emitter<SessionState> emit,
  ) => _requestDeletion(event.dueOn);
}
