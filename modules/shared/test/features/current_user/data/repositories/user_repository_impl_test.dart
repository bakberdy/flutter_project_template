import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';
import 'package:shared/src/features/current_user/data/repositories/user_repository_impl.dart';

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
    when(() => remote.logOut(refreshToken: any(named: 'refreshToken')))
        .thenAnswer((_) async {});
    when(() => remote.getCurrentUser(cancelToken: any(named: 'cancelToken')))
        .thenAnswer((_) async => _account);
    when(() => tokenStorage.clearTokens()).thenAnswer((_) async {});
    when(tokenStorage.containsRefreshToken).thenAnswer((_) async => true);
    when(tokenStorage.getRefreshToken).thenAnswer((_) async => 'refresh-1');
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
      verify(() => remote.logOut(refreshToken: 'refresh-1')).called(1);
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('clears the local tokens when the request fails', () async {
      when(() => remote.logOut(refreshToken: any(named: 'refreshToken')))
          .thenThrow(Exception('offline'));

      final result = await repository.logOut();

      expect(result.isLeft(), isTrue);
      verify(() => remote.logOut(refreshToken: 'refresh-1')).called(1);
      verify(() => tokenStorage.clearTokens()).called(1);
    });

    test('clears the local tokens when an answer cannot be read', () async {
      when(() => remote.logOut(refreshToken: any(named: 'refreshToken')))
          .thenThrow(TypeError());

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

    test('asks the service nothing without a session', () async {
      when(tokenStorage.getRefreshToken).thenAnswer((_) async => null);

      expect((await repository.logOut()).isRight(), isTrue);

      verifyNever(
        () => remote.logOut(refreshToken: any(named: 'refreshToken')),
      );
      verify(tokenStorage.clearTokens).called(1);
      verify(local.delete).called(1);
    });

    test('ends the session with the refresh token a running renewal saves, '
        'and clears the pair', () async {
      final renewed = Completer<void>();
      String? stored = 'old';
      when(tokenStorage.getRefreshToken).thenAnswer((_) async => stored);
      when(tokenStorage.clearTokens).thenAnswer((_) async => stored = null);
      final renewal = sessionLock.synchronized(() async {
        await renewed.future;
        stored = 'new';
      });

      final loggedOut = repository.logOut();
      await pumpEventQueue();
      verifyNever(
        () => remote.logOut(refreshToken: any(named: 'refreshToken')),
      );
      renewed.complete();
      await renewal;
      await loggedOut;

      verify(() => remote.logOut(refreshToken: 'new')).called(1);
      verifyNever(() => remote.logOut(refreshToken: 'old'));
      expect(stored, isNull);
    });

    for (final answers in [true, false]) {
      test(
        'ends the session again with the refresh token of a renewal that ran '
        'while the service ${answers ? 'answered' : 'refused'}',
        () async {
          final answer = Completer<void>();
          String? stored = 'old';
          when(tokenStorage.getRefreshToken).thenAnswer((_) async => stored);
          when(tokenStorage.clearTokens).thenAnswer((_) async => stored = null);
          when(
            () => remote.logOut(refreshToken: 'old'),
          ).thenAnswer((_) => answer.future);

          final loggedOut = repository.logOut();
          await pumpEventQueue();
          expect(sessionLock.locked, isFalse);
          verifyNever(tokenStorage.clearTokens);

          await sessionLock.synchronized(() => stored = 'new');
          answers ? answer.complete() : answer.completeError(Exception('used'));

          expect((await loggedOut).isRight(), answers);
          verifyInOrder([
            () => remote.logOut(refreshToken: 'old'),
            () => remote.logOut(refreshToken: 'new'),
          ]);
          expect(stored, isNull);
        },
      );
    }

    testWidgets('clears the device when the service never answers', (
      tester,
    ) async {
      when(
        () => remote.logOut(refreshToken: any(named: 'refreshToken')),
      ).thenAnswer((_) => Completer<Never>().future);
      bool? failed;

      unawaited(
        repository.logOut().then((result) => failed = result.isLeft()),
      );
      await tester.pump(logOutRequestTimeout);
      await tester.pump();

      expect(failed, isTrue);
      verify(tokenStorage.clearTokens).called(1);
      verify(local.delete).called(1);
      expect(sessionLock.locked, isFalse);
    });

    test('clears the device when the refresh token cannot be read', () async {
      when(tokenStorage.getRefreshToken).thenThrow(Exception('storage'));

      expect((await repository.logOut()).isLeft(), isTrue);

      verify(tokenStorage.clearTokens).called(1);
      verify(local.delete).called(1);
    });

    test('does not wait for the second answer, and a refusal of it is no '
        'error', () async {
      final second = Completer<void>();
      final tokens = ['old', 'new'];
      when(
        tokenStorage.getRefreshToken,
      ).thenAnswer((_) async => tokens.removeAt(0));
      when(
        () => remote.logOut(refreshToken: 'new'),
      ).thenAnswer((_) => second.future);

      expect((await repository.logOut()).isRight(), isTrue);

      verify(tokenStorage.clearTokens).called(1);
      verify(() => remote.logOut(refreshToken: 'new')).called(1);
      second.completeError(Exception('refused'));
      await pumpEventQueue();
    });
  });

  group('logout on a device that refuses to delete the tokens', () {
    setUp(
      () =>
          when(tokenStorage.clearTokens)
              .thenThrow(PlatformException(code: 'storage')),
    );

    test('is a failure and still empties the saved user', () async {
      expect((await repository.logOut()).isLeft(), isTrue);

      verify(() => remote.logOut(refreshToken: 'refresh-1')).called(1);
      verify(local.delete).called(1);
      expect(sessionLock.locked, isFalse);
    });

    test('is a failure when the request fails too', () async {
      when(() => remote.logOut(refreshToken: any(named: 'refreshToken')))
          .thenThrow(Exception('offline'));

      expect((await repository.logOut()).isLeft(), isTrue);

      verify(local.delete).called(1);
    });

    test('is a failure when the saved user stays too', () async {
      when(local.delete).thenThrow(PlatformException(code: 'storage'));

      expect((await repository.logOut()).isLeft(), isTrue);
    });

    test('still ends the session a renewal saved meanwhile', () async {
      final tokens = ['old', 'new'];
      when(
        tokenStorage.getRefreshToken,
      ).thenAnswer((_) async => tokens.removeAt(0));

      expect((await repository.logOut()).isLeft(), isTrue);

      verify(() => remote.logOut(refreshToken: 'new')).called(1);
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
