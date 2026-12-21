import 'dart:async';

import 'package:client_profile/src/features/account_status/data/repositories/in_memory_account_restriction_repository.dart';
import 'package:client_profile/src/features/log_out/domain/usecases/log_out_use_case.dart';
import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

const _noHook = (beforeSignOut: null);

void main() {
  setUpAll(() => registerFallbackValue(const CurrentUserState()));

  late _MockUserRepository repository;
  late AccountRestrictionRepository restrictions;
  late LogOutUseCase useCase;

  setUp(() {
    repository = _MockUserRepository();
    restrictions = InMemoryAccountRestrictionRepository()
      ..hold(const AccountRestriction(status: UserStatus.banned));
    when(() => repository.state).thenReturn(const CurrentUserState());
    useCase = LogOutUseCase(repository, restrictions);
  });

  test('signs out through the repository', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    final result = await useCase(_noHook);

    expect(result.isRight(), isTrue);
    verify(repository.logOut).called(1);
  });

  test('forgets the signed-in user', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(_noHook);

    verify(repository.cancelLoad).called(1);
    verify(
      () => repository.hold(const CurrentUserState().signedOut()),
    ).called(1);
  });

  test('forgets the restriction of the signed-out account', () async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));

    await useCase(_noHook);

    expect(restrictions.current, isNull);
  });

  test('runs the callback of the caller before the request', () async {
    final steps = <String>[];
    when(repository.logOut).thenAnswer((_) async {
      steps.add('request');
      return const Right<Failure, void>(null);
    });

    await useCase((
      beforeSignOut: () async => steps.add('callback'),
    ));

    expect(steps, ['callback', 'request']);
  });

  testWidgets('a callback slower than the timeout does not block it', (
    tester,
  ) async {
    when(
      repository.logOut,
    ).thenAnswer((_) async => const Right<Failure, void>(null));
    var finished = false;
    unawaited(
      useCase((beforeSignOut: () => Completer<void>().future)).then((_) {
        finished = true;
      }),
    );

    await tester.pump(beforeSignOutTimeout + const Duration(seconds: 1));

    expect(finished, isTrue);
    verify(repository.logOut).called(1);
  });

  test('a remote failure still ends signed out', () async {
    when(repository.logOut).thenAnswer(
      (_) async => const Left<Failure, void>(UnknownFailure(source: 'test')),
    );

    final result = await useCase(_noHook);

    expect(result.isRight(), isTrue);
  });
}

class _MockUserRepository extends Mock implements UserRepository {}
