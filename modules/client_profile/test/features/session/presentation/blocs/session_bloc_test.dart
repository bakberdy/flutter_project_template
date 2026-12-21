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
import 'package:client_profile/src/features/session/presentation/blocs/session/session_bloc.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/session_harness.dart';

void main() {
  late SessionHarness harness;
  late SessionBloc bloc;

  setUp(() {
    harness = SessionHarness();
    final repository = harness.repository;
    bloc = SessionBloc(
      WatchSessionPhaseUseCase(repository),
      ReportSessionEndedUseCase(repository, harness.restrictions),
      AnswerSessionPromptUseCase(repository),
      AcknowledgeSessionNoticeUseCase(repository),
      CloseSessionFlowUseCase(repository),
      EndSignInPushUseCase(repository),
      StartSessionUseCase(repository),
      ChangeSessionUserUseCase(repository),
      ReportAccountStateUseCase(repository, harness.restrictions),
      RequestAccountDeletionUseCase(repository, harness.users),
    )..add(const SessionEvent.started());
  });

  tearDown(() => bloc.close());

  Future<void> settle() => pumpEventQueue();

  test('starts on the phase the session holds', () {
    expect(bloc.state.phase, const SessionActive());
    expect(bloc.state.userReloads, 0);
  });

  test('follows the phase', () async {
    harness.start(const SessionStarting());
    await settle();

    expect(bloc.state.phase, const SessionStarting());
  });

  test('a session that ended with a shown user opens the prompt', () async {
    bloc.add(
      const SessionEvent.ended(
        reason: SessionEndReason.expired,
        userId: 'u1',
        canShow: true,
      ),
    );
    await settle();

    expect(bloc.state.phase, const SessionExpiredPrompt(staleUserId: 'u1'));
    expect(bloc.state.userReloads, 0);
  });

  test('a session that ended for a guest asks to load the user', () async {
    bloc.add(
      const SessionEvent.ended(
        reason: SessionEndReason.expired,
        userId: null,
        canShow: true,
      ),
    );
    await settle();

    expect(bloc.state.phase, const SessionActive());
    expect(bloc.state.userReloads, 1);
  });

  test('a restriction of a shown user asks to load the user', () async {
    bloc.add(
      const SessionEvent.accountStateReported(
        report: AccountRestrictionReport(banned: true),
        userShown: true,
        userLoading: false,
      ),
    );
    await settle();

    expect(bloc.state.userReloads, 1);
  });

  test('the re-sign-in of an expired session, answer by answer', () async {
    bloc
      ..add(
        const SessionEvent.ended(
          reason: SessionEndReason.expired,
          userId: 'u1',
          canShow: true,
        ),
      )
      ..add(const SessionEvent.promptAnswered(signIn: true))
      ..add(const SessionEvent.signInPushEnded());
    await settle();
    expect(
      bloc.state.phase,
      const SessionReSigningIn(staleUserId: 'u1', pushEnded: true),
    );

    bloc.add(const SessionEvent.signedIn());
    await settle();
    expect(bloc.state.phase, const SessionClosing(staleUserId: 'u1'));

    bloc
      ..add(
        const SessionEvent.userReloaded(
          userId: 'u2',
          load: SessionUserLoad.loaded,
        ),
      )
      ..add(const SessionEvent.flowClosed());
    await settle();
    expect(bloc.state.phase, const SessionActive());
  });

  test('a flow closed without a sign-in is guest mode, left once the user '
      'is a guest', () async {
    bloc
      ..add(
        const SessionEvent.ended(
          reason: SessionEndReason.revoked,
          userId: 'u1',
          canShow: true,
        ),
      )
      ..add(const SessionEvent.noticeAcknowledged());
    await settle();
    expect(bloc.state.phase, const SessionEndedSettling(staleUserId: 'u1'));

    bloc.add(
      const SessionEvent.userChanged(
        userId: null,
        load: SessionUserLoad.loaded,
      ),
    );
    await settle();
    expect(bloc.state.phase, const SessionActive());
  });

  test('a sign-in starts the session until its flow closes', () async {
    bloc
      ..add(const SessionEvent.signedIn())
      ..add(
        const SessionEvent.userReloaded(
          userId: 'u1',
          load: SessionUserLoad.loaded,
        ),
      );
    await settle();
    expect(
      bloc.state.phase,
      const SessionStarting(load: SessionUserLoad.loaded),
    );

    bloc.add(const SessionEvent.flowClosed());
    await settle();
    expect(bloc.state.phase, const SessionActive());
  });

  test(
    'a requested deletion clears the tokens and waits for the guest',
    () async {
      final dueOn = DateTime.utc(2026, 12, 30);

      bloc.add(SessionEvent.deletionRequested(dueOn: dueOn));
      await settle();
      expect(bloc.state.phase, SessionDeletionNoticePending(dueOn: dueOn));

      bloc.add(
        const SessionEvent.userChanged(
          userId: null,
          load: SessionUserLoad.loaded,
        ),
      );
      await settle();
      expect(
        bloc.state.phase,
        SessionDeletionNoticePending(dueOn: dueOn, userSettled: true),
      );
    },
  );
}
