import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

import '../../../../support/user_repository_fixture.dart';

void main() {
  late MockUserRemoteDataSource remote;
  late MockUserLocalDataSource local;
  late MockTokenStorage tokenStorage;
  late Lock sessionLock;
  late UserRepository repository;

  setUp(() {
    remote = MockUserRemoteDataSource();
    local = newUserLocalDataSource();
    tokenStorage = MockTokenStorage();
    sessionLock = Lock();
    when(() => remote.logOut()).thenAnswer((_) async {});
    when(() => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => _account);
    when(() => tokenStorage.clearTokens()).thenAnswer((_) async {});
    when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
    repository = newUserRepository(
      remote: remote,
      local: local,
      tokenStorage: tokenStorage,
      sessionLock: sessionLock,
    );
  });

  group('logout', () {
    test('clears the local tokens after a successful request', () async {
      final result = await repository.logOut();

      expect(result.isRight(), isTrue);
      verify(() => remote.logOut()).called(1);
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('clears the local tokens when the request fails', () async {
      when(() => remote.logOut()).thenThrow(Exception('offline'));

      final result = await repository.logOut();

      expect(result.isLeft(), isTrue);
      verify(() => remote.logOut()).called(1);
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('clears the local tokens when an answer cannot be read', () async {
      when(() => remote.logOut()).thenThrow(TypeError());

      final result = await repository.logOut();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('empties the saved user', () async {
      await repository.logOut();

      verify(local.delete).called(1);
    });

    test('clears the pair a running renewal saves', () async {
      final renewed = Completer<void>();
      String? stored = 'old';
      when(tokenStorage.clearTokens).thenAnswer((_) async => stored = null);
      final renewal = sessionLock.synchronized(() async {
        await renewed.future;
        stored = 'new';
      });

      final loggedOut = repository.logOut();
      await pumpEventQueue();
      renewed.complete();
      await renewal;
      await loggedOut;

      expect(stored, isNull);
    });
  });

  group('a loaded user', () {
    test('is saved on the device', () async {
      final result = await repository.getCurrentUser();
      await pumpEventQueue();

      expect(result.isRight(), isTrue);
      verify(() => local.write(any())).called(1);
    });

    test('that cannot be saved is still returned', () async {
      when(() => local.write(any())).thenThrow(Exception('storage'));

      final result = await repository.getCurrentUser();
      await pumpEventQueue();

      expect(result.isRight(), isTrue);
    });

    test(
      'is returned while a token renewal runs, and saved after it',
      () async {
        final renewed = Completer<void>();
        final renewal = sessionLock.synchronized(() => renewed.future);

        final result = await repository.getCurrentUser();
        await pumpEventQueue();

        expect(result.isRight(), isTrue);
        verifyNever(() => local.write(any()));

        renewed.complete();
        await renewal;
        await pumpEventQueue();

        verify(() => local.write(any())).called(1);
      },
    );

    test('that arrives after a log-out is not saved', () async {
      final answer = Completer<AccountModel>();
      when(
        () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) => answer.future);
      when(tokenStorage.clearTokens).thenAnswer((_) async {
        when(tokenStorage.containsRefreshToken).thenAnswer((_) async => false);
      });

      final load = repository.getCurrentUser();
      await repository.logOut();
      answer.complete(_account);
      await load;
      await pumpEventQueue();

      verifyNever(() => local.write(any()));
    });

    test('is not left behind by a log-out that runs meanwhile', () async {
      User? saved;
      final writing = Completer<void>();
      when(() => local.write(any())).thenAnswer((_) async {
        await writing.future;
        saved = _account;
      });
      when(local.delete).thenAnswer((_) async => saved = null);

      final load = repository.getCurrentUser();
      await pumpEventQueue();
      final loggedOut = repository.logOut();
      await pumpEventQueue();
      writing.complete();
      await load;
      await loggedOut;
      await pumpEventQueue();

      expect(saved, isNull);
    });

    test('that failed to load saves nothing', () async {
      when(
        () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      ).thenThrow(Exception('offline'));

      final result = await repository.getCurrentUser();

      expect(result.isLeft(), isTrue);
      verifyNever(() => local.write(any()));
    });

    test('that cannot be read from the answer is a failure', () async {
      when(
        () => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')),
      ).thenThrow(TypeError());

      final result = await repository.getCurrentUser();

      expect(
        result.fold((failure) => failure, (_) => null),
        isA<InvalidResponseFailure>(),
      );
      verifyNever(() => local.write(any()));
    });
  });

  group('the saved user', () {
    test('is read from the device', () async {
      when(local.read).thenAnswer((_) async => _account);

      final saved = await repository.savedUser();

      expect(saved.getOrElse(() => null), _account);
    });

    test('that cannot be read is a failure', () async {
      when(local.read).thenThrow(Exception('storage'));

      expect((await repository.savedUser()).isLeft(), isTrue);
    });

    test('can be emptied, and a storage error is a failure', () async {
      expect((await repository.forgetSavedUser()).isRight(), isTrue);

      when(local.delete).thenThrow(Exception('storage'));

      expect((await repository.forgetSavedUser()).isLeft(), isTrue);
    });
  });

  test('a session that cannot be read is a failure', () async {
    expect((await repository.hasSession()).getOrElse(() => false), isTrue);

    when(tokenStorage.containsRefreshToken).thenThrow(Exception('storage'));

    expect((await repository.hasSession()).isLeft(), isTrue);
  });
}

final _account = AccountModel(
  id: 'user-1',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);
