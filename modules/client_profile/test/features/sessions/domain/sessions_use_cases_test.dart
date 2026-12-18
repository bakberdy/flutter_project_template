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
      [thisDevice, tablet],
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

  group('RevokeSessionUseCase', () {
    test('revokes one session', () async {
      when(() => repo.revoke(any())).thenAnswer((_) async => const Right(unit));

      final result = await RevokeSessionUseCase(repo)('s-2');

      expect(result.isRight(), isTrue);
      verify(() => repo.revoke('s-2')).called(1);
    });

    test('a session that is already gone counts as revoked', () async {
      when(
        () => repo.revoke(any()),
      ).thenAnswer((_) async => const Left(_notFound));

      expect((await RevokeSessionUseCase(repo)('s-2')).isRight(), isTrue);
      verifyNever(() => analytics.track(any()));
    });

    test('another failure is tracked once and returned', () async {
      when(
        () => repo.revoke(any()),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));

      expect((await RevokeSessionUseCase(repo)('s-2')).isLeft(), isTrue);
      verify(() => analytics.track(any())).called(1);
    });
  });

  group('RevokeOtherSessionsUseCase', () {
    test('revokes every session but this one, one after another', () async {
      when(() => repo.revoke(any())).thenAnswer((_) async => const Right(unit));

      final result = await RevokeOtherSessionsUseCase(
        RevokeSessionUseCase(repo),
      )([thisDevice, tablet, browser]);

      expect(result.isRight(), isTrue);
      verify(() => repo.revoke('s-2')).called(1);
      verify(() => repo.revoke('s-3')).called(1);
      verifyNever(() => repo.revoke('s-1'));
    });

    test('the first failure stops the run', () async {
      when(
        () => repo.revoke('s-2'),
      ).thenAnswer((_) async => const Left(NoConnectionFailure(source: 't')));
      when(() => repo.revoke('s-3')).thenAnswer((_) async => const Right(unit));

      final result = await RevokeOtherSessionsUseCase(
        RevokeSessionUseCase(repo),
      )([thisDevice, tablet, browser]);

      expect(result.isLeft(), isTrue);
      verifyNever(() => repo.revoke('s-3'));
    });

    test('with no other session nothing is sent', () async {
      final result = await RevokeOtherSessionsUseCase(
        RevokeSessionUseCase(repo),
      )([thisDevice]);

      expect(result.isRight(), isTrue);
      verifyNever(() => repo.revoke(any()));
    });
  });
}
