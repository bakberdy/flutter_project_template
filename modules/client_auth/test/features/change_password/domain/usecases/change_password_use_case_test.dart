import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_password/domain/failures/change_password_failure.dart';
import 'package:client_auth/src/features/change_password/domain/repositories/password_repository.dart';
import 'package:client_auth/src/features/change_password/domain/usecases/change_password_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements PasswordRepository {}

class _MockAnalytics extends Mock implements AnalyticsProvider {}

void main() {
  late _MockRepository repository;
  late _MockAnalytics analytics;
  late ChangePasswordUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
  });

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalytics();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
    useCase = ChangePasswordUseCase(repository);
  });

  tearDown(() => sl.unregister<Analytics>());

  void answer(Either<Failure, void> result) => when(
    () => repository.change(userId: any(named: 'userId')),
  ).thenAnswer((_) async => result);

  AnalyticsEvent tracked() =>
      verify(() => analytics.track(captureAny())).captured.single
          as AnalyticsEvent;

  test('changes the password of the signed-in account', () async {
    answer(const Right(null));

    final result = await useCase('user-1');

    expect(result.isRight(), isTrue);
    verify(() => repository.change(userId: 'user-1')).called(1);
    final event = tracked();
    expect(event.name, 'auth_change_password_usecase_success');
    expect(event.properties, isNull);
  });

  test('without a known account the browser stays closed', () async {
    final result = await useCase(null);

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<UnauthorizedFailure>(),
    );
    verifyNever(() => repository.change(userId: any(named: 'userId')));
    expect(tracked().name, 'auth_change_password_usecase_failure');
  });

  test('a closed browser is tracked as closed, not as a failure', () async {
    answer(const Left(BrowserSignInCancelledFailure(source: 'test')));

    final result = await useCase('user-1');

    expect(result.isLeft(), isTrue);
    expect(tracked().name, 'auth_change_password_usecase_closed');
  });

  test('a failure is tracked, without the account', () async {
    answer(const Left(AnotherAccountChangedFailure(source: 'test')));

    await useCase('user-1');

    final event = tracked();
    expect(event.name, 'auth_change_password_usecase_failure');
    expect('${event.properties}', isNot(contains('user-1')));
  });
}
