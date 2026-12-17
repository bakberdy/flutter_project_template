import 'package:client_profile/src/features/public_profile/domain/entities/public_profile.dart';
import 'package:client_profile/src/features/public_profile/domain/failures/user_deleted_failure.dart';
import 'package:client_profile/src/features/public_profile/domain/repositories/public_profile_repository.dart';
import 'package:client_profile/src/features/public_profile/domain/usecases/get_public_profile_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/public_profile_fixtures.dart';

class _MockRepository extends Mock implements PublicProfileRepository {}

class _MockAnalyticsProvider extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockAnalyticsProvider analytics;
  late GetPublicProfileUseCase useCase;

  setUpAll(() => registerFallbackValue(const AnalyticsEvent(name: 'fallback')));

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalyticsProvider();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    useCase = GetPublicProfileUseCase(repository);
  });

  test('returns the profile and tracks nothing', () async {
    when(() => repository.getPublicProfile('u-2')).thenAnswer(
      (_) async => Right<Failure, PublicProfile>(publicProfile()),
    );

    final result = await useCase(const GetPublicProfileParams('u-2'));

    expect(result, Right<Failure, PublicProfile>(publicProfile()));
    verifyNever(() => analytics.track(any()));
  });

  test('returns a failure and tracks it without the id or values', () async {
    const failure = UserDeletedFailure(
      source: 'test',
      details: FailureDetails(statusCode: 410, errorCode: 'USER_DELETED'),
    );
    when(() => repository.getPublicProfile('u-2')).thenAnswer(
      (_) async => const Left<Failure, PublicProfile>(failure),
    );

    final result = await useCase(const GetPublicProfileParams('u-2'));

    expect(result, const Left<Failure, PublicProfile>(failure));
    final event =
        verify(() => analytics.track(captureAny())).captured.single
            as AnalyticsEvent;
    expect(event.name, 'public_profile_get_usecase_failure');
    expect(event.properties.toString(), isNot(contains('u-2')));
    expect(event.properties.toString(), contains('USER_DELETED'));
  });
}
