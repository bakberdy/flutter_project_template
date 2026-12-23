import 'package:client_profile/src/features/session/domain/entities/session_phase.dart';
import 'package:client_profile/src/features/session/domain/usecases/acknowledge_session_notice_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/answer_session_prompt_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/change_session_user_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/close_session_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/end_sign_in_push_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_account_state_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/report_session_ended_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/see_sign_in_flow_use_case.dart';
import 'package:client_profile/src/features/session/domain/usecases/start_session_use_case.dart';
import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/session_harness.dart';

const _stale = SessionExpiredPrompt(staleUserId: 'u1');

void main() {
  late SessionHarness harness;

  setUp(() => harness = SessionHarness());

  group('ReportSessionEndedUseCase', () {
    const useCase = ReportSessionEndedUseCase();

    Future<int> report(
      SessionEndReason reason, {
      String? userId = 'u1',
      bool canShow = true,
      bool guestKnown = false,
    }) => harness.report(
      useCase(
        ReportSessionEndedParams(
          phase: harness.phase,
          reason: reason,
          userId: userId,
          canShow: canShow,
          guestKnown: guestKnown,
        ),
      ),
    );

    test('an expired session of a shown user asks to sign in again', () async {
      expect(await report(SessionEndReason.expired), 0);

      expect(harness.phase, const SessionExpiredPrompt(staleUserId: 'u1'));
      expect(harness.phase.sessionEnded, isTrue);
    });

    test('a revoked session tells the person', () async {
      await report(SessionEndReason.revoked);

      expect(harness.phase, const SessionRevokedNotice(staleUserId: 'u1'));
    });

    test('a guest or a gone screen shows nothing and loads the user', () async {
      expect(await report(SessionEndReason.expired, userId: null), 1);
      expect(await report(SessionEndReason.expired, canShow: false), 1);

      expect(harness.phase, const SessionActive());
    });

    test('a guest the app already knows loads nothing', () async {
      expect(
        await report(SessionEndReason.expired, userId: null, guestKnown: true),
        0,
      );

      expect(harness.phase, const SessionActive());
    });

    test('a starting session shows nothing and loads the user', () async {
      harness.start(const SessionStarting());

      expect(await report(SessionEndReason.expired), 1);
      expect(harness.phase, const SessionStarting());
    });

    test(
      'only one prompt at a time: a second report changes nothing',
      () async {
        await report(SessionEndReason.expired);

        expect(await report(SessionEndReason.revoked), 0);
        expect(harness.phase, const SessionExpiredPrompt(staleUserId: 'u1'));
      },
    );

    test('a pending deletion notice stays', () async {
      harness.start(const SessionDeletionNoticePending());

      expect(await report(SessionEndReason.expired), 0);
      expect(harness.phase, const SessionDeletionNoticePending());
    });
  });

  group('AnswerSessionPromptUseCase', () {
    Future<void> answer({required bool signIn}) => harness.run(
      const AnswerSessionPromptUseCase()((
        phase: harness.phase,
        signIn: signIn,
      )),
    );

    test('"Sign in" opens the re-sign-in', () async {
      harness.start(_stale);

      await answer(signIn: true);

      expect(harness.phase, const SessionReSigningIn(staleUserId: 'u1'));
    });

    test('"Not now" ends in guest mode', () async {
      harness.start(_stale);

      await answer(signIn: false);

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('an answer without a prompt changes nothing', () async {
      await answer(signIn: true);

      expect(harness.phase, const SessionActive());
    });
  });

  group('AcknowledgeSessionNoticeUseCase', () {
    Future<void> run() =>
        harness.run(const AcknowledgeSessionNoticeUseCase()(harness.phase));

    test('a closed revoked popup leads to guest mode', () async {
      harness.start(const SessionRevokedNotice(staleUserId: 'u1'));

      await run();

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('a handled deletion notice ends the phase', () async {
      harness.start(const SessionDeletionNoticePending());

      await run();

      expect(harness.phase, const SessionActive());
    });

    test('nothing to acknowledge changes nothing', () async {
      harness.start(_stale);

      await run();

      expect(harness.phase, _stale);
    });
  });

  group('CloseSessionFlowUseCase', () {
    Future<void> run() =>
        harness.run(const CloseSessionFlowUseCase()(harness.phase));

    test('a re-sign-in closed without a sign-in is guest mode', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await run();

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('a closing flow whose user loaded makes the session active', () async {
      harness.start(
        const SessionClosing(
          staleUserId: 'u1',
          accountChange: SessionAccountChange.same,
        ),
      );

      await run();

      expect(harness.phase, const SessionActive());
    });

    test(
      'a start whose user loaded or failed makes the session active',
      () async {
        harness.start(const SessionStarting(load: SessionUserLoad.loaded));
        await run();
        expect(harness.phase, const SessionActive());

        harness.start(const SessionStarting(load: SessionUserLoad.failed));
        await run();
        expect(harness.phase, const SessionActive());
      },
    );

    test('a flow that still waits for its user stays', () async {
      harness.start(const SessionClosing(staleUserId: 'u1'));
      await run();
      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));

      harness.start(const SessionStarting());
      await run();
      expect(harness.phase, const SessionStarting());
    });
  });

  group('the sign-in flow of a re-sign-in', () {
    Future<void> see() =>
        harness.run(const SeeSignInFlowUseCase()(harness.phase));
    Future<void> endPush() =>
        harness.run(const EndSignInPushUseCase()(harness.phase));

    test('records that the flow was seen and that its push ended', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await see();
      expect(
        harness.phase,
        const SessionReSigningIn(staleUserId: 'u1', flowSeen: true),
      );

      await endPush();
      await endPush();
      expect(
        harness.phase,
        const SessionReSigningIn(
          staleUserId: 'u1',
          flowSeen: true,
          pushEnded: true,
        ),
      );
    });

    test('the push may end before the flow is seen', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await endPush();

      expect(
        harness.phase,
        const SessionReSigningIn(staleUserId: 'u1', pushEnded: true),
      );
    });

    test('outside a re-sign-in they change nothing', () async {
      await see();
      await endPush();

      expect(harness.phase, const SessionActive());
    });
  });

  group('StartSessionUseCase', () {
    Future<void> run() =>
        harness.run(const StartSessionUseCase()(harness.phase));

    test('a sign-in starts the session', () async {
      await run();

      expect(harness.phase, const SessionStarting());
    });

    test('a sign-in after an expired session ends the re-sign-in', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await run();

      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
    });

    test('a second sign-in while one runs is ignored', () async {
      harness.start(const SessionStarting(load: SessionUserLoad.loaded));
      await run();
      expect(
        harness.phase,
        const SessionStarting(load: SessionUserLoad.loaded),
      );

      harness.start(const SessionClosing(staleUserId: 'u1'));
      await run();
      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
    });
  });

  group('ChangeSessionUserUseCase', () {
    Future<void> change({
      required String? userId,
      required SessionUserLoad load,
      bool reloaded = false,
    }) => harness.run(
      const ChangeSessionUserUseCase()(
        ChangeSessionUserParams(
          phase: harness.phase,
          userId: userId,
          load: load,
          reloaded: reloaded,
        ),
      ),
    );

    group('a session that ended', () {
      setUp(
        () => harness.start(const SessionEndedSettling(staleUserId: 'u1')),
      );

      test('keeps the stale user while it is shown', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.pending,
        );
        await change(
          userId: 'u1',
          load: SessionUserLoad.failed,
        );

        expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
      });

      test('forgets it once the user is a guest', () async {
        await change(
          userId: null,
          load: SessionUserLoad.loaded,
        );

        expect(harness.phase, const SessionActive());
      });

      test('forgets it once another user is shown', () async {
        await change(
          userId: 'u2',
          load: SessionUserLoad.loaded,
        );

        expect(harness.phase, const SessionActive());
      });
    });

    group('a pending deletion notice', () {
      setUp(() => harness.start(const SessionDeletionNoticePending()));

      test('waits for a loaded guest', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.loaded,
        );
        await change(
          userId: null,
          load: SessionUserLoad.pending,
        );
        await change(
          userId: null,
          load: SessionUserLoad.failed,
        );

        expect(harness.phase, const SessionDeletionNoticePending());
      });

      test('knows the guest once it loaded', () async {
        await change(
          userId: null,
          load: SessionUserLoad.loaded,
        );

        expect(
          harness.phase,
          const SessionDeletionNoticePending(userSettled: true),
        );
      });
    });

    group('a starting session', () {
      setUp(() => harness.start(const SessionStarting()));

      test('ignores a change it did not ask for', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.loaded,
        );

        expect(harness.phase, const SessionStarting());
      });

      test('ignores a load that is still running', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.pending,
          reloaded: true,
        );

        expect(harness.phase, const SessionStarting());
      });

      test('knows that a user loaded', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.loaded,
          reloaded: true,
        );

        expect(
          harness.phase,
          const SessionStarting(load: SessionUserLoad.loaded),
        );
      });

      test('knows that the load failed with no user', () async {
        await change(
          userId: null,
          load: SessionUserLoad.failed,
          reloaded: true,
        );

        expect(
          harness.phase,
          const SessionStarting(load: SessionUserLoad.failed),
        );
      });
    });

    group('a closing session', () {
      setUp(() => harness.start(const SessionClosing(staleUserId: 'u1')));

      SessionClosing closing(SessionAccountChange change) =>
          SessionClosing(staleUserId: 'u1', accountChange: change);

      test(
        'ignores a load it did not ask for or that is still running',
        () async {
          await change(
            userId: 'u1',
            load: SessionUserLoad.loaded,
          );
          await change(
            userId: 'u1',
            load: SessionUserLoad.pending,
            reloaded: true,
          );

          expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
        },
      );

      test('the same account closes onto the same screen', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.loaded,
          reloaded: true,
        );

        expect(harness.phase, closing(SessionAccountChange.same));
      });

      test('a failed load keeps the stale user: the same account', () async {
        await change(
          userId: 'u1',
          load: SessionUserLoad.failed,
          reloaded: true,
        );

        expect(harness.phase, closing(SessionAccountChange.same));
      });

      test('another account is told apart', () async {
        await change(
          userId: 'u2',
          load: SessionUserLoad.loaded,
          reloaded: true,
        );

        expect(harness.phase, closing(SessionAccountChange.another));
      });

      test('a guest is told apart', () async {
        await change(
          userId: null,
          load: SessionUserLoad.loaded,
          reloaded: true,
        );

        expect(harness.phase, closing(SessionAccountChange.guest));
      });
    });

    test('an active session ignores a user change', () async {
      await change(
        userId: 'u1',
        load: SessionUserLoad.loaded,
        reloaded: true,
      );

      expect(harness.phase, const SessionActive());
    });
  });

  group('ReportAccountStateUseCase', () {
    final restriction = AccountRestriction(
      status: UserStatus.suspended,
      reason: 'Spam',
      blockedUntil: DateTime.utc(2026, 12, 12),
    );

    AccountRestrictionReport restricted({required bool blockedOperation}) =>
        AccountRestrictionReport(
          banned: false,
          statusReason: 'Spam',
          blockedUntil: DateTime.utc(2026, 12, 12),
          blockedOperation: blockedOperation,
        );

    Future<int> report(
      AccountStateReport report, {
      bool userShown = true,
      bool userLoading = false,
      AccountRestriction? shownRestriction,
    }) => harness.report(
      const ReportAccountStateUseCase()(
        ReportAccountStateParams(
          phase: harness.phase,
          report: report,
          userShown: userShown,
          userLoading: userLoading,
          shownRestriction: shownRestriction,
        ),
      ),
    );

    test('a restricted refresh of a shown user loads it again', () async {
      expect(await report(restricted(blockedOperation: false)), 1);
    });

    test('a restricted refresh during a load does not load again', () async {
      expect(
        await report(restricted(blockedOperation: false), userLoading: true),
        0,
      );
    });

    test('a restricted refresh of a guest does not load', () async {
      expect(
        await report(restricted(blockedOperation: false), userShown: false),
        0,
      );
    });

    test('a refused operation always loads again', () async {
      expect(
        await report(
          restricted(blockedOperation: true),
          userShown: false,
          userLoading: true,
        ),
        1,
      );
    });

    test('nothing loads when the shown user has this restriction', () async {
      expect(
        await report(
          restricted(blockedOperation: true),
          shownRestriction: restriction,
        ),
        0,
      );
    });

    test('a pending deletion waits for the guest', () async {
      final dueOn = DateTime.utc(2026, 12, 30);

      expect(await report(AccountDeletionPendingReport(dueOn: dueOn)), 0);

      expect(harness.phase, SessionDeletionNoticePending(dueOn: dueOn));
    });

    test('a restriction leaves the phase alone', () async {
      await report(restricted(blockedOperation: true));

      expect(harness.phase, const SessionActive());
    });
  });

  group('RequestAccountDeletionUseCase', () {
    test(
      'clears the tokens and the saved user, then waits for the notice',
      () async {
        final dueOn = DateTime.utc(2026, 12, 30);

        await harness.run(harness.deletion()(dueOn));

        verify(harness.tokens.clearTokens).called(1);
        verify(harness.users.forgetSavedUser).called(1);
        expect(harness.phase, SessionDeletionNoticePending(dueOn: dueOn));
      },
    );

    test('tokens that cannot be cleared do not stop the notice', () async {
      when(harness.tokens.clearTokens).thenThrow(StateError('locked'));

      await harness.run(harness.deletion()(DateTime.utc(2026, 12, 30)));

      expect(harness.phase, isA<SessionDeletionNoticePending>());
    });
  });

  group('SessionPhase', () {
    test('only an ended session has ended', () {
      for (final phase in const <SessionPhase>[
        SessionActive(),
        SessionStarting(),
        SessionDeletionNoticePending(),
      ]) {
        expect(phase.sessionEnded, isFalse, reason: '$phase');
      }
      for (final phase in const <SessionPhase>[
        SessionExpiredPrompt(staleUserId: 'u1'),
        SessionRevokedNotice(staleUserId: 'u1'),
        SessionReSigningIn(staleUserId: 'u1'),
        SessionClosing(staleUserId: 'u1'),
        SessionEndedSettling(staleUserId: 'u1'),
      ]) {
        expect(phase.sessionEnded, isTrue, reason: '$phase');
      }
    });
  });
}
