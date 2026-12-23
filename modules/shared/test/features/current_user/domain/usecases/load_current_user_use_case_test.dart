import 'dart:async';

import 'package:core/core.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared/shared.dart';

void main() {
  late _MockUsers users;
  late LoadCurrentUserUseCase load;
  late List<ApiCancelToken?> requests;
  late Completer<Either<Failure, User>> answer;

  setUp(() {
    users = _MockUsers();
    load = LoadCurrentUserUseCase(users);
    requests = [];
    answer = Completer();
    when(users.hasSession).thenAnswer((_) async => const Right(true));
    when(users.forgetSavedUser).thenAnswer((_) async => const Right(null));
    when(
      () => users.getCurrentUser(cancelToken: any(named: 'cancelToken')),
    ).thenAnswer((call) {
      requests.add(call.namedArguments[#cancelToken] as ApiCancelToken?);
      return answer.future;
    });
  });

  test('gives the user of the session once', () async {
    answer.complete(Right(_user));

    expect(await load.connect(const NoParams()).toList(), [
      Right<Failure, User?>(_user),
    ]);
  });

  test('nobody signed in is no user, and the saved one is forgotten', () async {
    when(users.hasSession).thenAnswer((_) async => const Right(false));

    expect(await load.connect(const NoParams()).toList(), [
      const Right<Failure, User?>(null),
    ]);

    verify(users.forgetSavedUser).called(1);
    expect(requests, isEmpty);
  });

  test('an unreadable session is a failure, and nothing is asked', () async {
    const failure = UnknownFailure(source: 'storage');
    when(users.hasSession).thenAnswer((_) async => const Left(failure));

    expect(await load.connect(const NoParams()).toList(), [
      const Left<Failure, User?>(failure),
    ]);

    verifyNever(users.forgetSavedUser);
    expect(requests, isEmpty);
  });

  test('leaving the stream cancels the request and drops its answer', () async {
    final answers = <Either<Failure, User?>>[];
    final subscription = load.connect(const NoParams()).listen(answers.add);
    await pumpEventQueue();
    expect(requests.single?.isCancelled, isFalse);

    await subscription.cancel();
    answer.complete(Right(_user));
    await pumpEventQueue();

    expect(requests.single?.isCancelled, isTrue);
    expect(answers, isEmpty);
  });

  test('every listener has a request of its own', () async {
    final stream = load.connect(const NoParams());
    final first = stream.listen((_) {});
    final second = stream.listen((_) {});
    await pumpEventQueue();

    await first.cancel();

    expect(requests.first?.isCancelled, isTrue);
    expect(requests.last?.isCancelled, isFalse);
    await second.cancel();
  });

  testWidgets('a request that takes too long fails and is cancelled', (
    tester,
  ) async {
    final answers = <Either<Failure, User?>>[];
    load.connect(const NoParams()).listen(answers.add);
    await tester.pump();
    await tester.pump(
      currentUserRequestTimeout - const Duration(milliseconds: 1),
    );
    expect(answers, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));

    expect(
      answers.single.fold((failure) => failure, (_) => null),
      isA<TimeoutFailure>(),
    );
    expect(requests.single?.isCancelled, isTrue);
  });
}

final _user = User(
  id: 'user-1',
  email: 'user@example.com',
  status: UserStatus.active,
  isVerified: true,
  createdAt: DateTime.utc(2026),
);

class _MockUsers extends Mock implements UserRepository {}
