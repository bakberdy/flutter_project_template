import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/domain/usecases/get_current_user_use_case.dart';

void main() {
  late _MockUserRepository repository;
  late AccountRestrictionRepository holder;
  late GetCurrentUserUseCase useCase;

  setUp(() {
    repository = _MockUserRepository();
    when(repository.hasSession).thenAnswer((_) async => const Right(true));
    when(repository.forgetSavedUser).thenAnswer((_) async => const Right(null));
    when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(_user));
    holder = _HeldRestriction();
    useCase = GetCurrentUserUseCase(repository, holder);
  });

  test(
    'returns unauthenticated without requesting user when session is absent',
    () async {
      when(repository.hasSession).thenAnswer((_) async => const Right(false));

      final result = await useCase(_params);

      expect(result, const Right<Failure, User?>(null));
      verify(repository.forgetSavedUser).called(1);
      verifyNever(
        () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      );
    },
  );

  test('an unreadable session is a failure', () async {
    const failure = UnknownFailure(source: 'test');
    when(repository.hasSession).thenAnswer((_) async => const Left(failure));

    expect(await useCase(_params), const Left<Failure, User?>(failure));
    verifyNever(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    );
  });

  test('loads current user when session exists', () async {
    final result = await useCase(_params);

    expect(result, Right<Failure, User?>(_user));
    verify(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).called(1);
  });

  group('restricted accounts', () {
    User statusOf(UserStatus status) => User(
      id: 'user-id',
      email: '',
      status: status,
      isVerified: true,
      createdAt: DateTime.utc(2026),
    );

    void answer(UserStatus status) => when(
      () => repository.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((_) async => Right<Failure, User>(statusOf(status)));

    test('adds the held details to a suspended account', () async {
      final restriction = AccountRestriction(
        status: UserStatus.suspended,
        reason: 'Spam',
        blockedUntil: DateTime.utc(2026, 12, 12),
      );
      holder.hold(restriction);
      answer(UserStatus.suspended);

      final result = await useCase(_params);

      expect(
        result.fold((_) => null, (user) => user),
        statusOf(UserStatus.suspended).withRestriction(restriction),
      );
    });

    test('a banned account without held details gets its status', () async {
      answer(UserStatus.banned);

      final result = await useCase(_params);

      expect(
        result.fold((_) => null, (user) => user)?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('details of another status are not used', () async {
      holder.hold(
        const AccountRestriction(status: UserStatus.suspended, reason: 'old'),
      );
      answer(UserStatus.banned);

      final result = await useCase(_params);

      expect(
        result.fold((_) => null, (user) => user)?.restriction,
        const AccountRestriction(status: UserStatus.banned),
      );
    });

    test('an active answer does not wipe freshly held details', () async {
      const held = AccountRestriction(status: UserStatus.suspended);
      holder.hold(held);
      answer(UserStatus.active);

      final result = await useCase(_params);

      expect(result.fold((_) => null, (user) => user)?.restriction, isNull);
      expect(holder.current, held);
    });

    test('restricted, then deleted: no restriction on the user', () async {
      holder.hold(const AccountRestriction(status: UserStatus.suspended));
      answer(UserStatus.deleted);

      final result = await useCase(_params);

      expect(result.fold((_) => null, (user) => user)?.restriction, isNull);
    });

    test('a guest leaves the holder alone', () async {
      const held = AccountRestriction(status: UserStatus.suspended);
      holder.hold(held);
      when(repository.hasSession).thenAnswer((_) async => const Right(false));

      await useCase(_params);

      expect(holder.current, held);
    });
  });
}

const _params = (cancelToken: null, timeout: null);

final _user = User(
  id: 'user-id',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockUserRepository extends Mock implements UserRepository {}

class _HeldRestriction extends Fake implements AccountRestrictionRepository {
  @override
  AccountRestriction? current;

  @override
  void hold(AccountRestriction restriction) => current = restriction;

  @override
  void clear() => current = null;
}
