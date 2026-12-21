import 'package:client_profile/src/features/sessions/domain/entities/session_list.dart';
import 'package:client_profile/src/features/sessions/domain/entities/sessions_change.dart';
import 'package:client_profile/src/features/sessions/domain/repositories/sessions_repository.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/get_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_other_sessions_use_case.dart';
import 'package:client_profile/src/features/sessions/domain/usecases/revoke_session_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/session_fixtures.dart';

class _MockRepo extends Mock implements SessionsRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

const _notFound = BackendFailure(
  source: 't',
  message: 'x',
  details: FailureDetails(statusCode: 404, errorCode: 'SESSION_NOT_FOUND'),
);

void main() {
  late _MockRepo repo;
  late _MockAnalyticsProvider analytics;

  setUp(() {
    repo = _MockRepo();
    analytics = _MockAnalyticsProvider();
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
  });

  tearDown(() => Analytics.initialize([]));

  test('GetSessionsUseCase lists the sessions; a failure is tracked', () async {
    when(
      () => repo.list(),
    ).thenAnswer((_) async => Right([thisDevice, tablet]));
    expect(
      (await GetSessionsUseCase(repo)(const NoParams()))
          .toOption()
          .toNullable(),
      SessionList([thisDevice, tablet]),
    );

    when(
      () => repo.list(),
    ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
    expect(
      (await GetSessionsUseCase(repo)(const NoParams())).isLeft(),
      isTrue,
    );
    verify(() => analytics.track(any())).called(1);
  });

  group('SessionList', () {
    test('splits this device from the others', () {
      final sessions = SessionList([thisDevice, tablet]);

      expect(sessions.current, [thisDevice]);
      expect(sessions.others, [tablet]);
      expect(sessions.canRevokeOthers, isTrue);
      expect(SessionList([thisDevice]).canRevokeOthers, isFalse);
    });
  });

  group('RevokeSessionUseCase', () {
    final shown = SessionList([thisDevice, tablet, browser]);

    test('revokes one session and returns the sessions left', () async {
      when(() => repo.revoke(any())).thenAnswer((_) async => const Right(unit));

      final result = await RevokeSessionUseCase(
        repo,
      )(RevokeSessionParams(sessions: shown, sessionId: 's-2'));

      expect(
        result.toOption().toNullable(),
        SessionsChange(sessions: SessionList([thisDevice, browser])),
      );
      verify(() => repo.revoke('s-2')).called(1);
    });

    test('revoking this device signs it out', () async {
      when(() => repo.revoke(any())).thenAnswer((_) async => const Right(unit));

      final result = await RevokeSessionUseCase(
        repo,
      )(RevokeSessionParams(sessions: shown, sessionId: 's-1'));

      expect(result.toOption().toNullable()?.signedOutThisDevice, isTrue);
    });

    test('a session that is already gone counts as revoked', () async {
      when(
        () => repo.revoke(any()),
      ).thenAnswer((_) async => const Left(_notFound));

      final result = await RevokeSessionUseCase(
        repo,
      )(RevokeSessionParams(sessions: shown, sessionId: 's-2'));

      expect(result.isRight(), isTrue);
      verifyNever(() => analytics.track(any()));
    });

    test('another failure is tracked once and returned', () async {
      when(
        () => repo.revoke(any()),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      final result = await RevokeSessionUseCase(
        repo,
      )(RevokeSessionParams(sessions: shown, sessionId: 's-2'));

      expect(result.isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('RevokeOtherSessionsUseCase', () {
    RevokeOtherSessionsUseCase useCase() => RevokeOtherSessionsUseCase(
      RevokeSessionUseCase(repo),
      GetSessionsUseCase(repo),
    );

    test('revokes every session but this one, one after another', () async {
      when(() => repo.revoke(any())).thenAnswer((_) async => const Right(unit));

      final result = await useCase()(
        SessionList([thisDevice, tablet, browser]),
      );

      expect(
        result.toOption().toNullable(),
        SessionsChange(sessions: SessionList([thisDevice])),
      );
      verify(() => repo.revoke('s-2')).called(1);
      verify(() => repo.revoke('s-3')).called(1);
      verifyNever(() => repo.revoke('s-1'));
    });

    test(
      'the first failure stops the run and the list is read again',
      () async {
        const failure = NoConnectionFailure(source: 't');
        when(
          () => repo.revoke('s-2'),
        ).thenAnswer((_) async => const Left(failure));
        when(() => repo.revoke('s-3'))
            .thenAnswer((_) async => const Right(unit));
        when(
          () => repo.list(),
        ).thenAnswer((_) async => Right([thisDevice, tablet]));

        final result = await useCase()(
          SessionList([thisDevice, tablet, browser]),
        );

        expect(
          result.toOption().toNullable(),
          SessionsChange(
            sessions: SessionList([thisDevice, tablet]),
            failure: failure,
          ),
        );
        verifyNever(() => repo.revoke('s-3'));
      },
    );

    test('a read that fails after a failure keeps the list shown', () async {
      const failure = NoConnectionFailure(source: 't');
      when(
        () => repo.revoke(any()),
      ).thenAnswer((_) async => const Left(failure));
      when(() => repo.list()).thenAnswer((_) async => const Left(failure));
      final shown = SessionList([thisDevice, tablet]);

      final result = await useCase()(shown);

      expect(result.toOption().toNullable()?.sessions, shown);
    });

    test('with no other session nothing is sent', () async {
      final result = await useCase()(SessionList([thisDevice]));

      expect(result.isRight(), isTrue);
      verifyNever(() => repo.revoke(any()));
    });
  });
}
