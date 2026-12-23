import 'package:client_profile/src/features/own_profile/domain/entities/own_profile.dart';
import 'package:client_profile/src/features/own_profile/domain/repositories/own_profile_repository.dart';
import 'package:client_profile/src/features/own_profile/domain/usecases/get_own_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/own_profile_fixtures.dart';

class _MockRepository extends Mock implements OwnProfileRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockAnalyticsProvider analytics;
  late GetOwnProfileUseCase useCase;

  setUpAll(() => registerFallbackValue(const AnalyticsEvent(name: 'fallback')));

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
    useCase = GetOwnProfileUseCase(repository);
  });

  tearDown(() => sl.unregister<Analytics>());

  test('returns the profile and tracks nothing', () async {
    when(
      repository.getOwnProfile,
    ).thenAnswer((_) async => Right<Failure, OwnProfile>(profile()));

    final result = await useCase(const NoParams());

    expect(result, Right<Failure, OwnProfile>(profile()));
    verifyNever(() => analytics.track(any()));
  });

  test('returns a failure and tracks it without profile values', () async {
    const failure = NoConnectionFailure(source: 'test');
    when(
      repository.getOwnProfile,
    ).thenAnswer((_) async => const Left<Failure, OwnProfile>(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, OwnProfile>(failure));
    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    expect(event.name, 'own_profile_get_usecase_failure');
    expect(event.properties.toString(), isNot(contains('Aida')));
  });
}
