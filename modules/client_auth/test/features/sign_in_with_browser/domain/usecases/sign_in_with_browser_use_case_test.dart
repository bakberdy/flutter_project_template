import 'package:client_auth/src/features/sign_in_with_browser/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/repositories/browser_sign_in_repository.dart';
import 'package:client_auth/src/features/sign_in_with_browser/domain/usecases/sign_in_with_browser_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

class _MockRepository extends Mock implements BrowserSignInRepository {}

class _MockRestrictions extends Mock implements AccountRestrictionRepository {}

class _MockAnalytics extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockRestrictions restrictions;
  late _MockAnalytics analytics;
  late SignInWithBrowserUseCase useCase;

  setUpAll(
    () => registerFallbackValue(const AnalyticsEvent(name: 'fallback')),
  );

  setUp(() {
    repository = _MockRepository();
    restrictions = _MockRestrictions();
    analytics = _MockAnalytics();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    Analytics.initialize([analytics]);
    useCase = SignInWithBrowserUseCase(repository, restrictions);
  });

  tearDown(() => Analytics.initialize([]));

  void answer(Either<Failure, void> result) => when(
    () => repository.signIn(SignInMode.register),
  ).thenAnswer((_) async => result);

  AnalyticsEvent tracked() =>
      verify(() => analytics.track(captureAny())).captured.single
          as AnalyticsEvent;

  test('a new session forgets the restriction of an earlier one', () async {
    answer(const Right(null));

    final result = await useCase(SignInMode.register);

    expect(result.isRight(), isTrue);
    verify(restrictions.clear).called(1);
    expect(tracked().name, 'auth_browser_sign_in_usecase_success');
  });

  test('a closed browser is tracked as cancelled, not as a failure', () async {
    answer(const Left(BrowserSignInCancelledFailure(source: 'test')));

    final result = await useCase(SignInMode.register);

    expect(result.isLeft(), isTrue);
    verifyNever(restrictions.clear);
    final event = tracked();
    expect(event.name, 'auth_browser_sign_in_usecase_cancelled');
    expect(event.properties, {'mode': 'register'});
  });

  test('a failure is tracked', () async {
    answer(const Left(NoBrowserFailure(source: 'test')));

    await useCase(SignInMode.register);

    verifyNever(restrictions.clear);
    expect(tracked().name, 'auth_browser_sign_in_usecase_failure');
  });
}
