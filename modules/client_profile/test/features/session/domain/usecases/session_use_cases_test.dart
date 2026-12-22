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
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../support/session_harness.dart';

const _stale = SessionExpiredPrompt(staleUserId: 'u1');

void main() {
  late SessionHarness harness;

  setUpAll(() {
    registerFallbackValue(const AccountRestriction(status: UserStatus.banned));
  });

  setUp(() => harness = SessionHarness());

  group('ReportSessionEndedUseCase', () {
    late ReportSessionEndedUseCase useCase;

    setUp(
      () => useCase = ReportSessionEndedUseCase(
        harness.repository,
        harness.restrictions,
      ),
    );

    Future<int> report(
      SessionEndReason reason, {
      String? userId = 'u1',
      bool canShow = true,
    }) async {
      final result = await useCase(
        ReportSessionEndedParams(
          reason: reason,
          userId: userId,
          canShow: canShow,
        ),
      );
      return result.getOrElse(() => fail('the report failed'));
    }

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

    test('forgets the held restriction on every report', () async {
      await report(SessionEndReason.expired, userId: null);
      await report(SessionEndReason.expired);
      await report(SessionEndReason.revoked);

      verify(harness.restrictions.clear).called(3);
    });
  });

  group('AnswerSessionPromptUseCase', () {
    late AnswerSessionPromptUseCase useCase;

    setUp(() => useCase = AnswerSessionPromptUseCase(harness.repository));

    test('"Sign in" opens the re-sign-in', () async {
      harness.start(_stale);

      await useCase(true);

      expect(harness.phase, const SessionReSigningIn(staleUserId: 'u1'));
    });

    test('"Not now" ends in guest mode', () async {
      harness.start(_stale);

      await useCase(false);

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('an answer without a prompt changes nothing', () async {
      await useCase(true);

      expect(harness.phase, const SessionActive());
    });
  });

  group('AcknowledgeSessionNoticeUseCase', () {
    late AcknowledgeSessionNoticeUseCase useCase;

    setUp(() => useCase = AcknowledgeSessionNoticeUseCase(harness.repository));

    test('a closed revoked popup leads to guest mode', () async {
      harness.start(const SessionRevokedNotice(staleUserId: 'u1'));

      await useCase(const NoParams());

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('a handled deletion notice ends the phase', () async {
      harness.start(const SessionDeletionNoticePending());

      await useCase(const NoParams());

      expect(harness.phase, const SessionActive());
    });

    test('nothing to acknowledge changes nothing', () async {
      harness.start(_stale);

      await useCase(const NoParams());

      expect(harness.phase, _stale);
    });
  });

  group('CloseSessionFlowUseCase', () {
    late CloseSessionFlowUseCase useCase;

    setUp(() => useCase = CloseSessionFlowUseCase(harness.repository));

    test('a re-sign-in closed without a sign-in is guest mode', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await useCase(const NoParams());

      expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
    });

    test('a closing flow whose user loaded makes the session active', () async {
      harness.start(
        const SessionClosing(
          staleUserId: 'u1',
          accountChange: SessionAccountChange.same,
        ),
      );

      await useCase(const NoParams());

      expect(harness.phase, const SessionActive());
    });

    test(
      'a start whose user loaded or failed makes the session active',
      () async {
        harness.start(const SessionStarting(load: SessionUserLoad.loaded));
        await useCase(const NoParams());
        expect(harness.phase, const SessionActive());

        harness.start(const SessionStarting(load: SessionUserLoad.failed));
        await useCase(const NoParams());
        expect(harness.phase, const SessionActive());
      },
    );

    test('a flow that still waits for its user stays', () async {
      harness.start(const SessionClosing(staleUserId: 'u1'));
      await useCase(const NoParams());
      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));

      harness.start(const SessionStarting());
      await useCase(const NoParams());
      expect(harness.phase, const SessionStarting());
    });
  });

  group('EndSignInPushUseCase', () {
    test('records that the push ended, once', () async {
      final useCase = EndSignInPushUseCase(harness.repository);
      final seen = <SessionPhase>[];
      harness.repository.changes.listen(seen.add);
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await useCase(const NoParams());
      await useCase(const NoParams());
      await pumpEventQueue();

      expect(seen, [
        const SessionReSigningIn(staleUserId: 'u1'),
        const SessionReSigningIn(staleUserId: 'u1', pushEnded: true),
      ]);
    });

    test('outside a re-sign-in it changes nothing', () async {
      await EndSignInPushUseCase(harness.repository)(const NoParams());

      expect(harness.phase, const SessionActive());
    });
  });

  group('StartSessionUseCase', () {
    late StartSessionUseCase useCase;

    setUp(() => useCase = StartSessionUseCase(harness.repository));

    test('a sign-in starts the session', () async {
      await useCase(const NoParams());

      expect(harness.phase, const SessionStarting());
    });

    test('a sign-in after an expired session ends the re-sign-in', () async {
      harness.start(const SessionReSigningIn(staleUserId: 'u1'));

      await useCase(const NoParams());

      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
    });

    test('a second sign-in while one runs is ignored', () async {
      harness.start(const SessionStarting(load: SessionUserLoad.loaded));
      await useCase(const NoParams());
      expect(
        harness.phase,
        const SessionStarting(load: SessionUserLoad.loaded),
      );

      harness.start(const SessionClosing(staleUserId: 'u1'));
      await useCase(const NoParams());
      expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
    });
  });

  group('ChangeSessionUserUseCase', () {
    late ChangeSessionUserUseCase useCase;

    setUp(() => useCase = ChangeSessionUserUseCase(harness.repository));

    group('a session that ended', () {
      setUp(
        () => harness.start(const SessionEndedSettling(staleUserId: 'u1')),
      );

      test('keeps the stale user while it is shown', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.pending,
          ),
        );
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.failed,
          ),
        );

        expect(harness.phase, const SessionEndedSettling(staleUserId: 'u1'));
      });

      test('forgets it once the user is a guest', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.loaded,
          ),
        );

        expect(harness.phase, const SessionActive());
      });

      test('forgets it once another user is held', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u2',
            load: SessionUserLoad.loaded,
          ),
        );

        expect(harness.phase, const SessionActive());
      });
    });

    group('a pending deletion notice', () {
      setUp(() => harness.start(const SessionDeletionNoticePending()));

      test('waits for a loaded guest', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.loaded,
          ),
        );
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.pending,
          ),
        );
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.failed,
          ),
        );

        expect(harness.phase, const SessionDeletionNoticePending());
      });

      test('knows the guest once it loaded', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.loaded,
          ),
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
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.loaded,
          ),
        );

        expect(harness.phase, const SessionStarting());
      });

      test('ignores a load that is still running', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.pending,
            reloaded: true,
          ),
        );

        expect(harness.phase, const SessionStarting());
      });

      test('knows that a user loaded', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.loaded,
            reloaded: true,
          ),
        );

        expect(
          harness.phase,
          const SessionStarting(load: SessionUserLoad.loaded),
        );
      });

      test('knows that the load failed with no user', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.failed,
            reloaded: true,
          ),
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
          await useCase(
            const ChangeSessionUserParams(
              userId: 'u1',
              load: SessionUserLoad.loaded,
            ),
          );
          await useCase(
            const ChangeSessionUserParams(
              userId: 'u1',
              load: SessionUserLoad.pending,
              reloaded: true,
            ),
          );

          expect(harness.phase, const SessionClosing(staleUserId: 'u1'));
        },
      );

      test('the same account closes onto the same screen', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.loaded,
            reloaded: true,
          ),
        );

        expect(harness.phase, closing(SessionAccountChange.same));
      });

      test('a failed load keeps the stale user: the same account', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u1',
            load: SessionUserLoad.failed,
            reloaded: true,
          ),
        );

        expect(harness.phase, closing(SessionAccountChange.same));
      });

      test('another account is told apart', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: 'u2',
            load: SessionUserLoad.loaded,
            reloaded: true,
          ),
        );

        expect(harness.phase, closing(SessionAccountChange.another));
      });

      test('a guest is told apart', () async {
        await useCase(
          const ChangeSessionUserParams(
            userId: null,
            load: SessionUserLoad.loaded,
            reloaded: true,
          ),
        );

        expect(harness.phase, closing(SessionAccountChange.guest));
      });
    });

    test('an active session ignores a user change', () async {
      await useCase(
        const ChangeSessionUserParams(
          userId: 'u1',
          load: SessionUserLoad.loaded,
          reloaded: true,
        ),
      );

      expect(harness.phase, const SessionActive());
    });
  });

  group('ReportAccountStateUseCase', () {
    late ReportAccountStateUseCase useCase;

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

    setUp(
      () => useCase = ReportAccountStateUseCase(
        harness.repository,
        harness.restrictions,
      ),
    );

    Future<int> report(
      AccountStateReport report, {
      bool userShown = true,
      bool userLoading = false,
      AccountRestriction? shownRestriction,
    }) async {
      final result = await useCase(
        ReportAccountStateParams(
          report: report,
          userShown: userShown,
          userLoading: userLoading,
          shownRestriction: shownRestriction,
        ),
      );
      return result.getOrElse(() => fail('the report failed'));
    }

    test('the reported restriction is held', () async {
      await report(restricted(blockedOperation: false));

      verify(() => harness.restrictions.hold(restriction)).called(1);
    });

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

    test('a ban is held as a ban', () async {
      await report(const AccountRestrictionReport(banned: true));

      verify(
        () => harness.restrictions.hold(
          const AccountRestriction(status: UserStatus.banned),
        ),
      ).called(1);
    });

    test('a pending deletion forgets the restriction and waits for the '
        'guest', () async {
      final dueOn = DateTime.utc(2026, 12, 30);

      expect(await report(AccountDeletionPendingReport(dueOn: dueOn)), 0);

      verify(harness.restrictions.clear).called(1);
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

        final result = await RequestAccountDeletionUseCase(
          harness.repository,
          harness.users,
        )(dueOn);

        expect(result.isRight(), isTrue);
        verify(harness.tokens.clearTokens).called(1);
        verify(harness.users.forgetSavedUser).called(1);
        expect(harness.phase, SessionDeletionNoticePending(dueOn: dueOn));
      },
    );

    test('tokens that cannot be cleared do not stop the notice', () async {
      when(harness.tokens.clearTokens).thenThrow(StateError('locked'));

      final result = await RequestAccountDeletionUseCase(
        harness.repository,
        harness.users,
      )(DateTime.utc(2026, 12, 30));

      expect(result.isRight(), isTrue);
      expect(harness.phase, isA<SessionDeletionNoticePending>());
    });
  });

  group('WatchSessionPhaseUseCase', () {
    test('reads the phase and its changes', () async {
      final useCase = WatchSessionPhaseUseCase(harness.repository);
      final seen = <SessionPhase>[];
      useCase
          .connect(const NoParams())
          .listen(
            (change) => seen.add(change.getOrElse(() => fail('no phase'))),
          );

      harness.start(_stale);
      await pumpEventQueue();

      expect(useCase.current, _stale);
      expect(useCase.current.sessionEnded, isTrue);
      expect(seen, [_stale]);
      await useCase.disconnect();
    });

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
