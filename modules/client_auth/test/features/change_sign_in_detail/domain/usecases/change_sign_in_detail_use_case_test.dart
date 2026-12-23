import 'package:client_auth/src/common/domain/entities/sign_in_detail.dart';
import 'package:client_auth/src/common/domain/failures/browser_sign_in_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/failures/change_sign_in_detail_failure.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/repositories/sign_in_detail_repository.dart';
import 'package:client_auth/src/features/change_sign_in_detail/domain/usecases/change_sign_in_detail_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements SignInDetailRepository {}

class _MockAnalytics extends Mock implements AnalyticsProvider {}

const _password = ChangeSignInDetailParams(
  detail: SignInDetail.password,
  userId: 'user-1',
);
const _email = ChangeSignInDetailParams(
  detail: SignInDetail.email,
  userId: 'user-1',
);

void main() {
  late _MockRepository repository;
  late _MockAnalytics analytics;
  late ChangeSignInDetailUseCase useCase;

  setUpAll(() {
    registerFallbackValue(const AnalyticsEvent(name: 'fallback'));
    registerFallbackValue(SignInDetail.password);
  });

  setUp(() {
    repository = _MockRepository();
    analytics = _MockAnalytics();
    when(() => analytics.track(any())).thenAnswer((_) async {});
    sl.registerSingleton(Analytics([analytics]));
    useCase = ChangeSignInDetailUseCase(repository);
  });

  tearDown(() => sl.unregister<Analytics>());

  void answer(Either<Failure, void> result) => when(
    () => repository.change(any(), userId: any(named: 'userId')),
  ).thenAnswer((_) async => result);

  AnalyticsEvent tracked() =>
      verify(() => analytics.track(captureAny())).captured.single
          as AnalyticsEvent;

  test('changes the detail of the signed-in account', () async {
    answer(const Right(null));

    final result = await useCase(_password);

    expect(result.isRight(), isTrue);
    verify(
      () => repository.change(SignInDetail.password, userId: 'user-1'),
    ).called(1);
    final event = tracked();
    expect(event.name, 'auth_change_sign_in_detail_usecase_success');
    expect(event.properties, {'detail': 'password'});
  });

  test('without a known account the browser stays closed', () async {
    final result = await useCase(
      const ChangeSignInDetailParams(detail: SignInDetail.email, userId: null),
    );

    expect(
      result.fold((failure) => failure, (_) => null),
      isA<UnauthorizedFailure>(),
    );
    verifyNever(() => repository.change(any(), userId: any(named: 'userId')));
    expect(tracked().name, 'auth_change_sign_in_detail_usecase_failure');
  });

  test('a closed browser is tracked as closed, not as a failure', () async {
    answer(const Left(BrowserSignInCancelledFailure(source: 'test')));

    final result = await useCase(_email);

    expect(result.isLeft(), isTrue);
    final event = tracked();
    expect(event.name, 'auth_change_sign_in_detail_usecase_closed');
    expect(event.properties, {'detail': 'email'});
  });

  test('a failure is tracked, without the account', () async {
    answer(const Left(AnotherAccountChangedFailure(source: 'test')));

    await useCase(_password);

    final event = tracked();
    expect(event.name, 'auth_change_sign_in_detail_usecase_failure');
    expect(event.properties?['detail'], 'password');
    expect('${event.properties}', isNot(contains('user-1')));
  });
}
