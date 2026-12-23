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
import 'package:client_profile/src/features/session/domain/usecases/see_sign_in_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'session_bloc.freezed.dart';
part 'session_event.dart';
part 'session_state.dart';

/// The session of the app: its state holds the [SessionPhase]. `SessionScope`
/// creates it once and provides it above the app; it is never a singleton.
/// Each event is one use case that gets the phase and returns the next one;
/// the `SessionListener` runs what a phase calls for.
@injectable
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(
    this._reportSessionEnded,
    this._answerPrompt,
    this._acknowledgeNotice,
    this._closeFlow,
    this._seeFlow,
    this._endSignInPush,
    this._startSession,
    this._changeUser,
    this._reportAccountState,
    this._requestDeletion,
  ) : super(const SessionState()) {
    // One queue: each event decides with the phase the one before it left.
    on<SessionEvent>(_onEvent, transformer: sequential());
  }

  final ReportSessionEndedUseCase _reportSessionEnded;
  final AnswerSessionPromptUseCase _answerPrompt;
  final AcknowledgeSessionNoticeUseCase _acknowledgeNotice;
  final CloseSessionFlowUseCase _closeFlow;
  final SeeSignInFlowUseCase _seeFlow;
  final EndSignInPushUseCase _endSignInPush;
  final StartSessionUseCase _startSession;
  final ChangeSessionUserUseCase _changeUser;
  final ReportAccountStateUseCase _reportAccountState;
  final RequestAccountDeletionUseCase _requestDeletion;

  Future<void> _onEvent(SessionEvent event, Emitter<SessionState> emit) async {
    final phase = state.phase;
    switch (event) {
      case SessionEnded(
        :final reason,
        :final userId,
        :final canShow,
        :final guestKnown,
      ):
        _answer(
          await _reportSessionEnded(
            ReportSessionEndedParams(
              phase: phase,
              reason: reason,
              userId: userId,
              canShow: canShow,
              guestKnown: guestKnown,
            ),
          ),
          emit,
        );
      case SessionPromptAnswered(:final signIn):
        _enter(await _answerPrompt((phase: phase, signIn: signIn)), emit);
      case SessionNoticeAcknowledged():
        _enter(await _acknowledgeNotice(phase), emit);
      case SessionFlowClosed():
        _enter(await _closeFlow(phase), emit);
      case SessionFlowSeen():
        _enter(await _seeFlow(phase), emit);
      case SessionSignInPushEnded():
        _enter(await _endSignInPush(phase), emit);
      case SessionSignedIn():
        _enter(await _startSession(phase), emit);
      case SessionUserChanged(:final userId, :final load):
        _enter(
          await _changeUser(
            ChangeSessionUserParams(phase: phase, userId: userId, load: load),
          ),
          emit,
        );
      case SessionUserReloaded(:final userId, :final load):
        _enter(
          await _changeUser(
            ChangeSessionUserParams(
              phase: phase,
              userId: userId,
              load: load,
              reloaded: true,
            ),
          ),
          emit,
        );
      case SessionAccountStateReported(
        :final report,
        :final userShown,
        :final userLoading,
        :final shownRestriction,
      ):
        _answer(
          await _reportAccountState(
            ReportAccountStateParams(
              phase: phase,
              report: report,
              userShown: userShown,
              userLoading: userLoading,
              shownRestriction: shownRestriction,
            ),
          ),
          emit,
        );
      case SessionDeletionRequested(:final dueOn):
        _enter(await _requestDeletion(dueOn), emit);
    }
  }

  void _enter(
    Either<Failure, SessionPhase> result,
    Emitter<SessionState> emit,
  ) => result.fold((_) {}, (phase) => emit(state.copyWith(phase: phase)));

  void _answer(
    Either<Failure, SessionReportAnswer> result,
    Emitter<SessionState> emit,
  ) => result.fold(
    (_) {},
    (answer) => emit(
      state.copyWith(
        phase: answer.phase,
        userReloads: state.userReloads + answer.reloads,
      ),
    ),
  );
}
